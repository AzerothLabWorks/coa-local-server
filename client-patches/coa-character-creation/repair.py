#!/usr/bin/env python3
"""Prepare, install or roll back the reviewed character creation client fix."""
import argparse
import importlib.util
import json
from pathlib import Path
import shutil
import subprocess
import sys


PACKAGE = Path(__file__).resolve().parent
ROOT = PACKAGE.parents[1]
SPEC = importlib.util.spec_from_file_location(
    "archive_repair", ROOT / "scripts" / "wardrobe-repair.py"
)
W = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(W)
C = W.C


def recipe():
    manifest = C.read_json(PACKAGE / "manifest.json")
    C.require(manifest["schema_version"] == 1, "Unsupported recipe version")
    for key in ("patch", "test"):
        C.require(C.sha(C.beneath(PACKAGE, manifest[key])) == manifest[key + "_sha256"],
                  "Recipe package changed: " + key)
    return manifest


def source_hashes():
    paths = [
        PACKAGE / name for name in ("manifest.json", "repair.py", "creation-realm-flow.patch", "cases.lua")
    ] + [
        ROOT / "scripts" / name for name in ("client-patches.py", "wardrobe-repair.py", "wardrobe_mpq.py")
    ]
    return {path.relative_to(ROOT).as_posix(): C.sha(path) for path in paths}


def check_protected(client, archive, manifest, mpq):
    C.protected_identity(client, manifest)
    item = manifest["protected_member"]
    W.neutral_unique(W.numeric_inventory(archive), item["path"])
    C.require(C.digest(mpq.read(archive, item["path"])) == item["sha256"],
              "Native preview initializer changed")


def qualify(before, after, manifest, mpq):
    members = [
        {"path": item["path"], "broken_sha256": item["original_sha256"],
         "repaired_sha256": item["patched_sha256"]}
        for item in manifest["members"]
    ]
    result = W.verify_candidate(before, after, {
        "archive_members": manifest["archive_members"], "members": members
    }, mpq)
    C.require(result["unrelated_members_preserved"]
              == manifest["qualification"]["unrelated_members_preserved"],
              "Unrelated archive member count changed")
    return result


def prepare(client, artifacts, manifest, mpq):
    archive = C.beneath(client, manifest["archive"])
    original_hash = C.sha(archive)
    check_protected(client, archive, manifest, mpq)
    if original_hash == manifest["patched_sha256"]:
        print("Character creation repair is already installed.")
        return
    C.require(original_hash == manifest["original_sha256"],
              "Unknown archive fingerprint; review the client before modifying it")
    C.require(not artifacts.exists(), "Choose a new artifact directory")
    sources = source_hashes()
    artifacts.mkdir()
    before = artifacts / "archive.before.mpq"
    candidate = artifacts / "archive.prepared.mpq"
    shutil.copyfile(archive, before)
    shutil.copyfile(before, candidate)
    C.require(C.sha(before) == C.sha(candidate) == original_hash, "Original archive changed")
    after_glue = artifacts / "after-extracted"
    rows = W.numeric_inventory(before)
    for item in manifest["members"]:
        member = item["path"]
        C.require(item["locale"] == 0, "Unexpected locale")
        W.neutral_unique(rows, member)
        original = mpq.read(before, member)
        C.require(C.digest(original) == item["original_sha256"], "Unexpected member: " + member)
        output = C.transform(original, {
            "before": [item["original_sha256"]], "after": item["patched_sha256"],
            "patch": PACKAGE.relative_to(C.PATCHES).as_posix() + "/" + manifest["patch"]
        }, member)
        source = C.beneath(after_glue, member)
        source.parent.mkdir(parents=True, exist_ok=True)
        source.write_bytes(output)
        mpq.replace(candidate, member, source)
    verification = qualify(before, candidate, manifest, mpq)
    check_protected(client, candidate, manifest, mpq)
    C.require(C.sha(archive) == original_hash and C.sha(before) == original_hash,
              "Original archive changed during preparation")
    C.require(source_hashes() == sources, "Recipe changed during preparation")
    proof = {
        "schema": 1, "status": "prepared", "manifest_id": manifest["id"],
        "client": W.windows_path(client), "artifacts": W.windows_path(artifacts),
        "before": original_hash, "after": C.sha(candidate),
        "recipe": sources, "qualification": verification, "utc": C.now()
    }
    C.save(artifacts / "prepared.json", proof)
    print(json.dumps(proof, indent=2))


def prepared_inputs(client, artifacts, manifest, mpq):
    C.require_closed()
    archive = C.beneath(client, manifest["archive"])
    before = C.beneath(artifacts, "archive.before.mpq")
    candidate = C.beneath(artifacts, "archive.prepared.mpq")
    proof = C.read_json(artifacts / "prepared.json")
    C.require(proof["schema"] == 1 and proof["status"] == "prepared"
              and proof["manifest_id"] == manifest["id"]
              and proof["client"].casefold() == W.windows_path(client).casefold()
              and proof["artifacts"].casefold() == W.windows_path(artifacts).casefold()
              and proof["recipe"] == source_hashes(), "Prepared package does not match this client or recipe")
    C.require(C.sha(before) == proof["before"] == manifest["original_sha256"]
              and C.sha(candidate) == proof["after"], "Prepared package changed")
    C.require(qualify(before, candidate, manifest, mpq) == proof["qualification"],
              "Prepared archive verification changed")
    check_protected(client, archive, manifest, mpq)
    check_protected(client, candidate, manifest, mpq)
    return archive, before, candidate, proof


def install(client, artifacts, manifest, mpq):
    archive, before, candidate, proof = prepared_inputs(client, artifacts, manifest, mpq)
    C.require(C.sha(archive) == proof["before"], "Installed archive changed after preparation")
    C.save(artifacts / "attempt.json", {"prepared_sha256": C.sha(artifacts / "prepared.json")})
    C.replace_file(archive, candidate, proof["before"], proof["after"])
    check_protected(client, archive, manifest, mpq)
    C.require(C.sha(archive) == proof["after"], "Installed archive hash does not match")
    C.save(artifacts / "installed.json", {
        "status": "installed", "sha256": proof["after"], "utc": C.now()
    })
    print("Character creation repair installed. Keep the verified backup and test in game.")


def rollback(client, artifacts, manifest, mpq):
    archive, before, candidate, proof = prepared_inputs(client, artifacts, manifest, mpq)
    C.require(C.read_json(artifacts / "attempt.json")["prepared_sha256"]
              == C.sha(artifacts / "prepared.json"), "Install attempt does not match this receipt")
    current = C.sha(archive)
    C.require(current in (proof["before"], proof["after"]),
              "Archive changed after installation; review instead of replacing")
    if current == proof["after"]:
        C.replace_file(archive, before, proof["after"], proof["before"])
    C.require(C.sha(archive) == proof["before"], "Rollback verification failed")
    print("Restored this operation's original archive.")


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=("prepare", "install", "rollback"))
    parser.add_argument("--client", type=Path, required=True)
    parser.add_argument("--artifacts", type=Path, required=True)
    parser.add_argument("--mpq-tool", type=Path, required=True)
    args = parser.parse_args(argv)
    try:
        manifest = recipe()
        client, artifacts = W.artifact_paths(args.client, args.artifacts)
        mpq = W.Mpq(args.mpq_tool, manifest["mpqcli"]["windows_sha256"])
        globals()[args.action](client, artifacts, manifest, mpq)
    except (OSError, ValueError, KeyError, subprocess.SubprocessError) as error:
        print("Character creation repair stopped: " + str(error), file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
