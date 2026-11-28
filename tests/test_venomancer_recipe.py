import copy
import hashlib
import importlib.util
import json
from pathlib import Path
import struct
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch


ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "client-patches" / "coa-venomancer" / "prepare.py"
SPEC = importlib.util.spec_from_file_location("venomancer_recipe", SCRIPT)
RECIPE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(RECIPE)
MANIFEST = json.loads(SCRIPT.with_name("manifest.json").read_text())


def sha(data):
    return hashlib.sha256(data).hexdigest()


def fixture():
    """A synthetic catalogue with independently constructed expected field changes."""
    recipe = copy.deepcopy(MANIFEST)
    data = bytearray(struct.pack("<4s4I", b"WDBC", 68, 25, 104, 2723))
    wanted = {row["id"]: row for row in recipe["categories"]}
    for identity in range(1, 69):
        row = [0] * 26
        row[0] = identity
        row[2] = identity * 17  # Unrelated catalogue metadata must survive.
        if identity in wanted:
            row[19], row[20], row[23] = 1, wanted[identity]["primary_form"], 1536
        data.extend(struct.pack("<26I", *row))
    data.extend(bytes(i % 251 for i in range(2723)))
    expected = bytearray(data)
    for identity in range(17, 24):
        offset = 20 + (identity - 1) * 104
        struct.pack_into("<I", expected, offset + 23 * 4, 268436992)
    for identity, form in {17: 53, 18: 52, 19: 47, 22: 54, 23: 62}.items():
        struct.pack_into("<I", expected, 20 + (identity - 1) * 104 + 21 * 4, form)
    recipe["before_sha256"], recipe["after_sha256"] = sha(data), sha(expected)
    return bytes(data), bytes(expected), recipe


class Transformation(unittest.TestCase):
    def setUp(self):
        self.before, self.after, self.manifest = fixture()

    def test_exact_changes_preserve_catalogue_and_strings(self):
        output = RECIPE.transform(self.before, self.manifest)
        self.assertEqual(output, self.after)
        self.assertEqual(sum(a != b for a, b in zip(output, self.before)), 12)
        self.assertEqual(output[-2723:], self.before[-2723:])
        self.assertEqual(output[:20], self.before[:20])

    def test_public_manifest_keeps_deployed_hashes(self):
        self.assertEqual(MANIFEST["before_sha256"], "f2252b0fcdf33d196a2e8b2b906f8a964af2f84e2b9011baea6dbb906defa80c")
        self.assertEqual(MANIFEST["after_sha256"], "158b18acde4db2af3b09ca1def43581205ed149c9c68f4b61e1ea988065aea3f")
        self.assertEqual(MANIFEST["fields"], {"category_id": 0, "appearance_type": 19, "primary_form": 20,
                                             "secondary_form": 21, "class_mask": 23, "reserved": 24})

    def test_unknown_or_already_patched_input_rejected(self):
        for data in (b"unknown", self.after, self.before + b"x"):
            with self.subTest(length=len(data)), self.assertRaisesRegex(ValueError, "Unrecognized input"):
                RECIPE.transform(data, self.manifest)

    def structural_rejection(self, data, message):
        manifest = copy.deepcopy(self.manifest)
        manifest["before_sha256"] = sha(data)
        with self.assertRaisesRegex(ValueError, message):
            RECIPE.transform(data, manifest)

    def test_header_and_length_guards(self):
        for at, value in ((0, b"BAD!"), (4, struct.pack("<I", 69)), (8, struct.pack("<I", 26)),
                          (12, struct.pack("<I", 100)), (16, struct.pack("<I", 2724))):
            data = bytearray(self.before)
            data[at:at + 4] = value
            with self.subTest(offset=at):
                self.structural_rejection(data, "header differs")
        self.structural_rejection(self.before[:10], "Truncated")
        self.structural_rejection(self.before[:-1], "length differs")
        self.structural_rejection(self.before + b"x", "length differs")

    def test_duplicate_or_missing_category_rejected(self):
        data = bytearray(self.before)
        struct.pack_into("<I", data, 20, 2)
        self.structural_rejection(data, "Duplicate DBC category")
        data = bytearray(self.before)
        struct.pack_into("<I", data, 20 + 16 * 104, 100)
        self.structural_rejection(data, "Missing reviewed category")

    def test_all_expected_row_fields_guarded(self):
        for field in (19, 20, 21, 23, 24):
            data = bytearray(self.before)
            struct.pack_into("<I", data, 20 + 16 * 104 + field * 4, 123)
            with self.subTest(field=field):
                self.structural_rejection(data, "Reviewed category fields differ")

    def test_wrong_output_hash_rejected(self):
        self.manifest["after_sha256"] = "0" * 64
        with self.assertRaisesRegex(ValueError, "output fingerprint"):
            RECIPE.transform(self.before, self.manifest)

    def test_change_count_guards(self):
        for key, message in (("changed_fields", "edited-field"), ("changed_bytes", "byte scope")):
            manifest = copy.deepcopy(self.manifest)
            manifest[key] = 13
            with self.subTest(key=key), self.assertRaisesRegex(ValueError, message):
                RECIPE.transform(self.before, manifest)


