# Jio AirFiber JIDU6701 · OpenWrt field guide

Share a phone hotspot with family Wi-Fi and Ethernet devices, even with the PC switched off. This independent community guide covers one tested JIDU6701. It has no affiliation with Jio or OpenWrt.

**[Download the Windows kit](https://github.com/Destroyer-official/JIDU6701-OpenWrt-Guide/releases/latest/download/JIDU6701-Guide.zip)** · [Start here](docs/windows.md) · [Backup and restore](docs/backups.md) · [Firmware checks](docs/upgrade.md)

Extract the ZIP and open **GUIDE.html** for the full printable handbook. On Windows, **START.cmd → 2** downloads the pinned official image once and builds a personal offline ZIP. **Option 6** saves encrypted settings and runs a router-side dry run for the tested 25.12.6 → 25.12.7 upgrade. The final write requires confirmation in LuCI. No administrator privileges or Python needed for the Windows helper.

> **Still on Jio firmware?** Read [the stock-device page](docs/stock.md) first. No verified stock web installer or universal Jio recovery image is included. Never flash another owner's backup.

```text
Phone with mobile data
       │  5 GHz hotspot
       ▼
JIDU6701 running OpenWrt ─── Ethernet ─── PC
       │
       └── 2.4 GHz access point ─── family devices
```

## Start with the screen you see

| Your device | Next step |
|---|---|
| Jio AirFiber Home Gateway | [Stock firmware and hardware checks](docs/stock.md). Stop before uploading any OpenWrt image. |
| OpenWrt LuCI, already working | [Configure the phone and family networks](docs/hotspot.md) |
| OpenWrt LuCI, due for an update | [Back up, verify and upgrade](docs/upgrade.md) |
| No connection or unsure about the model | [Diagnose before changing anything](docs/troubleshooting.md) |

**The sticker and OpenWrt use different names.** Confirm the complete identity before an upgrade.

| Field | Tested value |
|---|---|
| Retail model | JIDU6701 |
| OpenWrt model | JioRouter AX6000 JIDU6J01 |
| Board ID | `jiorouter,ax6000-jidu6j01` |
| Target | `mediatek/filogic` |
| Image profile | `jiorouter_ax6000-jidu6j01` |

[OpenWrt source definition](https://github.com/openwrt/openwrt/blob/main/target/linux/mediatek/image/filogic.mk) · [Firmware Selector](https://firmware-selector.openwrt.org/) · [Official downloads](https://downloads.openwrt.org/)

## Evidence and limits

[Read the test record](docs/test-record.md) for a real 25.12.6 → 25.12.7 upgrade. The optional [image checker](tools/check_image.py) reads local files only. No firmware or router backups are distributed here.

The router uses NAT. The phone and home devices live on separate networks. Devices that rely on local discovery may need to join the same family Wi-Fi. Speed depends on mobile coverage, distance, interference and walls.

## Share results safely

Include the model, OpenWrt version, target, symptom and steps to reproduce it. Remove names, addresses, SSIDs, serial numbers, MAC addresses and credentials. Never attach a configuration archive, partition dump, private key, full router log or label photo.

## Maintainers

Run `python -m unittest discover -s tests` and `powershell.exe -NoProfile -File tests/Check-Assistant.ps1` from the project root. To rebuild the standalone handbook after editing the Markdown chapters, install markdown-it-py in a development environment and run `python tools/render_guide.py`. Commit GUIDE.html alongside its sources.
