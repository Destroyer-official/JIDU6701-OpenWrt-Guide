# Phone hotspot to Wi-Fi and Ethernet

Start with working OpenWrt and local administrator access. Keep the PC on a LAN port during setup. [Save a backup first](backups.md).

## 1. Prepare the LAN and phone

1. Connect to a yellow LAN port. Set Ethernet IP and DNS to automatic. If Windows Internet Connection Sharing was serving that Ethernet cable, turn off sharing on the original upstream adapter. Keep the router as the only DHCP server on this LAN.
2. Open the Ethernet default gateway shown by `ipconfig` on Windows. Sign in to LuCI and set a unique administrator password under **System → Administration**. Confirm the model under **Status → Overview**.
3. Turn on mobile data and a password-protected 5 GHz hotspot. Choose a unique passphrase. Disable automatic hotspot shutoff during testing. Confirm the phone has internet.
4. The hotspot and LAN need different subnets. If they overlap, change **Network → Interfaces → LAN → Edit** to an unused private range such as `192.168.50.1/24`. Keep the LAN DHCP server enabled. Renew the Ethernet lease and reopen LuCI at the new address. Skip this change if the ranges already differ.

## 2. Join the phone on 5 GHz

1. Open **Network → Wireless**. Identify radios by frequency and set the actual country of use. Leave channel selection automatic on the client radio.
2. On the 5 GHz radio, select **Scan**, find the exact hotspot and choose **Join Network**. Leave the option to replace the wireless configuration unchecked.
3. Enter the hotspot password locally. Name the interface `wwan`, select the existing **wan** firewall zone and save. Enable the client and apply. If the connection exists, edit it instead of creating a duplicate.
4. Check **Network → Interfaces**. The `wwan` DHCP client should receive an address from the phone. Under **Network → Firewall**, check LAN-to-WAN forwarding and WAN masquerading. Keep inbound administration blocked on WAN. Do not bridge the phone client into LAN.
5. In **Network → Diagnostics**, test an IP address and then a hostname such as `openwrt.org`. If only hostnames fail, check DNS.

## 3. Broadcast family Wi-Fi on 2.4 GHz

Edit or add an access point on the 2.4 GHz radio. Attach it to **lan**. Choose an SSID different from the phone hotspot, WPA2-PSK with CCMP or compatible WPA2/WPA3 mixed security, and a unique strong password. Start with 20 MHz width and a clear, locally permitted channel. Disable unused open networks. Save, enable and apply.

## 4. Test independence

- Disconnect USB tethering and disable alternate internet paths on the PC. Verify the Ethernet gateway and open a fresh HTTPS page.
- Join the family SSID on a second phone with its mobile data off. Test from the intended room. Turn off the PC and retest, leaving the hotspot phone on.
- Restart the hotspot when convenient and confirm reconnection. Update the client profile whenever the phone changes its band, name or password.
- Place the IDU where it receives a strong phone signal. Radio link rate alone cannot tell you internet download speed.

[Troubleshooting](troubleshooting.md) · [Home](../README.md)
