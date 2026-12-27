"""Exercise the real probe against local fixtures without an SSH connection."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SHELL = shutil.which('sh')
if os.name == 'nt':
    git = shutil.which('git')
    if git and (Path(git).parents[1] / 'bin/sh.exe').exists():
        SHELL = str(Path(git).parents[1] / 'bin/sh.exe')


@unittest.skipUnless(SHELL, 'Needs POSIX sh or Git for Windows')
class HardwareTests(unittest.TestCase):
    def run_probe(self, board='jiorouter,ax6000-jidu6j01', errors='0'):
        with tempfile.TemporaryDirectory() as path:
            work = Path(path)
            for i in range(8):
                d = work / f'sys/class/mtd/mtd{i}'
                d.mkdir(parents=True)
                (d.parent / (d.name + 'ro')).mkdir()
                for name in ['bad_blocks', 'ecc_failures', 'corrected_bits']:
                    (d / name).write_text(errors if i == 3 and name == 'ecc_failures' else '0')
            (work / 'proc/device-tree').mkdir(parents=True)
            (work / 'proc/device-tree/compatible').write_bytes(b'mediatek,mt7986a\0')
            (work / 'proc/cpuinfo').write_text('processor : 1\n' * 4)
            (work / 'proc/uptime').write_text('120 0\n')
            (work / 'proc/meminfo').write_text('MemTotal: 500000\nMemAvailable: 200000\n')
            prefix = """
ubus() { echo sensitive-name; }
jsonfilter() {
 case "$2" in
   *.board_name) echo "$TEST_BOARD";;
   *.target) echo mediatek/filogic;;
   *.distribution) echo OpenWrt;;
   *) echo 25.12.7;;
 esac
}
df() { echo '/dev/ubi0_3 500 200 300 40% /overlay'; }
iw() { printf 'Interface phy0-ap0\\n ssid sensitive-name\\n type AP\\n channel 6 (2437 MHz)\\n'; }
"""
            probe = (ROOT / 'tools/hardware.sh').read_text().replace('/sys/', './sys/').replace('/proc/', './proc/')
            return subprocess.run([SHELL, '-s'], cwd=work, input=prefix + probe, text=True,
                                  env=dict(os.environ, TEST_BOARD=board), capture_output=True, timeout=20)

    def test_aliases_and_redaction(self):
        r = self.run_probe()
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertEqual(r.stdout.count('uncorrectable='), 8)
        self.assertNotIn('sensitive-name', r.stdout)
        self.assertNotIn('mtd0ro', r.stdout)
        self.assertIn('END OF HARDWARE SNAPSHOT', r.stdout)
        self.assertIn('[UNKNOWN] Temperature', r.stdout)

    def test_counter_warning(self):
        self.assertIn('[REVIEW ] mtd3', self.run_probe(errors='1').stdout)

    def test_wrong_device(self):
        r = self.run_probe(board='other')
        self.assertEqual(r.returncode, 2)
        self.assertNotIn('END OF HARDWARE SNAPSHOT', r.stdout)
