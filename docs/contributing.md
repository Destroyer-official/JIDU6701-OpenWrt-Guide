# Maintain and contribute

## Project map

| Path | Purpose |
|---|---|
| `README.md` and `docs/*.md` | Primary documentation. Edit here first |
| `tools/render_guide.py` | Combines Markdown into the offline HTML handbook |
| `tools/guide.css` and `tools/guide.js` | Local navigation, layout, search and planner |
| `tools/Assistant.ps1` and `START.cmd` | Windows helper for an existing OpenWrt installation and launcher |
| `tools/StockInstall.ps1` and `Stock-Install.cmd` | Windows menu that verifies the bundled stock installer hashes, then runs the documented JIDU6701 commands and install retry rules |
| `stock-install/` | Pinned, unmodified subset of `wpfyorg/idu-unlock` at revision `11a627b`, with its license, file hashes and tests. Source and terms: `stock-install/NOTICE.md`. Do not edit these files in place |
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
powershell.exe -NoProfile -File tests/Check-StockInstall.ps1
git diff --check
```

On **macOS or Linux**, also run the upstream installer's own tests from the bundled copy. They expect POSIX file modes, OpenSSL and Python 3.13 at this upstream revision; the offline `breeze` tests fail on Python 3.14's stricter tar extraction defaults. Run them there (or in WSL) with Python 3.13, not with native Windows Python:

```sh
python3.13 -m pip install -r stock-install/requirements.txt
(cd stock-install && python3.13 -m unittest discover -s tests)
```

Use a virtual environment for Python. On Windows run the PowerShell tests with Windows PowerShell 5.1 or use a Windows CI runner. The tests need no physical router. The handbook tests and `tools/package.py` verify every vendored `stock-install/` file against `stock-install/SHA256SUMS.txt`; the Ubuntu CI job runs the bundled project's tests. `Stock-Install.cmd` is handbook code, not upstream. Its guard test checks syntax, the fixed JIDU6701 command arguments, the absence of force/skip switches, the startup SHA-256 verification of the bundled files (and refusal of tampered or missing files), the backup gate and its reset after a failed backup, the incomplete-key guard, the install cancellation and retry rules (retry allowed only before the write stage), and a bundled `fwflash.ps1 -DryRun` run under Windows PowerShell 5.1. It uses temporary stub scripts and a throwaway profile; no router is contacted. Preview GUIDE.html offline at narrow and wide widths. Check navigation, keyboard access, search, the planner, printing and the no-script fallback.

## Publish a change

1. Create a focused branch. Explain which layout, version, hardware and symptom you are addressing. Separate field observations from proposals.
2. Include prerequisites, expected result, failure behavior and rollback. Update links, tests and `KIT.txt` for new files. Rebuild GUIDE.html and compare it with the committed version.
3. For new firmware support, verify official metadata and the full digest before editing the pin. Review version guards, image length, package differences, upgrade path, configuration backup and refusal cases. Never remove safeguards to pass a test.
4. Review `git diff --cached` before publishing. Export only tracked guide files. Never bundle a working directory, system settings, firmware dumps or personal ZIPs.
5. Test the released ZIP in a clean folder. Check that archives agree with the public manifest and verify the published digest. Update the test record only with completed checks.
6. Never edit a file inside `stock-install/` in place. To move to a new upstream revision, copy the chosen upstream files verbatim, record the new commit, license and omitted files in `stock-install/NOTICE.md`, regenerate `stock-install/SHA256SUMS.txt`, update the handbook text and tests, and rerun both test suites. Check the upstream license first and keep its notice and attribution.

## Release checks

The GitHub workflow runs Linux shell and Python tests, rebuilds the handbook, and exercises the Windows assistant and stock-menu guard tests. After committing changes, run `python tools/package.py` to build a deterministic ZIP from the committed public file list in a clean checkout. The script rejects uncommitted edits to tracked files. Verify the resulting digest against the actual download before announcing a release.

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
