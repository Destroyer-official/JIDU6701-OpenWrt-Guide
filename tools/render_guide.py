"""Build the offline handbook with Python 3.10+ and markdown-it-py."""
from pathlib import Path
import re
from markdown_it import MarkdownIt

root = Path(__file__).resolve().parents[1]
md = MarkdownIt("commonmark", {"html": False}).enable("table")
groups = {
    "Start here": [("start", "Choose a project"), ("a-to-z", "A to Z setup"),
                   ("stock", "Install from stock"), ("hardware", "Hardware check"),
                   ("basics", "First 15 minutes"), ("windows", "Windows helper"),
                   ("backups", "Backup & restore")],
    "Build a network": [("access-point", "Wired access point"), ("gateway", "Ethernet gateway"),
                        ("hotspot", "Phone hotspot"), ("isolation", "Guest & IoT")],
    "Add services": [("performance", "SQM & monitoring"), ("services", "DNS & storage"),
                     ("vpn", "WireGuard")],
    "Operate": [("upgrade", "Upgrade OpenWrt"), ("verification", "Test your network"), ("recovery", "Recovery decisions"),
                ("troubleshooting", "Troubleshoot"),
                ("operations", "Command line")],
    "Develop": [("developer", "Developer lab"), ("contributing", "Contribute"),
                ("test-record", "Test evidence")]
}
planner = """<div class="planner" id="planner">
<h2>Check two networks for overlap</h2>
<p>Enter IPv4 networks in CIDR notation. For routed mode the ranges must be separate.
For a bridged AP, use the same subnet and a different unused management address.</p>
<form id="plan"><label>Upstream<input id="up" value="192.168.1.1/24" required></label>
<label>IDU LAN<input id="lan" value="192.168.50.1/24" required></label>
<button>Check ranges</button></form>
<output id="answer" aria-live="polite"></output>
<p>Local calculation only. This does not check live addresses, other subnets or router settings.</p></div>"""
nav, body = [], []
i = 0
for group, items in groups.items():
    nav.append(f'<h3>{group}</h3>')
    for slug, label in items:
        path = root / ("README.md" if not i else f"docs/{slug}.md")
        text = path.read_text(encoding="utf-8")
        if not i:
            text = text[text.index("## Choose your"):]
        text = re.sub(r"\((?:docs/|\.\./)?([\w-]+)\.md\)", lambda m:
                      "(#" + ("start" if m[1] == "README" else m[1]) + ")", text)
        html = md.render(text)
        html = html.replace("<table>", '<div class="scroll"><table>').replace("</table>", "</table></div>")
        nav.append(f'<a href="#{slug}"><b>{i:02}</b>{label}</a>')
        extra = planner if slug == 'basics' else ''
        body.append(f'<section id="{slug}"><small>{i:02} &nbsp; / &nbsp; {group.upper()}</small>{html}{extra}<a class="back" href="#top">↑ Back to contents</a></section>')
        i += 1
css = (root / "tools/guide.css").read_text(encoding="utf-8")
js = (root / "tools/guide.js").read_text(encoding="utf-8")
page = f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; script-src 'unsafe-inline'; form-action 'none'; base-uri 'none'">
<title>JIDU6701 · OpenWrt Handbook</title><style>{css}</style></head>
<body id="top"><a class="skip" href="#start">Skip to guide</a>
<div class="wrap"><nav aria-label="Contents"><strong>JIDU6701</strong><small>OPENWRT HANDBOOK / 2.4</small>
<div class="interactive"><input id="search" type="search" placeholder="Search all chapters" aria-label="Search chapters">
<div id="results" aria-live="polite"></div></div>
<div id="contents">{''.join(nav)}</div></nav>
<main><header><small>FIELD EDITION &nbsp; / &nbsp; JIO AIRFIBER</small>
<h1>One router.<br>Choose your network.</h1>
<p>From your first Ethernet cable to a custom package plan. Explore {i} chapters offline.</p>
<div class="paths"><a href="#basics">01 &nbsp; First setup →</a><a href="#operations">02 &nbsp; Operations →</a><a href="#developer">03 &nbsp; Developer lab →</a></div>
</header><aside><b>See the Jio login screen?</b> The <a href="#stock">stock install walkthrough</a> covers a complete first installation from Jio firmware over Ethernet. The upgrade instructions require a compatible OpenWrt installation.</aside>
<div class="bar interactive"><a href="#planner">Subnet planner</a><a href="#verification">Test my setup</a><button id="print">Print guide</button></div>
{''.join(body)}<footer>Independent community handbook · Two units converted from Jio firmware · No affiliation with Jio or OpenWrt</footer></main></div>
<script>{js}</script></body></html>"""
assert set(re.findall(r'href="#([^"]+)"', page)) <= set(re.findall(r'id="([^"]+)"', page))
(root / "GUIDE.html").write_text(page, encoding="utf-8", newline="\n")
