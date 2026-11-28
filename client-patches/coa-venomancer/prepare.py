#!/usr/bin/env python3
"""Stage the reviewed Venomancer DBC transformation; never install game assets."""

import argparse
import hashlib
import json
import os
from pathlib import Path
import stat
import struct
import sys


RECIPE = Path(__file__).resolve()
MANIFEST = RECIPE.with_name("manifest.json")
REPOSITORY = RECIPE.parents[2]


def require(condition, message):
    if not condition:
        raise ValueError(message)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def transform(data, manifest):
    """Validate exact input and preserve every byte outside reviewed field edits."""
    require(digest(data) == manifest["before_sha256"],
            "Unrecognized input; review newer or already patched data without rewriting it")
    h = manifest["header"]
    require(len(data) >= 20, "Truncated DBC header")
    expected_header = (h["magic"].encode("ascii"), h["records"], h["declared_fields"],
                       h["record_size"], h["string_bytes"])
    require(struct.unpack_from("<4s4I", data) == expected_header, "DBC header differs")
    require(h["record_size"] == 104, "Unreviewed record size")
    records_end = 20 + h["records"] * h["record_size"]
    require(len(data) == records_end + h["string_bytes"], "DBC length differs")
    fields = manifest["fields"]
    categories = {row["id"]: row for row in manifest["categories"]}
    require(len(categories) == len(manifest["categories"]), "Duplicate recipe category")
    output = bytearray(data)
    seen, found, allowed = set(), set(), set()
    changed_fields = 0
    for index in range(h["records"]):
        offset = 20 + index * h["record_size"]
        # This reviewed DBC declares 25 fields but stores 26 uint32 words per row.
        row = struct.unpack_from("<26I", data, offset)
        category = row[fields["category_id"]]
        require(category not in seen, "Duplicate DBC category")
        seen.add(category)
        if category not in categories:
            continue
        wanted = categories[category]
        found.add(category)
        require(row[fields["appearance_type"]] == manifest["expected_appearance_type"]
                and row[fields["primary_form"]] == wanted["primary_form"]
                and row[fields["secondary_form"]] == 0
                and row[fields["class_mask"]] == manifest["expected_class_mask"]
                and row[fields["reserved"]] == 0,
                "Reviewed category fields differ: " + str(category))
        edits = {fields["class_mask"]: row[fields["class_mask"]] | manifest["add_class_mask"]}
        if wanted["secondary_form"] is not None:
            edits[fields["secondary_form"]] = wanted["secondary_form"]
        for field, value in edits.items():
            at = offset + field * 4
            struct.pack_into("<I", output, at, value)
            allowed.update(range(at, at + 4))
            changed_fields += 1
    require(found == set(categories), "Missing reviewed category")
    changed = {i for i, (old, new) in enumerate(zip(data, output)) if old != new}
    require(changed_fields == manifest["changed_fields"], "Unexpected edited-field count")
    require(changed <= allowed and len(changed) == manifest["changed_bytes"],
            "Changes exceed reviewed byte scope")
    require(output[:20] == data[:20] and output[records_end:] == data[records_end:],
            "Header or string catalogue changed")
    require(digest(output) == manifest["after_sha256"], "Prepared output fingerprint differs")
    return bytes(output)


def plain_path(path):
    """Reject redirects before resolving, including Windows directory junctions."""
    path = Path(os.path.abspath(path))
    for part in (path, *path.parents):
        is_junction = getattr(part, "is_junction", lambda: False)
        metadata = part.lstat() if os.path.lexists(part) else None
        reparse_point = bool(metadata and getattr(metadata, "st_file_attributes", 0)
                             & getattr(stat, "FILE_ATTRIBUTE_REPARSE_POINT", 0))
        require(not part.is_symlink() and not is_junction() and not reparse_point,
                "Symlink/junction paths are not accepted")
    return path


def write_new(path, data):
    with path.open("xb") as stream:
        stream.write(data)
        stream.flush()
        os.fsync(stream.fileno())


def prepare(source, output):
    source, output = plain_path(source), plain_path(output)
    require(source.is_file() and stat.S_ISREG(source.stat().st_mode), "Input must be a regular DBC file")
    require(not os.path.lexists(output), "Output must be a new directory; existing artifacts are never overwritten")
    require(output.parent.is_dir(), "Output parent must already exist")
    require(not output.is_relative_to(source.parent), "Output must be outside the input directory")
    require(not output.is_relative_to(REPOSITORY), "Keep generated game assets outside the repository")
    manifest_bytes = MANIFEST.read_bytes()
    manifest = json.loads(manifest_bytes)
    require(manifest["schema"] == 1, "Unsupported recipe schema")
    original = source.read_bytes()
    replacement = transform(original, manifest)
    # The exclusive directory claim and exclusive files cannot replace prior content.
    output.mkdir(mode=0o700)
    payload = output / "payload" / "DBFilesClient"
    payload.mkdir(parents=True)
    staged = payload / "AppearanceCategories.dbc"
    write_new(staged, replacement)
    require(staged.read_bytes() == replacement, "Staged payload readback differs")
    require(source.read_bytes() == original, "Input changed during preparation; discard incomplete artifacts")
    require(MANIFEST.read_bytes() == manifest_bytes, "Recipe changed during preparation")
    write_new(output / "manifest.json", manifest_bytes)
    receipt = {
        "schema": 1,
        "status": "prepared-only",
        "recipe_id": manifest["id"],
        "recipe_sha256": digest(RECIPE.read_bytes()),
        "manifest_sha256": digest(manifest_bytes),
        "input_sha256": digest(original),
        "output_sha256": digest(replacement),
        "payload": "payload/DBFilesClient/AppearanceCategories.dbc",
        "changed_fields": manifest["changed_fields"],
        "changed_bytes": manifest["changed_bytes"],
        "input_unchanged": True,
        "staged_readback_verified": True,
        "installation": "not performed; MPQ packaging and client/server cutover require separate qualification"
    }
    write_new(output / "prepared.json", (json.dumps(receipt, indent=2) + "\n").encode("utf-8"))
    return receipt


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", type=Path, required=True, help="Private copy of the reviewed original DBC")
    parser.add_argument("--output", type=Path, required=True, help="New private artifact directory outside the input directory and repository")
    args = parser.parse_args()
    try:
        result = prepare(args.input, args.output)
    except (OSError, ValueError, KeyError, struct.error) as error:
        print("Preparation refused: " + str(error), file=sys.stderr)
        return 2
    print(json.dumps(result, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
