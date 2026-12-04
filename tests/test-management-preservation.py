#!/usr/bin/env python3
"""Offline management-source checks; never contact Docker, Windows or a live realm."""
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import tempfile
import types
import unittest
from unittest import mock

ROOT = Path(__file__).resolve().parents[1]
AREA = ROOT / "snapshots" / "g1-20261203" / "management"
spec = importlib.util.spec_from_file_location("keeper_prepare", AREA / "prepare-keeper.py")
prepare = importlib.util.module_from_spec(spec)
spec.loader.exec_module(prepare)
TEMPLATE = (AREA / "coa-g1-wsl-keepalive.py.in").read_text()


def helper():
    namespace = {"__name__": "offline_keeper_test"}
    code = prepare.render(TEMPLATE, "testowner", 4242, "Ubuntu-Test")
    exec(compile(code, "<bound keeper>", "exec"), namespace)
    return namespace


class TemplatePreparation(unittest.TestCase):
    def test_binding_preserves_scope(self):
        value = prepare.render(TEMPLATE, "testowner", 4242, "Ubuntu-Test")
        self.assertNotIn("__G1_", value)
        self.assertIn("/home/testowner/bin/coa-g1-wsl-keepalive", value)
        self.assertIn("os.geteuid() == 4242", value)
        self.assertIn("'--distribution','Ubuntu-Test','--user','testowner'", value)

    def test_unsafe_bindings_are_rejected(self):
        for owner in ("root/../other", "x'", "x y", "$(id)", ""):
            with self.subTest(owner=owner), self.assertRaises(ValueError):
                prepare.render(TEMPLATE, owner, 4242, "Ubuntu")
        for uid in (0, -1, True, 4294967295, "4242"):
            with self.subTest(uid=uid), self.assertRaises(ValueError):
                prepare.render(TEMPLATE, "testowner", uid, "Ubuntu")
        for distro in ("", "Ubuntu Test", "a'", "x;id", "a\\b"):
            with self.subTest(distro=distro), self.assertRaises(ValueError):
                prepare.render(TEMPLATE, "testowner", 4242, distro)

    def test_unknown_or_missing_tokens_rejected(self):
        for text in (TEMPLATE.replace("__G1_DISTRO__", "Ubuntu"), TEMPLATE + "\n__G1_UNKNOWN__"):
            with self.assertRaises(ValueError):
                prepare.render(text, "testowner", 4242, "Ubuntu-Test")

    def test_cli_prepares_new_file_and_refuses_overwrite(self):
        with tempfile.TemporaryDirectory() as area:
            target = Path(area) / "keeper"
            args = ["python3", "-B", str(AREA / "prepare-keeper.py"), "--owner", "testowner",
                    "--uid", "4242", "--distro", "Ubuntu-Test", "--output", str(target)]
            first = subprocess.run(args, capture_output=True, text=True)
            self.assertEqual(first.returncode, 0, first.stderr)
            original = target.read_bytes()
            self.assertEqual(target.stat().st_mode & 0o777, 0o700)
            second = subprocess.run(args, capture_output=True, text=True)
            self.assertNotEqual(second.returncode, 0)
            self.assertEqual(target.read_bytes(), original)


class KeeperGuards(unittest.TestCase):
    def setUp(self):
        self.code = helper()
        self.container = "a" * 64
        self.record = {
            "Id": self.container,
            "Name": "/coa-g1-review-worldserver",
            "Path": "/home/testowner/coa-g1-review-runtime/bin/worldserver",
            "HostConfig": {"RestartPolicy": {"Name": "no"}},
        }

    def inspect(self, record, returncode=0):
        reply = types.SimpleNamespace(returncode=returncode, stdout=json.dumps([record]))
        with mock.patch.object(self.code["subprocess"], "run", return_value=reply):
            return self.code["inspect"](self.container)

    def test_exact_container_is_accepted(self):
        self.assertEqual(self.inspect(self.record), self.record)

    def test_other_container_runtime_and_restart_policy_rejected(self):
        mutations = [
            ("Id", "b" * 64),
            ("Name", "/unrelated-worldserver"),
            ("Path", "/home/other/coa-g1-review-runtime/bin/worldserver"),
            ("Path", "/home/testowner/coa-g1-review-runtime/bin/authserver"),
            ("HostConfig", {"RestartPolicy": {"Name": "always"}}),
        ]
        for key, value in mutations:
            with self.subTest(key=key, value=value), self.assertRaises(RuntimeError):
                self.inspect(dict(self.record, **{key: value}))
        with self.assertRaises(RuntimeError):
            self.inspect(self.record, returncode=1)

    def test_lease_requires_current_container_epoch_and_process(self):
        with tempfile.TemporaryDirectory() as area:
            lease = Path(area) / "lease.json"
            value = {"container": self.container, "started_at": "2026-12-03T00:00:00Z",
                     "status": "watching", "pid": 123, "process_start_ticks": "100"}
            self.code["process_start"] = lambda pid: "100"
            self.code["write_lease"](lease, value)
            self.assertEqual(lease.stat().st_mode & 0o777, 0o600)
            self.assertTrue(self.code["active_lease"](lease, self.container, value["started_at"]))
            self.assertFalse(self.code["active_lease"](lease, "b" * 64, value["started_at"]))
            self.assertFalse(self.code["active_lease"](lease, self.container, "another-epoch"))
            self.code["process_start"] = lambda pid: "101"
            self.assertFalse(self.code["active_lease"](lease, self.container, value["started_at"]))
            self.code["process_start"] = lambda pid: "100"
            self.code["write_lease"](lease, dict(value, status="ended"))
            self.assertFalse(self.code["active_lease"](lease, self.container, value["started_at"]))

    def test_invalid_lease_is_not_active(self):
        with tempfile.TemporaryDirectory() as area:
            path = Path(area) / "bad.json"
            self.assertFalse(self.code["active_lease"](path, self.container, "epoch"))
            path.write_text("not json")
            self.assertFalse(self.code["active_lease"](path, self.container, "epoch"))


class ManagerWrapper(unittest.TestCase):
    def test_syntax_and_help_without_runtime_access(self):
        subprocess.run(["bash", "-n", str(AREA / "server")], check=True)
        with tempfile.TemporaryDirectory() as area:
            env = dict(os.environ, HOME=area, XDG_CONFIG_HOME=area)
            result = subprocess.run(["bash", str(AREA / "server"), "--help"], env=env,
                                    cwd=area, capture_output=True, text=True, check=True)
            self.assertIn("Retained profiles use existing container IDs only", result.stdout)


if __name__ == "__main__":
    unittest.main()
