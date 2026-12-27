# Maintain and contribute

## Project map

| Path | Purpose |
|---|---|
| `README.md` and `docs/*.md` | Primary documentation. Edit here first |
| `tools/render_guide.py` | Combines Markdown into the offline HTML handbook |
| `tools/guide.css` and `tools/guide.js` | Local navigation, layout, search and planner |
| `tools/Assistant.ps1` and `START.cmd` | Windows helper and launcher |
| `tools/check_image.py` | Local metadata and digest checker |
| `tests/` | Positive and negative safety checks |
| `KIT.txt` | Public file list used by the personal ZIP builder and distribution checks |

## Local verification

Run from the project root. The Python checker uses the standard library. Rebuilding the guide requires Python 3.10+ and markdown-it-py. Readers do not need either dependency.

```text
python -m pip install markdown-it-py==4.0.0
python tools/render_guide.py
python -m unittest discover -s tests
powershell.exe -NoProfile -File tests/Check-Assistant.ps1
git diff --check
```

Use a virtual environment for Python. On Windows run the PowerShell tests with Windows PowerShell 5.1 or use a Windows CI runner. The unit tests need no physical router. Preview GUIDE.html offline at narrow and wide widths. Check navigation, keyboard access, search, the planner, printing and the no-script fallback.

## Publish a change

1. Create a focused branch. Explain which layout, version, hardware and symptom you are addressing. Separate field observations from proposals.
2. Include prerequisites, expected result, failure behavior and rollback. Update links, tests and `KIT.txt` for new files. Rebuild GUIDE.html and compare it with the committed version.
3. For new firmware support, verify official metadata and the full digest before editing the pin. Review version guards, image length, package differences, upgrade path, configuration backup and refusal cases. Never remove safeguards to pass a test.
4. Review `git diff --cached` before publishing. Export only tracked guide files. Never bundle a working directory, system settings, firmware dumps or personal ZIPs.
5. Test the released ZIP in a clean folder. Check that archives agree with the public manifest and verify the published digest. Update the test record only with completed checks.

## Release checks

The GitHub workflow runs Linux shell and Python tests, rebuilds the handbook, and exercises the Windows assistant guard tests. After committing changes, run `python tools/package.py` to build a deterministic ZIP from the committed public file list in a clean checkout. The script rejects uncommitted edits to tracked files. Verify the resulting digest against the actual download before announcing a release.

## Suggested field report

```text
Retail model / hardware revision:
OpenWrt release / target:
Network layout:
Expected result:
Observed result:
How to reproduce:
Tests performed:
Rollback outcome:
```

Use generic addresses and substitute example names. Do not publish identifiers, passwords, backups, full logs or QR codes. Report suspected security issues privately to the relevant maintainers.

[Home](../README.md)
