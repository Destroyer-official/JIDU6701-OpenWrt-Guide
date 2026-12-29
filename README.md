# JIDU6701 · OpenWrt Handbook

**Build a home network, operate it reliably, or develop for the board.** An independent, offline-first guide for the Jio AirFiber JIDU6701. Not affiliated with Jio or OpenWrt.

[Download the complete guide](https://github.com/Destroyer-official/JIDU6701-OpenWrt-Guide/releases/latest/download/JIDU6701-Guide.zip) · [Release notes](https://github.com/Destroyer-official/JIDU6701-OpenWrt-Guide/releases) · [Windows helper](docs/windows.md) · [Developer lab](docs/developer.md)

**Extract the ZIP and open `GUIDE.html`.** Both GitHub's Code → Download ZIP and the release include the searchable, printable handbook, a local subnet planner, the pinned stock installer (`stock-install/`), scripts, source and tests. No install, sign-in or internet needed to read it. On Windows, `START.cmd` opens the post-install helper menu and `Stock-Install.cmd` opens the stock-install menu. Never run scripts from an unknown copy.

> **Still on the original Jio screen?** [Install OpenWrt on a stock JIDU6701](docs/stock.md) is the complete step-by-step walkthrough. The pinned [`wpfyorg/idu-unlock`](https://github.com/wpfyorg/idu-unlock) installer (revision `11a627b`) is bundled unmodified in this package under `stock-install/` with its license (`stock-install/NOTICE.md`), so there is no second repository to download. It completed the install on both tested units (stock `R3.2.3` and `R2.0.19.5`). On Windows, `Stock-Install.cmd` checks the bundled files against `stock-install/SHA256SUMS.txt` and stops if any are missing or changed before running them. Uploading an OpenWrt file through the Jio web dashboard remains unsupported, and no universal factory restore image is included.

## Choose your starting point

**Still on the Jio screen?** Start with [Install OpenWrt on a stock JIDU6701](docs/stock.md): prepare the PC, detect and check the router, unlock, save a private stock backup, install OpenWrt 25.12.6, and verify the first login. Then continue below.

**[A to Z · Set up and test your first network](docs/a-to-z.md)** walks you through choosing a layout, saving a backup, connecting clients and checking that the network works with the PC switched off. It starts with **OpenWrt already running**.

**After setup:** run **START.cmd → N** to [check a network layout](docs/verification.md). Open the field worksheet in GUIDE.html to record actual client tests. [Recovery decisions](docs/recovery.md) · [Submit a field report](https://github.com/Destroyer-official/JIDU6701-OpenWrt-Guide/issues/new?template=field-report.yml)

**Check the hardware first.** On an existing OpenWrt installation, run **START.cmd → H** for a read-only snapshot of CPU, memory, temperature, flash counters, Ethernet, wireless and USB. [Hardware checks and Linux/macOS instructions](docs/hardware.md)

| Your goal | Read in order |
|---|---|
| Still on the Jio screen | [Install OpenWrt on a stock JIDU6701](docs/stock.md) → [A to Z setup](docs/a-to-z.md) → [Upgrade OpenWrt](docs/upgrade.md) |
| First time using a router | [Basics and hardware](docs/basics.md) → [Save settings](docs/backups.md) → choose one layout below |
| Extend an existing home LAN | [Wired access point and switch](docs/access-point.md) |
| Route a wired internet connection | [Ethernet gateway](docs/gateway.md) |
| Use a mobile hotspot | [Wireless client and home Wi-Fi](docs/hotspot.md) |
| Separate visitors or smart devices | [Guest and IoT networks](docs/isolation.md) |
| Reduce lag and see bandwidth use | [Performance, SQM and monitoring](docs/performance.md) |
| Filter DNS or serve local files | [DNS and USB services](docs/services.md) |
| Reach home securely while away | [WireGuard design and test](docs/vpn.md) |
| Maintain or repair an installation | [Windows helper](docs/windows.md) → [Upgrade](docs/upgrade.md) → [Troubleshoot](docs/troubleshooting.md) |
| Work in the terminal | [Operations and diagnostics](docs/operations.md) → [Developer lab](docs/developer.md) → [Contribute](docs/contributing.md) |

## Identify your board

| Field | Value on the tested units |
|---|---|
| Sticker | JIDU6701 |
| OpenWrt model | JioRouter AX6000 JIDU6J01 |
| Board ID | `jiorouter,ax6000-jidu6j01` |
| Target | `mediatek/filogic` |
| Image profile | `jiorouter_ax6000-jidu6j01` |

[OpenWrt device definition](https://github.com/openwrt/openwrt/blob/main/target/linux/mediatek/image/filogic.mk) · [Firmware Selector](https://firmware-selector.openwrt.org/) · [Official downloads](https://downloads.openwrt.org/)

## What was verified

[Two-unit field test record](docs/test-record.md) records what was actually observed. **Unit A** was converted from stock `R3.2.3`, point-upgraded 25.12.6 → 25.12.7, run as a phone-hotspot extender with a 2.4 GHz access point, and passed a same-device settings-restore and reboot trial. **Unit B** was converted from stock `R2.0.19.5` to fresh OpenWrt 25.12.6 and checked for install integrity only. Other recipes are worked examples. Check hardware, packages and local requirements before applying them. Only the documented point upgrade is eligible for the Windows dry run.

The public kit contains no private flash dumps, preloaded passwords, prebuilt OpenWrt packages or firmware binaries. It does bundle the pinned, unmodified `idu-unlock` installer files under `stock-install/` (see its `NOTICE.md`); those are tool scripts, not OpenWrt packages. Option 2 obtains a pinned official image once and builds an offline copy. Extra services and custom firmware builds require their own dependencies. No automatic installation runs when the handbook opens.

## Reporting a problem

Give the model, OpenWrt release, target, intended layout, symptom and steps to reproduce it. Remove credentials, addresses, device identifiers and personal data. Never upload backups, private keys, full logs or label photographs. [How to contribute](docs/contributing.md)
