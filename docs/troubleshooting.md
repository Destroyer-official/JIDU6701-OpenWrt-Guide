# Troubleshooting by symptom

| Symptom | First checks |
|---|---|
| Cannot open LuCI | Check power and LAN link. Read the Ethernet gateway with `ipconfig`. Use the current address, which can differ from the old Jio address. Check for an old static IP, Windows sharing, VPN routes or overlapping networks. |
| PC gets a 169.254 address | Set IP and DNS to automatic, reconnect the cable and verify the DHCP server is enabled on LAN. Try a known-good cable and port. |
| Phone missing from Scan | Check the hotspot is on, visible and using a supported band. Bring it close. Set the actual regulatory region. Scan using the correct radio. |
| Phone appears but will not connect | Confirm SSID, credentials and compatible WPA settings. Check the phone's allowed-device list, maximum clients and auto-shutoff. Keep encryption enabled. |
| Router has internet but clients do not | Ensure the AP is on LAN, LAN DHCP is enabled, the client interface is in WAN, and LAN-to-WAN forwarding and WAN masquerading are enabled. |
| PC works only with USB attached | Inspect the Ethernet lease, default gateway and DNS. Restore automatic metrics and default routes if previously disabled. Test after disconnecting tethering. |
| Connection drops in another room | Move the IDU closer to the phone first. Check uplink signal and client coverage separately. Test several destinations before blaming the radio. |
| Still on the Jio page during an install | Follow [Install OpenWrt on a stock JIDU6701](stock.md). Connect Ethernet to a LAN port, log out of the Jio web page, and confirm `ipconfig` shows the Ethernet gateway `192.168.31.1`. |
| Stock install stops or reports an error | Note the exact message. If it stopped before `writing the idle UBI slot`, confirm the Jio page still opens at `192.168.31.1`. If it reached that line, or mentions `fw_setenv` or `/dev/ubi`, do not retry the flash and keep power steady; the spare slot may already be written even if the message says the slot was not written. If it wrote the factory stage and no OpenWrt answers at `192.168.1.1` after 200 seconds, read the recovery rows on the [install page](stock.md). Never force an image. |
| After an install, `192.168.1.1` does not open | Wait, disable Wi-Fi, USB tethering and VPN on the PC, set Ethernet IPv4 and DNS to automatic, check the Ethernet gateway with `ipconfig`, and replug the cable. A `169.254.x.x` address means no DHCP lease yet. |
| Fresh OpenWrt has no Wi-Fi network or internet | Expected. The converted system starts with no Wi-Fi or uplink configuration. Set the admin password, then follow [A to Z setup](a-to-z.md). |
| Upgrade validation fails | Cancel. Check the exact board ID, target, release, supported transition, image type and checksum. Never force a mismatch. |
| No response during upgrade | Keep power steady. Wait for boot and check link lights, DHCP and the saved LAN address. If still unreachable, consult documented recovery for the exact model or a technician before changing flash contents. |

Avoid factory resets as a first step. A reset can erase working settings and does not reinstall the previous operating system.

[Home](../README.md)
