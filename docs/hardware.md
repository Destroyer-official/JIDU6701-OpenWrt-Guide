# Hardware check

Run this on **your own JIDU6701 already running OpenWrt**. It needs SSH access and a trusted connection. It does not unlock stock firmware, install packages, change settings, scan networks, stress the CPU or read flash contents. The board ID identifies a shared family. Confirm the exact model on the sticker.

## Windows

1. Extract the complete ZIP. Connect by a known LAN port and find the Ethernet gateway using `ipconfig`.
2. Run **START.cmd**, enter **H**, and type the router's private IPv4 address. Verify the SSH fingerprint with a trusted record before entering the OpenWrt administrator password. Cancel on an unexpected change.
3. Look for **END OF HARDWARE SNAPSHOT**. The helper saves completed reports in `%LOCALAPPDATA%\JIDU6701\Private`. Open menu option **8** to find them. Reports are plain text. Review before sharing.

For an SSH key, run this from the extracted folder in Windows PowerShell. Replace the example address and key path.

```powershell
.\tools\Assistant.ps1 -Action Hardware -Router 192.168.50.1 -IdentityFile "$HOME\.ssh\id_ed25519"
```

## Linux and macOS

From the extracted project folder, replace the example address with your trusted gateway. The command sends the included script to the router over SSH. The text report stays on your computer.

```sh
umask 077
ssh -T root@192.168.50.1 'sh -s' < tools/hardware.sh > hardware-report.txt && cat hardware-report.txt
```

Choose a different filename to keep previous reports. If the command fails or the end marker is absent, disregard the incomplete output.

## Read the results

| Label | Meaning |
|---|---|
| OK | The reported count or value passed a specific check. |
| INFO | A measurement, not a pass or fail. Compare at similar load and uptime. |
| UNKNOWN or ? | Data was unavailable. A disabled driver or missing utility may explain it. |
| REVIEW | Investigate the difference or nonzero counter before assuming damage. |

- **CPU, temperature and memory.** Four online processors are expected on the reference board. The firmware reports usable memory after reservations. Temperature is thermal zone 0 at one instant. This does not test sustained load or the power supply.
- **Storage.** Overlay free space is writable storage, not chip capacity. UBI read-only mode and uncorrectable errors deserve attention. Save a verified backup before any upgrade. Corrected bits are informational. Watch for rising counts. UBI and MTD can describe the same blocks, so do not add their counters together. Read-only MTD aliases are excluded.
- **Ports.** Carrier and speed come from Linux interfaces. A logical WAN may show link without a usable external cable. No link on an unused port is normal. Compare RX and TX errors before and after a transfer. If they rise, retest a confirmed LAN jack with a known-good cable and computer.
- **Wi-Fi.** Two registered radio devices are expected. A disabled radio may have no active channel. Client signal describes the upstream wireless connection only. Test a second device in the intended room for coverage.
- **USB.** Zero attached devices is normal with an empty port. The count excludes root hubs. It does not establish power or transfer reliability.

The script omits passwords, network names, IP addresses, MAC addresses and serial numbers from its own output. Review unusual SSH login banners before sharing a file. Compare snapshots within one boot because many counters reset on reboot. No result certifies hardware safety or authorizes flashing.

[Operations](operations.md) · [Troubleshooting](troubleshooting.md) · [Home](../README.md)
