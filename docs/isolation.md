# Guest Wi-Fi and smart devices

**Worked example for a routed gateway.** An extra SSID on LAN still shares that LAN. Use a dedicated network for visitors. Keep a wired admin session and a backup. This IPv4 example requires separate testing for every active IP protocol.

| Traffic | Expected result |
|---|---|
| Guest to router DHCP and DNS | Allow only required ports |
| Guest to router management | Reject |
| Guest to home, IoT and upstream private devices | Reject |
| Guest to another station | Isolate and test |
| Guest to public internet | Permit after exclusions |

1. Check for subnet overlap. In **Network → Interfaces → Devices** add a bridge `br-guest` with no physical ports. Enable bring-up with no ports if offered. Create a static `guest` interface on it, for example `192.168.60.1/24`. Enable DHCP with start 100 and limit 50. Leave prefix assignment, RA and DHCPv6 off for this example.
2. Under **Network → Firewall**, assign guest alone to a new zone. Set input and forward to reject and output to accept. Keep masquerading on the upstream WAN. Create no guest-to-LAN or LAN-to-guest zone forwarding.
3. In **Traffic Rules**, allow guest to **This device** over IPv4 for UDP destination port 67 (DHCP) and a separate rule for TCP and UDP destination port 53 (DNS). Keep other guest input denied.
4. Before permitting internet forwarding, block guest access through WAN to upstream private devices. Add destination reject rules for the upstream management network, `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`, `100.64.0.0/10` and any other internal routes. Reject guest-to-WAN IPv6 for this example. Check these exclusions take priority over any broader accept rules. Only then allow guest forwarding to WAN.
5. In **Wireless**, add a protected AP with its own credentials. Attach it exclusively to guest. Enable client isolation under advanced settings. Start on one radio.

## Prove the boundary

With cellular data disabled, check the lease and visit a public website. Test the guest and LAN gateways' admin pages, a known LAN service and the upstream management page. All should be inaccessible. Test a second guest and IPv6 separately. A failed ping alone proves little. Isolation on one AP does not guarantee isolation across multiple radios.

If any test fails, disable the guest AP and check bridge membership, zones and rule ordering. To undo, remove the new AP, its rules, zone, interface and empty bridge in that order.

For IoT devices, repeat with a different subnet, zone and SSID. Start without internet forwarding. Allow only documented services from a trusted controller. Discovery across subnets may stop working.

[OpenWrt guest networks](https://openwrt.org/docs/guide-user/network/wifi/guestwifi/guest-wlan) · [Home](../README.md)
