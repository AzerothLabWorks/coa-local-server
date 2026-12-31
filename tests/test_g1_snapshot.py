#!/usr/bin/env python3
"""Distributed snapshot checks; no network, build, database or service access."""
import hashlib
import json
import re
import subprocess
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SNAPSHOTS = {
    "g1-20261128": "6d8ceba6b026d148fdfa7f6c5fb9b8068fc73daa",
    "g1-20261203": "168e64e0baa718f3aa03faa748746f4fb62d1599",
    "g1-20261217": "e49fef4279e96d0de5ea087411461df7e432da7b",
    "g1-20261220": "e49fef4279e96d0de5ea087411461df7e432da7b",
    "g1-20261224": "e49fef4279e96d0de5ea087411461df7e432da7b",
    "g1-20261226": "76b79e2f65f17607a70eb545a22bc74f2eadddb3",
    "g1-20261230": "76b79e2f65f17607a70eb545a22bc74f2eadddb3",
}


class SnapshotPackage:
    @classmethod
    def setUpClass(cls):
        cls.snapshot = ROOT / "snapshots" / cls.snapshot_id
        cls.manifest = json.loads((cls.snapshot / "manifest.json").read_text())
        cls.reference = json.loads((cls.snapshot / "reference-settings.json").read_text())

    def test_all_payloads_are_listed_and_present(self):
        actual = {p.relative_to(self.snapshot).as_posix() for p in self.snapshot.rglob("*") if p.is_file()}
        self.assertEqual(actual - {"README.md", "manifest.json"}, set(self.manifest["files"]))

    def test_payload_bytes_and_hashes(self):
        for relative, metadata in self.manifest["files"].items():
            with self.subTest(file=relative):
                path = (self.snapshot / relative).resolve()
                self.assertTrue(path.is_relative_to(self.snapshot.resolve()))
                content = path.read_bytes()
                self.assertEqual(len(content), metadata["bytes"])
                self.assertEqual(hashlib.sha256(content).hexdigest(), metadata["sha256"])

    def test_patch_syntax_and_no_binary_payloads(self):
        for name in ("core.patch", "playerbots.patch"):
            with self.subTest(patch=name):
                patch = self.snapshot / name
                result = subprocess.run(["git", "apply", "--numstat", str(patch)],
                                        capture_output=True, text=True, check=True)
                self.assertTrue(result.stdout.strip())
                self.assertNotIn("GIT binary patch", patch.read_text())
                self.assertFalse(any(line.startswith("-\t-\t") for line in result.stdout.splitlines()))

    def test_pins_and_expected_trees(self):
        for name in ("core", "playerbots"):
            item = self.manifest[name]
            self.assertRegex(item["base_revision"], r"^[0-9a-f]{40}$")
            self.assertRegex(item["expected_tree"], r"^[0-9a-f]{40}$")
            self.assertTrue(item["repository"].startswith("https://github.com/"))
        self.assertEqual(self.manifest["core"]["base_revision"],
                         SNAPSHOTS[self.snapshot_id])
        expected_files = 1563 if self.snapshot_id >= "g1-20261220" else 1559
        if self.snapshot_id == "g1-20261230":
            expected_files = 1567
        self.assertEqual(self.manifest["playerbots"]["source_files_verified"], expected_files)

    def test_installer_not_silently_promoted(self):
        self.assertFalse(self.manifest["installer_default"])
        self.assertEqual(self.manifest["kind"], "source-preservation-snapshot")
        self.assertIn("not qualified", self.manifest["qualification"]["fresh_install"])
        installer = (ROOT / "scripts" / "g1.py").read_text()
        self.assertNotIn('DEFAULT_RELEASE = "' + self.snapshot_id + '"', installer)
        self.assertIn("g1-20261118", installer)

    def test_population_and_progression_profile(self):
        settings = self.reference["settings"]
        bots = settings["modules/playerbots.conf"]
        for key in ("MinRandomBots", "MaxRandomBots"):
            self.assertEqual(bots["AiPlayerbot." + key], "1500")
        self.assertEqual(bots["AiPlayerbot.RandomBotAccountCount"], "251")
        self.assertEqual(bots["AiPlayerbot.DeleteRandomBotAccounts"], "0")
        self.assertEqual(settings["worldserver.conf"]["CharactersPerRealm"], "20")
        self.assertEqual(settings["worldserver.conf"]["CharactersPerAccount"], "128")
        self.assertEqual(settings["modules/coa.conf"]["CoA.CharacterSelectionMaxActive"], "20")
        for key in ("SkillGain.Crafting", "SkillGain.Gathering"):
            self.assertEqual(settings["worldserver.conf"][key], "4")
        self.assertEqual(settings["modules/coa.conf"]["CoA.ProfessionCastTimeCapMs"], "2000")

    def test_feature_switches_and_database_boundaries(self):
        settings = self.reference["settings"]
        for key in ("GroundTargetCast", "WeatherPilot", "EscortJog"):
            self.assertEqual(settings["modules/coa.conf"]["CoA." + key + ".Enable"], "1")
        self.assertEqual(settings["worldserver.conf"]["ActivateWeather"], "1")
        self.assertEqual(self.reference["inherited_defaults"]["Local.GatheringAlerts.Enable"]["value"], "1")
        self.assertEqual(settings["worldserver.conf"]["Updates.EnableDatabases"], "0")
        self.assertEqual(settings["modules/playerbots.conf"]["Playerbots.Updates.EnableDatabases"], "0")
        if self.snapshot_id >= "g1-20261217":
            for role in ("worldserver", "authserver"):
                self.assertEqual(self.reference["container_environment"][role]["TZ"], "America/Phoenix")
            self.assertEqual(self.reference["database_timezone"]["system_time_zone"], "UTC")
        if self.snapshot_id >= "g1-20261220":
            professions = settings["modules/coa.conf"]
            self.assertEqual(professions["CoA.Professions.AllowJewelcraftingAndInscription"], "1")
            bots = settings["modules/playerbots.conf"]
            self.assertEqual(bots["AiPlayerbot.WorldPvPPilot.Enable"], "1")
            self.assertEqual(bots["AiPlayerbot.WorldPvPPilot.ParticipationPercent"], "25")
            self.assertEqual(bots["AiPlayerbot.WorldPvPPilot.MinimumLevel"], "20")
        for entries in settings.values():
            for key in entries:
                self.assertIsNone(re.search(r"password|databaseinfo|secret|token", key, re.I))

    def test_addon_and_module_copy_are_complete(self):
        overlay = self.manifest["profession_overlay"]
        self.assertTrue(overlay["already_in_core_patch"])
        companion = self.manifest.get("gathering_companion")
        if companion:
            self.assertFalse(companion["included_in_core_tree"])
            addon = self.snapshot / companion["addon"]
            companion_dir = self.snapshot / companion["directory"]
            companion_manifest = json.loads((self.snapshot / companion["manifest"]).read_text())
            for relative, metadata in companion_manifest["files"].items():
                self.assertEqual(hashlib.sha256((companion_dir / relative).read_bytes()).hexdigest(),
                                 metadata["sha256"])
        else:
            addon = self.snapshot / overlay["directory"] / "client" / "CoAGatheringAlerts"
        self.assertEqual({p.name for p in addon.iterdir()},
                         {"CoAGatheringAlerts.toc", "CoAGatheringAlerts.lua", "Core.lua"})
        toc = (addon / "CoAGatheringAlerts.toc").read_text()
        self.assertIn("1.1.0", toc)
        for name in ("Core.lua", "CoAGatheringAlerts.lua"):
            self.assertIn(name, toc)
        if self.snapshot_id >= "g1-20261220":
            artisans = self.manifest["artisans_companion"]
            self.assertFalse(artisans["included_in_core_tree"])
            package = (self.snapshot / artisans["manifest"]).resolve()
            addon_dir = (self.snapshot / artisans["addon"]).resolve()
            self.assertTrue(package.is_relative_to(ROOT))
            self.assertTrue(addon_dir.is_relative_to(ROOT))
            companion = json.loads(package.read_text())
            self.assertEqual(companion["protocol_version"], artisans["protocol_version"])
            self.assertEqual(companion["version"], artisans["version"])
            self.assertEqual({p.name for p in addon_dir.iterdir()}, set(companion["files"]))
            for name, expected_hash in companion["files"].items():
                self.assertEqual(hashlib.sha256((addon_dir / name).read_bytes()).hexdigest(),
                                 expected_hash)
            fixture = package.parent / companion["test"]["path"]
            self.assertEqual(hashlib.sha256(fixture.read_bytes()).hexdigest(), companion["test"]["sha256"])

    def test_client_recipe_links_resolve(self):
        for relative in self.manifest["client_compatibility"]:
            path = (self.snapshot / relative).resolve()
            self.assertTrue(path.is_relative_to(ROOT))
            self.assertIsInstance(json.loads(path.read_text()), dict)

    def test_assets_and_dumps_are_not_snapshot_payloads(self):
        for relative in self.manifest["files"]:
            self.assertNotIn(Path(relative).suffix.lower(),
                             {".dbc", ".mpq", ".m2", ".skin", ".exe", ".dll", ".sql", ".gz", ".dmp"})


