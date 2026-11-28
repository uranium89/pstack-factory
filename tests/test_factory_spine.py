"""Unit tests for pstack-factory core spine (job, gate, route)."""

import json
import os
import shutil
import tempfile
import unittest
from importlib.machinery import SourceFileLoader
from pathlib import Path

# Add project root to sys.path
REPO_ROOT = Path(__file__).resolve().parents[1]

# Dynamic loader for executable script without .py extension
job_mod = SourceFileLoader("job_mod", str(REPO_ROOT / "factory" / "bin" / "job")).load_module()
route_mod = SourceFileLoader("route_mod", str(REPO_ROOT / "factory" / "bin" / "route")).load_module()


class TestConfig(unittest.TestCase):
    def test_config_structure(self):
        config_path = REPO_ROOT / "factory" / "config.json"
        self.assertTrue(config_path.exists(), "factory/config.json must exist")
        with open(config_path) as f:
            data = json.load(f)
        self.assertIn("concurrency", data)
        self.assertIn("max_rounds", data)
        self.assertIn("base_branch", data)
        self.assertIn("routing", data)
        self.assertIn("surface_reviewers", data)
        self.assertIn("protected_paths", data)


class TestJobTransitions(unittest.TestCase):
    def test_transitions_integrity(self):
        self.assertIn("intake", job_mod.TRANSITIONS)
        self.assertIn("spec", job_mod.TRANSITIONS["intake"])
        self.assertIn("needs-info", job_mod.TRANSITIONS["intake"])
        self.assertIn("rejected", job_mod.TRANSITIONS["intake"])

        self.assertIn("spec", job_mod.TRANSITIONS)
        self.assertEqual(job_mod.TRANSITIONS["spec"], {"build"})

        self.assertIn("build", job_mod.TRANSITIONS)
        self.assertEqual(job_mod.TRANSITIONS["build"], {"gate", "needs-human"})

        self.assertIn("gate", job_mod.TRANSITIONS)
        self.assertEqual(job_mod.TRANSITIONS["gate"], {"review", "build", "needs-human"})

        self.assertIn("review", job_mod.TRANSITIONS)
        self.assertEqual(job_mod.TRANSITIONS["review"], {"approve", "build", "needs-human"})

        self.assertIn("approve", job_mod.TRANSITIONS)
        self.assertEqual(job_mod.TRANSITIONS["approve"], {"merging", "needs-human"})

    def test_slugify(self):
        slug = job_mod.slugify("Add a subtract function to calculator")
        self.assertEqual(slug, "add-a-subtract-function")

        slug2 = job_mod.slugify("Fix Bug In Parser!!!")
        self.assertEqual(slug2, "fix-bug-in-parser")

    def test_header_and_first_line(self):
        with tempfile.NamedTemporaryFile("w+", delete=False) as tf:
            tf.write("STATUS: READY\nRISK: low\n\n## Body\nContent")
            tf.flush()
            first = job_mod.first_line(Path(tf.name))
            hdr = job_mod.header(Path(tf.name))
        os.unlink(tf.name)

        self.assertEqual(first, "STATUS: READY")
        self.assertEqual(hdr.get("STATUS"), "READY")
        self.assertEqual(hdr.get("RISK"), "low")


class TestRouting(unittest.TestCase):
    def test_routing_resolution(self):
        config_path = REPO_ROOT / "factory" / "config.json"
        with open(config_path) as f:
            cfg = json.load(f)

        # Low risk -> code reviewer (haiku)
        low_reviewers = dict(cfg["routing"]["low"])
        self.assertEqual(low_reviewers, {"code": "haiku"})

        # High risk + UI + Security surfaces
        high_reviewers = dict(cfg["routing"]["high"])
        self.assertEqual(high_reviewers, {"code": "sonnet"})
        high_reviewers.update(cfg["surface_reviewers"]["ui"])
        high_reviewers.update(cfg["surface_reviewers"]["security"])
        self.assertEqual(high_reviewers, {"code": "sonnet", "ux": "sonnet", "ui": "haiku", "security": "opus"})

    def test_runtime_routing_resolution(self):
        # Claude routing
        claude_routing, claude_surfaces = route_mod.get_routing_tables("claude")
        self.assertEqual(claude_routing["low"]["code"], "haiku")
        self.assertEqual(claude_routing["high"]["code"], "sonnet")
        self.assertEqual(claude_surfaces["security"]["security"], "opus")

        # Antigravity (agy) routing
        agy_routing, agy_surfaces = route_mod.get_routing_tables("agy")
        self.assertEqual(agy_routing["low"]["code"], "flash_lite")
        self.assertEqual(agy_routing["high"]["code"], "pro")
        self.assertEqual(agy_surfaces["security"]["security"], "pro")
        self.assertEqual(agy_surfaces["ui"]["ux"], "flash")
        self.assertEqual(agy_surfaces["ui"]["ui"], "flash_lite")

        # Codex routing
        codex_routing, codex_surfaces = route_mod.get_routing_tables("codex")
        self.assertEqual(codex_routing["low"]["code"], "gpt-6.2-sol")
        self.assertEqual(codex_routing["high"]["code"], "gpt-6.2-astra")
        self.assertEqual(codex_surfaces["security"]["security"], "gpt-6.2-astra")

    def test_resolve_runtime_precedence(self):
        # Explicit argument
        self.assertEqual(route_mod.resolve_runtime("agy"), "agy")
        self.assertEqual(route_mod.resolve_runtime("codex"), "codex")
        self.assertEqual(route_mod.resolve_runtime("claude"), "claude")

        # Env variable override
        old_env = os.environ.get("FACTORY_RUNTIME")
        try:
            os.environ["FACTORY_RUNTIME"] = "agy"
            self.assertEqual(route_mod.resolve_runtime(), "agy")
            os.environ["FACTORY_RUNTIME"] = "codex"
            self.assertEqual(route_mod.resolve_runtime(), "codex")
        finally:
            if old_env is not None:
                os.environ["FACTORY_RUNTIME"] = old_env
            else:
                os.environ.pop("FACTORY_RUNTIME", None)


if __name__ == "__main__":
    unittest.main()