class Preparation(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory()
        self.addCleanup(self.temporary.cleanup)
        self.root = Path(self.temporary.name)
        (self.root / "input").mkdir()
        self.source = self.root / "input" / "AppearanceCategories.dbc"
        self.output = self.root / "prepared"
        self.before, self.after, self.manifest = fixture()
        self.source.write_bytes(self.before)
        self.manifest_path = self.root / "recipe.json"
        self.manifest_path.write_text(json.dumps(self.manifest))
        self.patcher = patch.object(RECIPE, "MANIFEST", self.manifest_path)
        self.patcher.start()
        self.addCleanup(self.patcher.stop)

    def test_prepares_verified_payload_and_receipt_only(self):
        receipt = RECIPE.prepare(self.source, self.output)
        self.assertEqual(receipt["status"], "prepared-only")
        self.assertEqual((self.output / receipt["payload"]).read_bytes(), self.after)
        self.assertEqual(self.source.read_bytes(), self.before)
        self.assertEqual(json.loads((self.output / "prepared.json").read_text()), receipt)
        self.assertEqual((self.output / "manifest.json").read_bytes(), self.manifest_path.read_bytes())
        self.assertNotIn(str(self.root), json.dumps(receipt))

    def test_existing_output_file_and_directory_unchanged(self):
        self.output.write_bytes(b"keep")
        with self.assertRaisesRegex(ValueError, "new directory"):
            RECIPE.prepare(self.source, self.output)
        self.assertEqual(self.output.read_bytes(), b"keep")
        self.output.unlink()
        self.output.mkdir()
        (self.output / "keep").write_bytes(b"keep")
        with self.assertRaisesRegex(ValueError, "new directory"):
            RECIPE.prepare(self.source, self.output)
        self.assertEqual((self.output / "keep").read_bytes(), b"keep")

    def test_in_place_and_repository_destinations_rejected(self):
        for target in (self.source, self.source.parent / "prepared"):
            with self.subTest(target=target), self.assertRaises(ValueError):
                RECIPE.prepare(self.source, target)
        with patch.object(RECIPE, "REPOSITORY", self.root), self.assertRaisesRegex(ValueError, "outside the repository"):
            RECIPE.prepare(self.source, self.output)
        self.assertFalse(self.output.exists())

    def test_missing_parent_and_non_file_input_rejected(self):
        with self.assertRaisesRegex(ValueError, "parent must already exist"):
            RECIPE.prepare(self.source, self.root / "absent" / "prepared")
        with self.assertRaisesRegex(ValueError, "regular DBC"):
            RECIPE.prepare(self.source.parent, self.output)

    def test_input_and_output_symlinks_rejected(self):
        link = self.root / "linked.dbc"
        try:
            link.symlink_to(self.source)
        except OSError:
            self.skipTest("This platform does not permit unprivileged symlink creation")
        with self.assertRaisesRegex(ValueError, "Symlink/junction"):
            RECIPE.prepare(link, self.output)
        link.unlink()
        self.output.symlink_to(self.root / "absent", target_is_directory=True)
        with self.assertRaisesRegex(ValueError, "Symlink/junction"):
            RECIPE.prepare(self.source, self.output)

    def test_output_corruption_prevents_success_receipt(self):
        real_write = RECIPE.write_new
        def corrupt(path, data):
            real_write(path, data)
            if path.suffix == ".dbc":
                path.write_bytes(b"corrupt")
        with patch.object(RECIPE, "write_new", side_effect=corrupt), self.assertRaisesRegex(ValueError, "readback differs"):
            RECIPE.prepare(self.source, self.output)
        self.assertFalse((self.output / "prepared.json").exists())
        self.assertEqual(self.source.read_bytes(), self.before)

    def test_source_drift_prevents_success_receipt(self):
        real_write = RECIPE.write_new
        def drift(path, data):
            real_write(path, data)
            if path.suffix == ".dbc":
                self.source.write_bytes(b"another process changed the input")
        with patch.object(RECIPE, "write_new", side_effect=drift), self.assertRaisesRegex(ValueError, "Input changed"):
            RECIPE.prepare(self.source, self.output)
        self.assertFalse((self.output / "prepared.json").exists())

    def test_unknown_cli_input_creates_nothing(self):
        result = subprocess.run([sys.executable, str(SCRIPT), "--input", str(self.source), "--output", str(self.output)],
                                text=True, capture_output=True)
        self.assertEqual(result.returncode, 2)
        self.assertIn("Unrecognized input", result.stderr)
        self.assertFalse(self.output.exists())


if __name__ == "__main__":
    unittest.main()
