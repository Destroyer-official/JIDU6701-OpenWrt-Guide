# Field test record: two JIDU6701 units

**JIDU6701 · mediatek/filogic · 27–28 December 2026**

This record separates what was observed on two physical units. **Unit A** followed the complete path: Jio stock firmware → OpenWrt → point upgrade → configured Wi-Fi extender → controlled settings restore and reboot. **Unit B** was converted from a different Jio stock release to fresh OpenWrt and checked for install integrity only. Neither unit was returned to Jio firmware, and no failed write or power loss was exercised.

## Unit A — complete path

### 1. Conversion from Jio stock firmware

| Check | Observation |
|---|---|
| Starting stock release | `SKYWJIO_JIDU6701_R3.2.3` |
| Install route | `idu-unlock` Route A: pinned OpenWrt 25.12.6 JIDU6J01 factory stage written to the spare `mtd6` (`ubi2`) slot, then the official OpenWrt 25.12.6 JIDU6J01 SquashFS sysupgrade |
| Pinned factory stage | 17,170,432 bytes, SHA-256 `c2644c167e251462203b8f603029ec58c1115060fa05de3debc350edce05a6ca` |
| Official 25.12.6 sysupgrade | 10,055,970 bytes, SHA-256 `d00a6abc8795e1ffb877b67e945d91c70dbd1d739cb6a1669a844febef72d703` |
| Result | Booted OpenWrt 25.12.6 (`r33311-981c978eff`), then point-upgraded as recorded below |

The stock partitions were backed up privately before any flash. The same unit was later configured as a 2.4 GHz access point with a 5 GHz phone-hotspot uplink; that extender setup was tested on this unit only.

### 2. Point upgrade 25.12.6 → 25.12.7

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

These observations cover a point upgrade on Unit A. They do not establish every hardware revision, recovery from a failed write, internet on the associated Wi-Fi client, whole-home coverage or long-term stability.

### 3. Post-install verification on the same unit

The hotspot probe reported an active LAN, IPv4 default device and forwarding, a loaded fw4 table, an associated upstream radio, an enabled AP, successful DNS and an HTTPS fetch. A separate PC HTTPS request bound to the Ethernet address succeeded while USB tethering was also active. This was a repeat check on the same hardware. No additional unit or separate Wi-Fi client browsing result is claimed.

### 4. Controlled settings restore and restart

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

## Unit B — second conversion, install only

**28 December 2026.** Unit B was converted from Jio stock to OpenWrt using the same `idu-unlock` Route A, the same pinned factory stage and the same official 25.12.6 sysupgrade as Unit A. Both conversions used upstream revision `11a627b`, which is now bundled unmodified in `stock-install/` with its license and file hashes. The optional Windows menu `Stock-Install.cmd` was added afterwards and runs the same documented commands; it was not part of these two conversions. Its later integrity check, image pre-download option and install retry rules were checked only by offline tests.

| Check | Observation |
|---|---|
| Starting stock release | `SKYWJIO_JIDU6701_R2.0.19.5` |
| Unlock | Completed by the tool over the local network; no manual payload or forced write |
| Stock backup before flash | All eight partitions (`mtd1`–`mtd8`) saved; file lengths matched `/proc/mtd`. Credentials, U-Boot environment, factory environment and partition map were present. Kept private. |
| Install | Windows `fwflash.ps1 6j01` with the pinned factory stage and official 25.12.6 sysupgrade; cached images matched the manifest hashes; installer exited successfully |
| Boot after install | OpenWrt 25.12.6, r33311-981c978eff, Linux 6.12.112; board `jiorouter,ax6000-jidu6j01`; model `JioRouter AX6000 JIDU6J01` |
| Network after install | LAN `192.168.1.1/24`; wired PC received a DHCP lease in `192.168.1.0/24`; HTTP and HTTPS on the router returned 200; TCP ports 22, 80 and 443 answered; ICMP echo 4/4 replies |
| Storage | Overlay 109.0 MB total and 104.2 MB free; UBI `bad_peb_count=0` with 1,120 LEBs; `fw4 check` passed |
| Software and services | `apk` 3.0.5 with 165 packages; `dropbear`, `uhttpd`, `dnsmasq` and `odhcpd` running |
| Identity | Live factory (MFG) partition matched the pre-flash backup; the installer required matching identities at both stages |
| Not done on this unit | No upgrade to 25.12.7, no Wi-Fi or extender configuration, no settings-restore or reboot trial, no stock-firmware restore |

Unit B was left in the fresh default OpenWrt state: administrator password not yet set and no Wi-Fi, upstream or extender configuration.

## Scope of this evidence

- Two units on two different stock releases completed the same pinned install route without a forced image. This is field evidence for those units and releases, not a guarantee for every JIDU6701, other models or other stock releases.
- The extender configuration, settings-restore and reboot timings were recorded on Unit A only. Unit B did not repeat them.
- Direct installation through the Jio web dashboard remains unsupported. Restoring the saved stock partitions to Jio firmware was not attempted, and recovery from a failed write or power loss was not tested.

[Stock install walkthrough](stock.md) · [Upgrade guide](upgrade.md) · [Official 25.12.7 image listing](https://downloads.openwrt.org/releases/25.12.7/targets/mediatek/filogic/) · [Home](../README.md)
