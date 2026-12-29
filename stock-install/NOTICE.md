# Bundled stock installer: source, license and scope

`stock-install/` contains an unmodified subset of **idu-unlock** by wpfyorg:

- Source: <https://github.com/wpfyorg/idu-unlock>
- Revision: `11a627b68113c4769a30e955b705c2a62a16ca95` (`main`, 19 November 2026)
- License: PolyForm Noncommercial License 1.0.0. The full terms are in `LICENSE` in this folder and at <https://polyformproject.org/licenses/noncommercial/1.0.0>.
- Attribution: **idu-unlock**, <https://github.com/wpfyorg/idu-unlock>

The files listed in `SHA256SUMS.txt` are byte-for-byte copies of the upstream files at that revision; none were edited. The handbook leaves out the Android app, Gradle build files, the demo video `docs/assets/idu-unlock-cli-demo.mp4`, `README-Android.md` and GitHub metadata to keep the download small. This is an unmodified subset, not a fork.

Both recorded JIDU6701 conversions in [the field test record](../docs/test-record.md) used this upstream revision. The handbook's own Windows menu (`Stock-Install.cmd`) was added afterwards. Before running anything it checks the files in this folder against `SHA256SUMS.txt`, and it only runs these bundled scripts with the JIDU6701 options documented in [the install walkthrough](../docs/stock.md); it was not part of those two conversions.

Source re-check: on 29 December 2026 upstream `main` was still at revision `11a627b`. Open upstream proposals about on-router script changes for other models (pull requests #28 and #32) were not merged and are not included. No file in this folder was changed.

**Scope and risk.** The handbook covers this route for **JIDU6701** (image family `6j01`) only. Other models supported by upstream are untested here. Converting a router replaces its software, can brick it, and may void warranty or affect service terms. Use it only on a router you own or have explicit permission to change, connect by Ethernet, and never use a forced-write option. The software is provided as is, without warranty; upstream's terms and disclaimer apply to this folder.

Included upstream reading: `README.md`, `OPENWRT.md`, `docs/WINDOWS.md`, `docs/models/JIDU6701.md`, `docs/TROUBLESHOOTING.md`, `docs/BREEZE.md`, `docs/INTERNALS.md`, `docs/BACKUP.md`, the other model pages, `firmware/README.md` and the upstream `tests/`.
