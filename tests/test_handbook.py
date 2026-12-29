"""Offline release checks. No router access required."""
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]
HTML = (ROOT / 'GUIDE.html').read_text(encoding='utf-8')
FILES = (ROOT / 'KIT.txt').read_text().splitlines()


class HandbookTests(unittest.TestCase):
    def test_manifest(self):
        self.assertEqual(len(FILES), len(set(FILES)))
        for item in FILES:
            self.assertRegex(item, r'^(KIT\.txt|START\.cmd|README\.md|GUIDE\.html|(?:docs|tools|tests)/[A-Za-z0-9_-]+\.(?:md|js|css|ps1|py|sh))$')
            self.assertTrue((ROOT / item).is_file(), item)

    def test_all_chapters(self):
        chapters = re.findall(r'<section id="([^"]+)"', HTML)
        self.assertEqual(len(chapters), len(set(chapters)))
        self.assertEqual(set(chapters), {'start'} | {p.stem for p in (ROOT / 'docs').glob('*.md')})
        for slug in chapters:
            if slug != 'start':
                self.assertIn('docs/' + slug + '.md', FILES)

    def test_offline(self):
        self.assertNotRegex(HTML, r'(?i)<(?:script|img|iframe)[^>]+src=|@import|\burl\s*\(')
        self.assertIn("default-src 'none'", HTML)
        ids = re.findall(r' id="([^"]+)"', HTML)
        self.assertEqual(len(ids), len(set(ids)))
        for href in re.findall(r'href="([^"]+)"', HTML):
            if not href.startswith('https://'):
                self.assertTrue(href.startswith('#') and href[1:] in ids, href)

    def test_links(self):
        for item in FILES:
            if not item.endswith('.md'):
                continue
            p = ROOT / item
            for ref in re.findall(r'\]\(([^)]+)\)', p.read_text(encoding='utf-8')):
                if not ref.startswith('https://'):
                    rel = (p.parent / ref).resolve().relative_to(ROOT).as_posix()
                    self.assertIn(rel, FILES)

    def test_stock_install_guide(self):
        stock = (ROOT / 'docs/stock.md').read_text(encoding='utf-8')
        for required in ['\\flash.ps1 detect', '\\flash.ps1 backup --key $HOME\\.ssh\\idu_rsa',
                         'firmware\\fwflash.ps1 6j01 -Router 192.168.31.1 -Key $HOME\\.ssh\\idu_rsa',
                         'sudo ./flash.sh flash --key ~/.ssh/idu_rsa', 'R3.2.3', 'R2.0.19.5',
                         'https://github.com/wpfyorg/idu-unlock', 'mtd6', '192.168.1.1',
                         'mkdir -p ~/.ssh && chmod 700 ~/.ssh', 'briefly passwordless for root',
                         'DoS-prevention', '--yes']:
            self.assertIn(required, stock)
        self.assertNotIn('--password', stock)
        record = (ROOT / 'docs/test-record.md').read_text(encoding='utf-8')
        for required in ['SKYWJIO_JIDU6701_R3.2.3', 'SKYWJIO_JIDU6701_R2.0.19.5',
                         'No upgrade to 25.12.7']:
            self.assertIn(required, record)
        self.assertIn('DHCP lease in `192.168.1.0/24`', record)
        hotspot = (ROOT / 'docs/hotspot.md').read_text(encoding='utf-8')
        self.assertIn('[Save a backup first](backups.md)', hotspot)

    def test_bundled_assets(self):
        for item in ['tools/guide.css', 'tools/guide.js']:
            self.assertIn((ROOT / item).read_text(encoding='utf-8').strip(), HTML)
        for item in ['tools/Assistant.ps1', 'tools/check_image.py', 'START.cmd',
                     'README.md', 'GUIDE.html', 'KIT.txt']:
            self.assertIn(item, FILES)
