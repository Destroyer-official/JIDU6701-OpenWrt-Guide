# Ethernet gateway

**Worked example · Separate routed LAN.** Use a verified data-only WAN interface to obtain internet from an existing router or compatible modem. One Ethernet cable carries the uplink. The IDU runs DHCP and firewall policy for the home.

```text
Upstream LAN 192.168.1.0/24
       │
  Verified WAN (DHCP client)
  OpenWrt router
       │
  Home LAN 192.168.50.1/24 → computers and access points
```

## Map the port before use

The working test unit used a wireless uplink. Its outdoor-unit jack has not been validated as an ordinary WAN port. Do not plug a PC, modem or switch into a potentially powered port. Use only a confirmed standard Ethernet interface. If none is known, stop and use the wireless layout.

1. Keep the admin PC on a known LAN port and [back up](backups.md). Check **Network → Interfaces → Devices**. Verify the mapping of an unused, confirmed data-only LAN port by watching its link status with a second trusted device. Do not reassign the admin port.
2. If a documented WAN already exists, use that mapping. Otherwise, on a switch exposing individual Linux ports, remove only the selected spare port from the LAN bridge. If the interface uses VLAN tagging or the mapping is uncertain, stop. Never put an upstream connection on a port still bridged to the home LAN.
3. Under **Network → Interfaces**, edit or create **wan** as a DHCP client on the dedicated port. Assign it to the existing **wan** firewall zone. Verify input and forward are rejected or dropped, output is allowed and IPv4 masquerading is enabled. Permit only **lan → wan** forwarding for the baseline. Keep administration local.
4. Under **LAN**, set a distinct static subnet and enable its DHCP server. Example gateway .50.1 with pool start 100 and limit 100 gives .50.100 through .50.199. Attach home access points to **lan**. Disable competing uplinks if replacing them. Apply and reconnect.
5. Connect the verified uplink. Confirm the WAN lease and default route, then test DNS and web access from a home device. If the ISP requires PPPoE, tagging or a fixed address, obtain those exact settings from the provider. Do not guess VLAN numbers.

## Trade-offs and rollback

A private WAN behind another router usually introduces double NAT. Inbound services and some games may need a different design. For simple coverage on one network use [wired AP mode](access-point.md). Check IPv6 separately. An IPv4-only test does not verify IPv6 firewall behavior.

If the WAN gets a home-LAN address, unplug it and inspect bridge membership and subnet overlaps. To reverse the change, first disconnect the uplink, remove its interface assignment and return the spare port to the original bridge. Restore the previous settings archive if needed.

[Next: guest networks](isolation.md) · [Home](../README.md)
