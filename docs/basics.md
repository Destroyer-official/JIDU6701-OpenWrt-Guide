# Your first 15 minutes

The indoor unit can connect devices in three distinct ways. Pick **one base layout** before adding features. This chapter assumes the router already runs OpenWrt. If you see the Jio login screen, go to [Install OpenWrt on a stock JIDU6701](stock.md).

| Layout | Connection to the internet | Who allocates addresses? | Best fit |
|---|---|---|---|
| Wired access point | Main router LAN → IDU LAN | Main router | Extend coverage with one home network |
| Ethernet gateway | Upstream modem or router → verified WAN | IDU on its own LAN | Separate household, guest and IoT networks |
| Wireless gateway | Phone hotspot → client radio | IDU on its own LAN | Internet without a wired uplink |

## Learn the labels

- **LuCI** is the OpenWrt administration website inside the router. You can use it without an internet connection.
- **LAN** is the network for your devices. **WAN** is the path towards the internet. A phone client interface often has the name **wwan**.
- **SSID** is a visible Wi-Fi name. An **access point** broadcasts one. A **client** joins one.
- **DHCP** hands out IP addresses, the gateway and DNS servers. A **gateway** is the next router on a traffic path. **DNS** looks up names.
- **Bridge** joins devices on the same local network. **NAT** lets a routed LAN share an upstream address. **Firewall zones** decide which traffic crosses each boundary.
- **/24** means subnet mask `255.255.255.0`. In `192.168.50.0/24`, addresses .1 through .254 are host addresses. Reserve a different subnet for each routed network.

## Connect without losing access

1. Check the case, power label and connectors. Stop if damaged or unstable. Use only a supply with the correct voltage, polarity, plug and current capacity. Leave the outdoor-unit connection unused unless you have verified its electrical role. Never assume a coloured jack is a safe data-only port.
2. Connect one computer to a confirmed LAN port. Keep upstream cables disconnected during initial setup. Use automatic IPv4 and DNS on the computer. Record old settings before changing them.
3. Find the Ethernet default gateway. Windows uses `ipconfig`, Linux uses `ip route`, and macOS shows Router under Network → Ethernet → Details → TCP/IP. A bridged AP may have a separate management address listed by your main router.
4. Open the known management address. For a new standard OpenWrt configuration, `192.168.1.1` is common. Do not assume it survived an earlier setup. Verify unexpected certificate or SSH identity changes independently.
5. In **Status → Overview**, check model, target, release and available space. In **System → Administration**, set a strong unique password for root. Keep web and SSH administration off WAN. Set the time zone and the actual wireless country.
6. Under **System → Backup / Flash Firmware**, [save a settings archive](backups.md). Keep the Ethernet session open. Record the current gateway, upstream subnet and DHCP range privately.

## Make one change at a time

Choose **Save** to stage a LuCI change. Review pending changes before **Save & Apply**. For changes to the LAN address, expect to renew the computer's lease and visit the new address. Keep rollback protection enabled. If confirmation fails, wait for the displayed rollback interval before trying the old address. Avoid force-apply.

**First checkpoint.** Reopen LuCI from the wired computer, confirm the backup exists, then choose your [access point](access-point.md), [Ethernet gateway](gateway.md) or [hotspot](hotspot.md) instructions. Start with the simplest layout that solves your problem.
