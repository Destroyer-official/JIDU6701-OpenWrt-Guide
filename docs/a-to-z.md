# JIDU6701 from A to Z

This community guide starts with **OpenWrt already running**. If you see the original Jio dashboard, first follow [Install OpenWrt on a stock JIDU6701](stock.md), the first-install walkthrough completed on two units. Direct upload through the Jio dashboard remains unsupported. You do not need to flash an image to change your network layout.

## 1. Pick the source of your internet

| Internet comes from | Choose | Who gives home devices their addresses? |
|---|---|---|
| A phone hotspot | [Wireless uplink](hotspot.md) | The IDU |
| A main router over a cable, with all devices on one network | [Wired access point](access-point.md) | The main router |
| A modem or router over a cable, with a separate home network | [Ethernet gateway](gateway.md) | The IDU |

The phone setup below was tried on one unit. The wired layouts are worked examples. Follow only the chapter for your chosen layout after step 2. Use verified data ports and leave any powered outdoor-unit port disconnected.

## 2. Get a way back before changing anything

1. Connect a PC to a yellow LAN port. Leave Ethernet IP and DNS automatic. On Windows run `ipconfig` and open the **Ethernet** default gateway in your browser. If it is blank, see [Troubleshooting](troubleshooting.md) before resetting anything.
2. In LuCI, the OpenWrt web panel, check **Status → Overview**. Record the model, release and LAN address privately. The tested retail label was JIDU6701 and OpenWrt reported JioRouter AX6000 JIDU6J01. Check [Hardware](hardware.md) if the names differ.
3. Set a unique administrator password in **System → Administration**. In **System → Backup / Flash Firmware**, choose **Generate archive**. Save it securely off the router. It can contain passwords and keys. See [Backup and restore](backups.md) for verification.
4. Keep the cable connected. Change one setting at a time. If LuCI loses contact during a timed change, allow the rollback timer to finish before retrying. Record any new LAN address before applying it.

## 3. Worked setup for a phone hotspot

```text
Phone with mobile data
    └── 5 GHz hotspot → IDU wireless client
                           ├── 2.4 GHz home Wi-Fi → family devices
                           └── LAN cable → PC
```

1. Enable mobile data and a protected 5 GHz hotspot. Keep the phone where it gets good reception and the IDU can hear it. Disable hotspot auto-shutoff during testing.
2. Check that the hotspot and IDU LAN address ranges do not overlap. Use the [subnet planner in the offline handbook](basics.md). If you change the LAN range, reconnect Ethernet and open the new gateway. Keep LAN DHCP enabled.
3. Under **Network → Wireless**, set the correct country. Scan on 5 GHz and join your phone. Keep existing wireless settings. Use a DHCP client named `wwan` in the existing **wan** firewall zone. Enter the phone password locally. Save and apply.
4. Under **Network → Interfaces**, confirm that `wwan` received an address. Check that LAN can forward to WAN and WAN masquerading is enabled. Keep administration closed to WAN.
5. Edit the 2.4 GHz radio's access point or add one if absent. Select **lan**, choose a different network name from the phone and use WPA2-PSK with a unique passphrase. Enable the access point and apply. See [Phone hotspot](hotspot.md) for detailed checks.

## 4. Prove which connection is working

| Test | What to check if it fails |
|---|---|
| Disconnect USB tethering and disable PC Wi-Fi. Open a fresh website over Ethernet. | Check the Ethernet gateway, then the router's upstream address and DNS. |
| On a second phone, turn off mobile data and join the home Wi-Fi. Load a new page. | Check its network name, IP address and gateway. Association alone does not prove internet access. |
| Switch off the PC. Keep the source phone's hotspot on. Load another page from the second phone in the target room. | Check that the IDU joins the source phone directly. If it works only nearby, try moving the IDU closer to the room while retaining a reliable uplink. |
| Restart the IDU once when an interruption is convenient. Repeat both client tests. | Check that the hotspot stayed on and both wireless interfaces are enabled. |

Save a second backup after the tests pass. Label it with the device, date and release. Keep the original backup separate. A settings archive cannot recover a router that fails to boot.

## 5. Record results and maintain the router

Use the [verification worksheet](verification.md) to distinguish router checks from client browsing. Compare with the [two-unit field test record](test-record.md) before reporting a result. Keep passwords, device identifiers and backups out of public reports.

For a future firmware change, follow [Upgrade OpenWrt](upgrade.md) and check [Recovery decisions](recovery.md) first. Developers can reproduce the handbook build and tests in the [developer lab](developer.md).
