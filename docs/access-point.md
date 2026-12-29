# Wired access point and switch

**Worked example · One home network.** Use a LAN cable to carry internet to a different room. A printer, TV and laptop can remain on the main router's subnet. This layout does not require NAT on the IDU.

```text
Main router LAN ── single cable ── IDU LAN bridge
                                    ├── Wi-Fi clients
                                    └── spare verified LAN ports
```

## Plan addresses first

Suppose your main gateway is `192.168.1.1/24` and its DHCP pool is .100–.199. Reserve or exclude an unused address such as `192.168.1.2` for IDU management after checking the router inventory and static devices. A failed ping alone does not prove an address is free. If both routers currently have the same address, keep them disconnected until step 5.

1. With a computer connected only to the IDU by LAN, [back up settings](backups.md). Record the planned management address.
2. Under **Network → Interfaces → LAN → Edit**, set a static address on the main subnet, using the planned example .2 and subnet mask /24. Set the gateway and DNS for the IDU to the main router's .1 address. Keep the existing LAN bridge and at least one known management port.
3. Under **LAN → DHCP Server**, enable **Ignore interface** to stop DHCPv4 on this LAN. Under IPv6 settings disable local RA, DHCPv6 service and NDP proxy on that interface. Clear an existing LAN IPv6 prefix assignment if the IDU still advertises its own prefix. Let the main router supply IPv6.
4. Under **Network → Wireless**, attach each desired AP to **lan**. Choose WPA2-CCMP or compatible mixed WPA2/WPA3. For a first test use a different SSID. Disable an old wireless client uplink if present. Leave unused WAN ports disconnected.
5. Review and apply. Connect exactly one cable between LAN ports on the two routers, renew the computer's lease and open the new .2 address. Confirm the change within LuCI's timer. If the main router has no DHCP, use a temporary unused computer address on that subnet to confirm, then restore the computer's original settings.

## Verify and recover

The computer should obtain its address and gateway from the **main router**. Open both management pages, print a test page or reach another trusted device, then test the internet. For switch-only service, disable Wi-Fi after verifying a wired connection.

For coordinated Wi-Fi, use the same network name, security and password on both APs, with distinct clear channels where possible. The client decides when to roam. This alone does not create a managed mesh.

**If locked out**, disconnect the uplink and connect directly by cable. Give the PC an unused static address in the planned management subnet, check the new and previous management addresses, and revert the settings if needed. Restore automatic addressing afterwards. Never connect two parallel LAN cables to the same network.

**Isolation caveat.** A second SSID on this same bridge can still reach home devices. The [guest recipe](isolation.md) assumes a routed gateway. A bridged AP needs an upstream isolation design such as matching VLANs and upstream firewall rules.

[OpenWrt bridged AP reference](https://openwrt.org/docs/guide-user/network/wifi/wifiextenders/bridgedap) · [Home](../README.md)
