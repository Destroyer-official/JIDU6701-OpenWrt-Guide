# JIDU6701 · OpenWrt Handbook

**Build a home network, operate it reliably, or develop for the board.** An independent, offline-first guide for the Jio AirFiber JIDU6701. Not affiliated with Jio or OpenWrt.

[Download the complete guide](https://github.com/Destroyer-official/JIDU6701-OpenWrt-Guide/releases/latest/download/JIDU6701-Guide.zip) · [Release notes](https://github.com/Destroyer-official/JIDU6701-OpenWrt-Guide/releases) · [Windows helper](docs/windows.md) · [Developer lab](docs/developer.md)

**Extract the ZIP and open `GUIDE.html`.** Both GitHub's Code → Download ZIP and the release include a searchable, printable handbook, a local subnet planner, scripts, source and tests. No install, sign-in or internet needed to read it. On Windows, `START.cmd` also opens a menu. Never run scripts from an unknown copy.

> **Still on the original Jio screen?** [Start here](docs/stock.md). OpenWrt sysupgrade files cannot be assumed compatible with the Jio updater. No first-install or universal factory restore image is supplied.

## Choose your starting point

**[A to Z · Set up and test your first network](docs/a-to-z.md)** walks you through choosing a layout, saving a backup, connecting clients and checking that the network works with the PC switched off.

**After setup:** run **START.cmd → N** to [check a network layout](docs/verification.md). Open the field worksheet in GUIDE.html to record actual client tests. [Recovery decisions](docs/recovery.md) · [Submit a field report](https://github.com/Destroyer-official/JIDU6701-OpenWrt-Guide/issues/new?template=field-report.yml)

**Check the hardware first.** On an existing OpenWrt installation, run **START.cmd → H** for a read-only snapshot of CPU, memory, temperature, flash counters, Ethernet, wireless and USB. [Hardware checks and Linux/macOS instructions](docs/hardware.md)

| Your goal | Read in order |
|---|---|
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

| Field | Value on the tested unit |
|---|---|
| Sticker | JIDU6701 |
| OpenWrt model | JioRouter AX6000 JIDU6J01 |
| Board ID | `jiorouter,ax6000-jidu6j01` |
| Target | `mediatek/filogic` |
| Image profile | `jiorouter_ax6000-jidu6j01` |

[OpenWrt device definition](https://github.com/openwrt/openwrt/blob/main/target/linux/mediatek/image/filogic.mk) · [Firmware Selector](https://firmware-selector.openwrt.org/) · [Official downloads](https://downloads.openwrt.org/)

## What was verified

[Single-device test record](docs/test-record.md) covers the phone uplink, family access point, wired internet and 25.12.6 → 25.12.7 upgrade. Other recipes are worked examples. Check hardware, packages and local requirements before applying them. Only the documented point upgrade is eligible for the Windows dry run.

The public kit contains no private flash dumps, preloaded passwords, third-party packages or firmware binaries. Option 2 obtains a pinned official image once and builds an offline copy. Extra services and custom firmware builds require their own dependencies. No automatic installation runs when the handbook opens.

## Reporting a problem

Give the model, OpenWrt release, target, intended layout, symptom and steps to reproduce it. Remove credentials, addresses, device identifiers and personal data. Never upload backups, private keys, full logs or label photographs. [How to contribute](docs/contributing.md)
