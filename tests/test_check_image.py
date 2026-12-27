import hashlib
from pathlib import Path
import tempfile
import unittest

from tools.check_image import BOARD, PROFILE, verify


class ImageTests(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.file = Path(folder.name) / (
            f"openwrt-25.12.7-mediatek-filogic-{PROFILE}-squashfs-sysupgrade.bin"
        )
        self.file.write_bytes(b"test")
        self.record = dict(type="sysupgrade", filesystem="squashfs", size=4,
                           name=self.file.name, sha256=hashlib.sha256(b"test").hexdigest())
        self.profile = dict(supported_devices=[BOARD], images=[self.record])
        self.meta = dict(version_number="25.12.7", target="mediatek/filogic",
                         profiles={PROFILE: self.profile})

    def check(self):
        return verify("25.12.7", self.meta, self.file)

    def test_match(self):
        self.assertEqual(self.check(), self.record["sha256"])

    def test_corruption(self):
        self.file.write_bytes(b"bad!")
        self.assertRaises(ValueError, self.check)

    def test_truncated(self):
        self.file.write_bytes(b"x")
        self.assertRaises(ValueError, self.check)

    def test_wrong_board(self):
        self.profile["supported_devices"] = ["another-board"]
        self.assertRaises(ValueError, self.check)

    def test_wrong_target(self):
        self.meta["target"] = "different"
        self.assertRaises(ValueError, self.check)

    def test_wrong_release(self):
        self.meta["version_number"] = "25.12.6"
        self.assertRaises(ValueError, self.check)

    def test_kernel(self):
        self.record["type"] = "kernel"
        self.assertRaises(ValueError, self.check)

    def test_ambiguous(self):
        self.profile["images"].append(self.record)
        self.assertRaises(ValueError, self.check)
