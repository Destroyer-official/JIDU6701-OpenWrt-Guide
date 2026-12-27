"""Synthetic router responses only. No network or hardware required."""
from pathlib import Path
import os
import shutil
import subprocess
import unittest

ROOT = Path(__file__).resolve().parents[1]
SH = shutil.which("sh")
if os.name == "nt" and shutil.which("git"):
    path = Path(shutil.which("git")).parents[1] / "bin/sh.exe"
    if path.exists():
        SH = str(path)

STUB = """
ubus() { case "$1" in list) echo hostapd.phy0-ap0;; *) echo secret-id;; esac; }
jsonfilter() {
    case "$2" in
        *.board_name) echo "$BOARD";;
        *.target) echo mediatek/filogic;;
        *.distribution) echo OpenWrt;;
        *.up) echo "$LAN";;
        *.status) echo "$AP";;
    esac
}
cat() { echo "$FORWARD"; }
ip() { echo "$ROUTE"; }
iw() { echo "Connected to private-mac"; echo "SSID: private-ssid"; }
nft() { return "$FIREWALL"; }
uci() { echo "$IGNORE"; }
nslookup() { return "$DNS"; }
wget() { return "$HTTPS"; }
"""


@unittest.skipUnless(SH, "POSIX sh or Git for Windows required")
class NetworkTests(unittest.TestCase):
    def probe(self, layout="hotspot", **changes):
        config = dict(BOARD="jiorouter,ax6000-jidu6j01", LAN="true", AP="ENABLED",
                      ROUTE="default via 192.0.2.1 dev phy1-sta0", FORWARD="1",
                      FIREWALL="0", IGNORE="1", DNS="0", HTTPS="0")
        config.update(changes)
        result = subprocess.run([SH, "-s", "--", layout],
                                input=STUB + (ROOT / "tools/network.sh").read_text(),
                                text=True, capture_output=True, timeout=15,
                                env={**os.environ, **config})
        for sensitive in ["private-ssid", "private-mac", "secret-id", "192.0.2.1"]:
            self.assertNotIn(sensitive, result.stdout)
        return result

    def test_hotspot(self):
        r = self.probe()
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertEqual(r.stdout.count("[PASS]"), 8)
        self.assertIn("END OF NETWORK SNAPSHOT", r.stdout)

    def test_no_default_route(self):
        r = self.probe(ROUTE="")
        self.assertEqual(r.returncode, 3)
        self.assertIn("No IPv4 default", r.stdout)

    def test_forwarding_off(self):
        self.assertEqual(self.probe(FORWARD="0").returncode, 3)

    def test_no_firewall(self):
        self.assertEqual(self.probe(FIREWALL="1").returncode, 3)

    def test_lan_down(self):
        self.assertEqual(self.probe(LAN="false").returncode, 3)

    def test_hotspot_ap_down(self):
        self.assertEqual(self.probe(AP="DISABLED").returncode, 3)

    def test_bridge(self):
        self.assertEqual(self.probe("bridge", FORWARD="0", AP="DISABLED").returncode, 0)

    def test_bridge_dhcp(self):
        self.assertEqual(self.probe("bridge", IGNORE="0").returncode, 3)

    def test_gateway(self):
        self.assertEqual(self.probe("gateway", AP="DISABLED").returncode, 0)

    def test_dns(self):
        self.assertEqual(self.probe(DNS="1").returncode, 3)

    def test_https(self):
        self.assertEqual(self.probe(HTTPS="1").returncode, 3)

    def test_wrong_board(self):
        self.assertEqual(self.probe(BOARD="other").returncode, 2)

    def test_wrong_layout(self):
        self.assertEqual(self.probe("other").returncode, 2)
