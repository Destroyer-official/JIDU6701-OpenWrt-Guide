"""Render the handbook locally with markdown-it-py. Readers only need a browser."""
from pathlib import Path
import re
from markdown_it import MarkdownIt

root = Path(__file__).resolve().parents[1]
md = MarkdownIt("commonmark", {"html": False}).enable("table")
pages = [
    ("start", "Overview"), ("stock", "Stock Jio devices"), ("windows", "Windows assistant"),
    ("backups", "Backup & restore"), ("upgrade", "Upgrade OpenWrt"),
    ("hotspot", "Hotspot setup"), ("troubleshooting", "Fix a connection"),
    ("test-record", "Test evidence")
]
nav, body = [], []
for i, (slug, label) in enumerate(pages):
    path = root / ("README.md" if not i else f"docs/{slug}.md")
    text = path.read_text(encoding="utf-8")
    if not i:
        text = text.split("## Maintainers")[0]
        text = text[text.index("## Start with"):]
        text = text.replace("tools/check_image.py", "#upgrade")
    text = re.sub(r"\((?:docs/|\.\./)?([\w-]+)\.md\)", lambda m:
                  "(#" + ("start" if m[1] == "README" else m[1]) + ")", text)
    html = md.render(text)
    html = html.replace("<table>", '<div class="scroll"><table>').replace("</table>", "</table></div>")
    nav.append(f'<a href="#{slug}"><b>{i:02}</b>{label}</a>')
    body.append(f'<section id="{slug}"><small>CHAPTER {i:02} / {label.upper()}</small>{html}</section>')
css = (root / "tools/guide.css").read_text(encoding="utf-8")
page = f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>JIDU6701 • OpenWrt field guide</title><style>{css}</style></head>
<body><div class="wrap"><nav aria-label="Chapters"><strong>JIDU6701</strong>
<small>OPENWRT FIELD GUIDE</small>{''.join(nav)}
<p>Offline edition · 1.0<br>Use Ctrl + P to print.</p></nav>
<main><header><small>JIO AIRFIBER &nbsp; / &nbsp; INDEPENDENT GUIDE</small>
<h1>One phone.<br>Wi-Fi for the home.</h1>
<p>Set up a JIDU6701 running OpenWrt. Save your settings, verify an upgrade and connect a wired PC.</p>
<div class="flow"><span>Phone · 5 GHz</span> → <span>OpenWrt</span> → <span>Wi-Fi + Ethernet</span></div>
</header><aside><b>Check the login screen first.</b> If it says Jio AirFiber Home Gateway, <a href="#stock">start with the stock device checks</a>. The upgrade file is for compatible OpenWrt systems only.</aside>
{''.join(body)}<footer>Community documentation · Tested on one JIDU6701 · Independent of Jio and OpenWrt</footer></main></div></body></html>"""
assert set(re.findall(r'href="#([^"]+)"', page)) <= {p[0] for p in pages}
(root / "GUIDE.html").write_text(page, encoding="utf-8", newline="\n")
