#!/usr/bin/env python3
import pathlib
import subprocess
import tempfile
import unittest

SCRIPT = pathlib.Path(__file__).resolve().parents[1] / "scripts/fix-vscode-copilot-timeout"
BODY = "this[kBodyTimeout] = bodyTimeout != null ? bodyTimeout : 300e3\n"
HEAD = "this[kHeadersTimeout] = headersTimeout != null ? headersTimeout : 300e3\n"

class PatchTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = pathlib.Path(self.tmp.name)
        self.path = self.root / "test-commit/node_modules/undici/lib/dispatcher/client.js"
        self.path.parent.mkdir(parents=True)
        self.path.write_text(BODY + HEAD)
        self.backup = self.path.with_name(self.path.name + ".pre-kelcode-timeout-patch")

    def run_patch(self, value):
        return subprocess.run(["python3", str(SCRIPT), "--server-dir", str(self.root),
                               "--commit", "test-commit", "--timeout-ms", str(value)],
                              capture_output=True, text=True)

    def test_patch_repeat_and_restore_default(self):
        first = self.run_patch(900000)
        self.assertEqual(first.returncode, 0, first.stderr)
        self.assertEqual(self.path.read_text(), (BODY + HEAD).replace("300e3", "900000"))
        self.assertEqual(self.backup.read_text(), BODY + HEAD)
        self.assertEqual(self.run_patch(900000).returncode, 0)
        self.assertEqual(self.run_patch(0).returncode, 0)
        self.assertEqual(self.path.read_text(), (BODY + HEAD).replace("300e3", "0"))
        self.assertEqual(self.run_patch(300000).returncode, 0)
        self.assertEqual(self.backup.read_text(), BODY + HEAD)

    def test_unknown_implementation_refused(self):
        self.path.write_text(BODY)
        self.assertNotEqual(self.run_patch(0).returncode, 0)
        self.assertEqual(self.path.read_text(), BODY)
        self.assertFalse(self.backup.exists())

    def test_modified_file_refused(self):
        self.assertEqual(self.run_patch(0).returncode, 0)
        self.path.write_text(self.path.read_text() + "// different version\n")
        before = self.path.read_text()
        self.assertNotEqual(self.run_patch(900000).returncode, 0)
        self.assertEqual(self.path.read_text(), before)

if __name__ == "__main__":
    unittest.main()
