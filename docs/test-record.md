# Single-device test record

**27 December 2026 · JIDU6701 · mediatek/filogic**

| Check | Observation |
|---|---|
| Starting system | OpenWrt 25.12.6, r33311-981c978eff |
| Image | Official JIDU6J01 SquashFS sysupgrade, 10,096,930 bytes |
| Preflight | SHA-256 matched the official listing on the PC and router. The router accepted device compatibility and settings preservation. |
| Backup | Configuration archive saved off-device, encrypted and checked after decryption |
| Boot after upgrade | OpenWrt 25.12.7, r33553-be3d18fc70, Linux 6.12.122 |
| Settings | Wireless, network, firewall, DHCP, account password file and SSH authorized keys matched their pre-upgrade hashes |
| Uplink | 5 GHz phone hotspot automatically rejoined after reboot |
| Access point | 2.4 GHz WPA2 active, one associated client observed |
| Ethernet | LAN1 negotiated 1 Gbps. HTTPS traffic bound to the Ethernet address succeeded. |
| Administration | Existing SSH key worked. The HTTPS LuCI login page loaded. |
| Storage | Active UBI reported 1,120 good blocks and no bad or corrupted blocks at startup |

These observations cover a point upgrade on one board. They do not establish first installation from Jio firmware, every hardware revision, recovery from a failed write, internet on the associated Wi-Fi client, whole-home coverage or long-term stability.

## Post-install verification on the same unit

With guide 2.2, the hotspot probe reported an active LAN, IPv4 default device and forwarding, a loaded fw4 table, an associated upstream radio, an enabled AP, successful DNS and an HTTPS fetch. A separate PC HTTPS request bound to the Ethernet address succeeded while USB tethering was also active. This was a repeat check on the same hardware. No additional unit or separate Wi-Fi client browsing result is claimed.

## Controlled settings restore and restart

On the same JIDU6701 running OpenWrt 25.12.7, the Windows assistant created a fresh encrypted settings archive. After local decryption, all 36 saved files matched the live files by SHA-256 and permission bits. The archive also contained a generated one-time service script, checked separately as a no-op on this unit.

A temporary comment in the system configuration distinguished the live copy from the backup. OpenWrt's settings restore removed the marker. All 36 files matched again before and after a normal software reboot. The boot identifier changed. No firmware was flashed and no original Jio partitions were written.

| Observation | First confirmed after reboot request |
|---|---|
| SSH, enabled access point and wireless default route | 32.4 seconds |
| PC HTTPS request bound to the wired LAN address returned 200 | 32.9 seconds |
| A Wi-Fi station associated again | 41.6 seconds |

Times are upper bounds from polling in one trial. The PC also had USB tethering available, so the Ethernet test explicitly selected the wired address. The hotspot probe passed 8/8 checks before restart and 8/8 after. LuCI returned its login form.

| Post-reboot reading | Observed value |
|---|---|
| Thermal zone 0 | 42.8 °C |
| LAN1 negotiated link | 1 Gbps |
| LAN1 receive / transmit errors | 0 / 0 |
| Active UBI bad / corrupted blocks | 0 / 0 |

These readings describe one unit at a single point in time. The link speed does not measure internet throughput.

This exercise restored a recent same-version configuration on a working system. It does not establish restoration after a factory reset, a failed flash, a different release or a different router. Wireless association and traffic counters do not prove that a person browsed successfully from the client.

[Upgrade guide](upgrade.md) · [Official image listing](https://downloads.openwrt.org/releases/25.12.7/targets/mediatek/filogic/)
