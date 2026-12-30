"""Offline release checks. No router access required."""
from pathlib import Path
import hashlib
import json
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]
HTML = (ROOT / 'GUIDE.html').read_text(encoding='utf-8')
FILES = (ROOT / 'KIT.txt').read_text().splitlines()


class HandbookTests(unittest.TestCase):
    def test_manifest(self):
        self.assertEqual(len(FILES), len(set(FILES)))
        for item in FILES:
            self.assertRegex(item, r'^(KIT\.txt|START\.cmd|Stock-Install\.cmd|README\.md|GUIDE\.html|(?:docs|tools|tests)/[A-Za-z0-9_-]+\.(?:md|js|css|ps1|py|sh)|stock-install/(?:[A-Za-z0-9_.-]+/)*[A-Za-z0-9_.-]+)$')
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
                if ref.startswith(('https://', '#')):
                    continue
                target = ref.split('#', 1)[0]
                rel = (p.parent / target).resolve().relative_to(ROOT).as_posix()
                self.assertIn(rel, FILES)

    def test_stock_install_guide(self):
        stock = (ROOT / 'docs/stock.md').read_text(encoding='utf-8')
        for required in ['\\flash.ps1 detect', '\\flash.ps1 backup --key $HOME\\.ssh\\idu_rsa',
                         'firmware\\fwflash.ps1 6j01 -Router 192.168.31.1 -Key $HOME\\.ssh\\idu_rsa',
                         'firmware\\fwflash.ps1 6j01 -DownloadOnly',
                         'sudo ./flash.sh flash --key ~/.ssh/idu_rsa', 'R3.2.3', 'R2.0.19.5',
                         'https://github.com/wpfyorg/idu-unlock', 'mtd6', '192.168.1.1',
                         'mkdir -p ~/.ssh && chmod 700 ~/.ssh', 'briefly passwordless for root',
                         'DoS-prevention', '--yes', 'stock-install/', 'Stock-Install.cmd',
                         '11a627b', 'stock-install/NOTICE.md', 'PolyForm Noncommercial License 1.0.0',
                         'SHA256SUMS.txt', 'does not match its recorded SHA-256',
                         'writing the idle UBI slot', 'No firmware binary is included',
                         'downloads the three pinned OpenWrt images',
                         '16227e90fdde6669a8b71de5bec8020f980065bbee843101ace2004e1892de76',
                         'Verifies or downloads the two images it needs']:
            self.assertIn(required, stock)
        for stale in ['both pinned OpenWrt images', 'download and verify both OpenWrt images',
                      'Both images come from']:
            self.assertNotIn(stale, stock)
        for avoided in ['--password', 'not bundled', 'does not bundle', 'not redistribute',
                        'Open [github.com/wpfyorg/idu-unlock](https://github.com/wpfyorg/idu-unlock) in a browser',
                        'Choose **Code → Download ZIP**', 'idu-unlock-main']:
            self.assertNotIn(avoided, stock)
        readme = (ROOT / 'README.md').read_text(encoding='utf-8')
        self.assertIn('stock-install/', readme)
        self.assertIn('Stock-Install.cmd', readme)
        self.assertNotIn('does not bundle the installer', readme)
        record = (ROOT / 'docs/test-record.md').read_text(encoding='utf-8')
        for required in ['SKYWJIO_JIDU6701_R3.2.3', 'SKYWJIO_JIDU6701_R2.0.19.5',
                         'No upgrade to 25.12.7']:
            self.assertIn(required, record)
        self.assertIn('DHCP lease in `192.168.1.0/24`', record)
        hotspot = (ROOT / 'docs/hotspot.md').read_text(encoding='utf-8')
        self.assertIn('[Save a backup first](backups.md)', hotspot)
        recovery = (ROOT / 'docs/recovery.md').read_text(encoding='utf-8')
        self.assertIn('stock-install/docs/TROUBLESHOOTING.md', recovery)
        self.assertNotIn('and the upstream tool', recovery)
        launcher = (ROOT / 'tools/StockInstall.ps1').read_text(encoding='utf-8')
        for bad in ['--force', '-Yes', '--yes', '--password']:
            self.assertNotIn(bad, launcher)
        for needed in ["'detect'", "'check'", "'backup', '--key'", "'6j01', '-Router', '192.168.31.1', '-Key'",
                       "'6j01', '-DownloadOnly'", 'Type INSTALL', 'firmware\\fwflash.ps1',
                       'run choice 4 first', '$BackupDone', 'Test-BundledIntegrity', 'Get-FileHash',
                       'does not match its recorded SHA-256', 'already ran in this menu session',
                       'Test-InstallStoppedBeforeWrite', 'writing the idle UBI slot']:
            self.assertIn(needed, launcher)
        self.assertIn('choice 5 stays blocked until this succeeds', stock)
        self.assertIn('does not match its recorded SHA-256', stock)
        self.assertIn('writing the idle UBI slot', stock)
        windows = (ROOT / 'docs/windows.md').read_text(encoding='utf-8')
        for extra in ['SHA256SUMS.txt', 'no force or skip switch']:
            self.assertIn(extra, windows)
        self.assertIn('writing the idle UBI slot', (ROOT / 'docs/recovery.md').read_text(encoding='utf-8'))
        self.assertIn('writing the idle UBI slot', (ROOT / 'docs/troubleshooting.md').read_text(encoding='utf-8'))
        cmd = (ROOT / 'Stock-Install.cmd').read_text(encoding='utf-8')
        self.assertIn('tools\\StockInstall.ps1', cmd)

    def test_bundled_stock_installer(self):
        stock = ROOT / 'stock-install'
        rows = {}
        for line in (stock / 'SHA256SUMS.txt').read_text(encoding='ascii').splitlines():
            digest, rel = line.split(None, 1)
            self.assertRegex(digest, r'^[0-9a-f]{64}$')
            self.assertNotIn('..', rel.split('/'))
            rows[rel] = digest
        self.assertEqual(len(rows), 40)
        on_disk = sorted(p.relative_to(stock).as_posix() for p in stock.rglob('*') if p.is_file())
        self.assertEqual(on_disk, sorted(list(rows) + ['NOTICE.md', 'SHA256SUMS.txt']))
        for rel, digest in rows.items():
            self.assertEqual(hashlib.sha256((stock / rel).read_bytes()).hexdigest(), digest, rel)
            self.assertIn('stock-install/' + rel, FILES)
        for item in ['LICENSE', 'NOTICE.md', 'README.md', 'OPENWRT.md', 'flash.ps1', 'flash.sh', 'idu.py',
                     'requirements.txt', 'firmware/fwflash.ps1', 'firmware/fwflash.sh', 'firmware/manifest.json',
                     'firmware/onrouter/6j01.sh', 'docs/models/JIDU6701.md', 'docs/WINDOWS.md']:
            self.assertTrue((stock / item).is_file(), item)
        for item in ['Stock-Install.cmd', 'tools/StockInstall.ps1', 'tests/Check-StockInstall.ps1',
                     'stock-install/LICENSE', 'stock-install/NOTICE.md', 'stock-install/SHA256SUMS.txt']:
            self.assertIn(item, FILES)
        license_text = (stock / 'LICENSE').read_text(encoding='utf-8')
        self.assertIn('PolyForm Noncommercial License 1.0.0', license_text)
        self.assertIn('https://github.com/wpfyorg/idu-unlock', license_text)
        notice = (stock / 'NOTICE.md').read_text(encoding='utf-8')
        self.assertIn('11a627b68113c4769a30e955b705c2a62a16ca95', notice)
        self.assertIn('idu-unlock', notice)
        self.assertIn('PolyForm Noncommercial License 1.0.0', notice)
        self.assertIn('pull requests #28 and #32', notice)
        self.assertIn('SHA256SUMS.txt', notice)
        manifest = json.loads((stock / 'firmware/manifest.json').read_text(encoding='utf-8'))
        images = manifest['models']['6j01']['images']
        self.assertEqual(images['factory']['sha256'], 'c2644c167e251462203b8f603029ec58c1115060fa05de3debc350edce05a6ca')
        self.assertEqual(images['factory']['size'], 17170432)
        self.assertEqual(images['sysupgrade']['sha256'], 'd00a6abc8795e1ffb877b67e945d91c70dbd1d739cb6a1669a844febef72d703')
        self.assertEqual(images['sysupgrade']['size'], 10055970)

    def test_release_version_labels(self):
        self.assertIn('OPENWRT HANDBOOK / 2.5', HTML)
        self.assertNotIn('OPENWRT HANDBOOK / 2.4', HTML)
        js = (ROOT / 'tools/guide.js').read_text(encoding='utf-8')
        self.assertIn('Guide 2.5', js)
        self.assertNotIn('Guide 2.4', js)
        # .github is in the repository but not in the public ZIP, so only check it in a checkout.
        template = ROOT / '.github/ISSUE_TEMPLATE/field-report.yml'
        if template.is_file():
            text = template.read_text(encoding='utf-8')
            self.assertIn('guide 2.5', text)
            self.assertNotIn('guide 2.4', text)

    def test_bundled_assets(self):
        for item in ['tools/guide.css', 'tools/guide.js']:
            self.assertIn((ROOT / item).read_text(encoding='utf-8').strip(), HTML)
        for item in ['tools/Assistant.ps1', 'tools/check_image.py', 'START.cmd',
                     'README.md', 'GUIDE.html', 'KIT.txt']:
            self.assertIn(item, FILES)
