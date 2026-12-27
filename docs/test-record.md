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

[Upgrade guide](upgrade.md) · [Official image listing](https://downloads.openwrt.org/releases/25.12.7/targets/mediatek/filogic/)