class December30Update(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.snapshot = ROOT / "snapshots" / "g1-20261230"
        cls.release = json.loads((cls.snapshot / "manifest.json").read_text())

    def test_incremental_paths_start_and_finish_on_the_published_trees(self):
        previous = json.loads((self.snapshot.parent / "g1-20261226/manifest.json").read_text())
        for component in ("core", "playerbots"):
            update = self.release["incremental_updates"][component]
            self.assertEqual(update["from_tree"], previous[component]["expected_tree"])
            self.assertEqual(update["expected_tree"], self.release[component]["expected_tree"])
            patch = (self.snapshot / update["file"]).resolve()
            self.assertEqual(patch.parent, ROOT / "source-patches")
            self.assertEqual(hashlib.sha256(patch.read_bytes()).hexdigest(), update["sha256"])
            self.assertEqual(patch.stat().st_size, update["bytes"])
            stats = subprocess.check_output(["git", "apply", "--numstat", str(patch)], text=True)
            self.assertTrue(stats.strip())
            self.assertNotIn("GIT binary patch", patch.read_text())

    def test_world_update_matches_both_patches_and_the_ledger(self):
        update = self.release["world_update"]
        sql = (self.snapshot / update["file"]).resolve()
        self.assertEqual(sql, ROOT / "sql" / Path(update["core_path"]).name)
        content = sql.read_bytes()
        self.assertEqual(hashlib.sha256(content).hexdigest(), update["sha256"])
        self.assertEqual(hashlib.sha1(content).hexdigest().upper(), update["sha1"])
        incremental = self.release["incremental_updates"]["core"]["file"]
        for patch in (self.release["core"]["patch"], incremental):
            start = "+++ b/" + update["core_path"] + "\n"
            diff = (self.snapshot / patch).read_text()
            self.assertEqual(diff.count(start), 1)
            block = diff.split(start)[1].split("diff --git ", 1)[0]
            lines = [s[1:] for s in block.splitlines(keepends=True) if s.startswith("+")]
            self.assertEqual("".join(lines).encode(), content)
        result = json.loads((self.snapshot / self.release["deployment_evidence"]).read_text())
        self.assertEqual(result["migration"]["sha1"], update["sha1"])
        self.assertEqual(len(result["native_scenarios"]), 16)
        self.assertEqual(sum(result["native_scenarios"].values()), result["assertions"])

    def test_weather_and_banter_settings(self):
        settings = json.loads((self.snapshot / self.release["settings"]).read_text())["settings"]
        self.assertEqual(settings["modules/coa.conf"]["CoA.WeatherPilot.Expansion"], "1")
        bots = settings["modules/playerbots.conf"]
        for key, value in {"Enabled": "1", "AmbientPacing": "1", "WorldBanter": "1",
                           "TemplateMinutes": "45", "BanterReplyPercent": "18"}.items():
            self.assertEqual(bots["AiPlayerbot.SocialChat." + key], value)


class DecemberRefresh(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.snapshot = ROOT / "snapshots" / "g1-20261226"
        cls.manifest = json.loads((cls.snapshot / "manifest.json").read_text())

    def test_prospecting_patch_is_for_the_refreshed_core(self):
        profile = json.loads((self.snapshot / "reference-settings.json").read_text())
        self.assertEqual(profile["settings"]["modules/coa.conf"]["CoA.AutoLearnRetreatStones"], "1")
        update = self.manifest["focused_prospecting_update"]
        self.assertEqual(update["from_tree"], "82db53c3f1bdd67720002ac44eeccbf2cda7d14b")
        self.assertEqual(update["expected_tree"], self.manifest["core"]["expected_tree"])
        self.assertEqual(update["expected_tree"], "e0eed68a63ced089cf4fcd257f2d584914f71393")
        patch = (self.snapshot / update["file"]).resolve()
        self.assertEqual(patch, ROOT / "source-patches" / "coa-g1-prospecting.patch")
        self.assertEqual(hashlib.sha256(patch.read_bytes()).hexdigest(), update["sha256"])
        changes = subprocess.check_output(["git", "apply", "--numstat", str(patch)], text=True)
        self.assertCountEqual([line.split("\t")[-1] for line in changes.splitlines()], [
            "apps/coa-gameplay-test/scenarios/g1-jewelcrafting-prospecting.json",
            "src/server/coa/AscensionTrainerProficiency.cpp",
        ])

    def test_migration_review_and_supplement(self):
        self.assertEqual(self.manifest["migration_review"], "migration-review.json")
        review = json.loads((self.snapshot / self.manifest["migration_review"]).read_text())
        selected = review["selected"]
        self.assertEqual(len(selected), 207)
        self.assertEqual(len({item["path"] for item in selected}), len(selected))
        self.assertEqual(len(review["excluded"]), 22)
        self.assertEqual(len(set(review["excluded"])), 22)
        supplement = review["supplement"]
        self.assertEqual(supplement, "../../sql/zzzzzz_20261226_01_g1_retain_ubrs_and_worldforged.sql")
        self.assertEqual((self.snapshot / supplement).resolve(), ROOT / "sql" / Path(supplement).name)
        self.assertTrue(set(review["excluded"]).isdisjoint(item["path"] for item in selected))
        self.assertEqual(review["counts"], {
            "acore_auth": 1, "acore_characters": 1, "acore_world": 205, "acore_playerbots": 0,
        })
        for schema, count in review["counts"].items():
            self.assertEqual(sum(item["schema"] == schema for item in selected), count)
        for item in selected:
            self.assertTrue(item["schema"])
            self.assertRegex(item["sha256"], r"^[a-f0-9]{64}$")
        digest = next(item["sha256"] for item in selected if item["path"] == supplement)
        self.assertEqual(hashlib.sha256((self.snapshot / supplement).read_bytes()).hexdigest(), digest)


class WarpdaggerUpdate(unittest.TestCase):
    def test_focused_patch_matches_snapshot_chain(self):
        def manifest(snapshot_id):
            path = ROOT / "snapshots" / snapshot_id / "manifest.json"
            return json.loads(path.read_text())

        current = manifest("g1-20261224")
        update = current["incremental_core_update"]
        self.assertEqual(update["previous_snapshot"], "g1-20261220")
        previous = manifest(update["previous_snapshot"])
        self.assertEqual(update["previous_core_tree"], previous["core"]["expected_tree"])
        self.assertEqual(update["expected_tree"], current["core"]["expected_tree"])
        self.assertTrue(update["included_in_core_patch"])
        self.assertEqual(current["playerbots"], previous["playerbots"])
        patch = (ROOT / "snapshots" / current["snapshot_id"] / update["patch"]).resolve()
        self.assertEqual(patch, ROOT / "source-patches" / "coa-g1-warpdagger.patch")
        self.assertEqual(hashlib.sha256(patch.read_bytes()).hexdigest(), update["sha256"])
        self.assertEqual(patch.stat().st_size, update["bytes"])
        changes = subprocess.check_output(["git", "apply", "--numstat", str(patch)], text=True)
        self.assertEqual(len(changes.splitlines()), 3)
        self.assertEqual({line.split("\t")[-1] for line in changes.splitlines()}, {
            "src/server/coa/AscensionRunemasterTravel.cpp",
            "apps/coa-gameplay-test/scenarios/runemaster-echo-rune-silent-swap.json",
            "apps/coa-gameplay-test/scenarios/runemaster-warpdagger-swaps-place-no-button-6875.json",
        })


for snapshot_id in SNAPSHOTS:
    name = "Snapshot_" + snapshot_id.replace("-", "_")
    globals()[name] = type(name, (SnapshotPackage, unittest.TestCase), {"snapshot_id": snapshot_id})


if __name__ == "__main__":
    unittest.main()
