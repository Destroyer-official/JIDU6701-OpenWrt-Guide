# Reach a home service with WireGuard

**Advanced example.** Keep administration local. This split tunnel allows one remote device to reach one home service. It requires an endpoint you can reach from the internet.

A phone hotspot or carrier NAT often prevents inbound connections. A private WAN behind a router you administer may be reachable using upstream port forwarding. With carrier NAT and no inbound path, consider an outbound tunnel to a trusted endpoint you control or keep access local. Do not disable the firewall.

| Item | Example |
|---|---|
| Home service | `192.168.50.25` on TCP 443 |
| Router tunnel | `10.77.0.1/24` |
| Remote peer | `10.77.0.2/32` |
| Public endpoint | Your reachable hostname on UDP 51820 |

Choose non-overlapping addresses. Keep a wired administration session and backup.

1. Install `luci-proto-wireguard` and required tools and kernel support. Refresh LuCI. Under **Network → Interfaces** create a WireGuard interface with the router tunnel address, a locally generated key pair and the UDP listen port.
2. Generate a distinct key pair on the remote device. Exchange public keys only. In the router peer entry use that client's public key and only `10.77.0.2/32` as allowed IPs. Verify the return route.
3. Assign the interface to a new VPN zone. Reject input and forwarding by default, allow output. Permit only the VPN UDP listen port from WAN to the router for this service. Map the port on an upstream router you control if necessary.
4. Add a narrow forwarding rule from the VPN zone and peer IP to the selected LAN host and TCP port. Avoid general VPN-to-LAN forwarding. The LAN host must route replies through this IDU or have a return route to the tunnel network.
5. Configure the client with its tunnel address, the router public key, public endpoint and `192.168.50.25/32` as allowed IPs. Use persistent keepalive such as 25 seconds only when needed for NAT.
6. Test from a separate internet connection. Check handshake time, traffic counters and access to the selected service. Confirm unrelated services and router administration remain inaccessible.

To revoke access remove the peer and its rule. To undo the setup disable the tunnel and remove its rules and upstream port mapping. Keep keys and configuration QR codes private.

[OpenWrt WireGuard reference](https://openwrt.org/docs/guide-user/services/vpn/wireguard/server) · [Home](../README.md)
