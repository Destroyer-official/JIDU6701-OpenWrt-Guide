# Verify a working installation

**Existing OpenWrt only.** The network check tests the router in its current layout. It never configures radios, changes routing, reboots or writes firmware. It performs DNS and IPv4 HTTPS requests to downloads.openwrt.org. The remote site can see your public IP. Use the hardware snapshot instead if you need a local-only test.

## Start the check

On Windows extract the whole kit, run **START.cmd → N**, enter the IDU's private management address, then choose a layout. In bridged mode the IDU address may differ from your PC's gateway. Verify the SSH host key independently before authenticating. Option **8** opens local reports. Treat unexpected login banners as private.

On Linux or macOS substitute the IDU's address and use one of `hotspot`, `gateway` or `bridge`.

```sh
ssh -T root@192.168.50.1 'sh -s -- hotspot' < tools/network.sh
```

| Layout | Additional checks | Manual confirmation |
|---|---|---|
| Phone hotspot | Forwarding, fw4 table, associated default Wi-Fi client and enabled access point | Phone is the intended upstream. Test from another phone with its mobile data off. |
| Ethernet gateway | Forwarding and fw4 table | Verify a dedicated WAN and the expected upstream lease. |
| Bridged AP or switch | LAN DHCP ignore setting | Check the main router is the only DHCP server and confirm the client gateway. |

All modes inspect LAN state, the first default device in the main IPv4 routing table, AP status, DNS and an HTTPS fetch. An offline switch may intentionally lack an internet path. VPNs, multiple routes and custom interface names can require manual interpretation. A loaded firewall table does not prove guest isolation or safe policy. DNS and HTTPS from the IDU cannot establish client connectivity.

**Exit codes.** Zero means the checks for this layout completed without a review flag. Three means review or missing measurements. Two from the shell probe means wrong board, mode or missing system information. Treat any other nonzero exit, SSH failure or missing end marker as incomplete. The Windows wrapper stops on an incomplete probe.

## Demonstrate the client path

1. **Ethernet.** Turn off the computer's Wi-Fi, USB tethering and other fallback connections temporarily. Keep the phone hotspot active if it is the uplink. Check the Ethernet lease and gateway, then open a fresh HTTPS page. Re-enable previous connections after testing.
2. **Home Wi-Fi.** Connect a second device with cellular data disabled. Confirm an address and DNS, browse a fresh page and retest from the intended room. On a standalone gateway repeat with the computer off.
3. **Segmentation.** For a guest network, test internet and verify denial of home services and administration. Repeat with IPv6 where enabled. See [Guest checks](isolation.md).
4. **Reconnect.** During a maintenance window, restart only the uplink and record time until both clients work. Keep power stable. Do not perform disruption tests during an upgrade.
5. **Repeatability.** Run the same check at different times, note failures and compare results. A series on a single device still counts as one device.

## Evidence and open work

| Claim | Evidence or next requirement |
|---|---|
| Routed hotspot on JIDU6701 | One physical unit (Unit A). [Field record](test-record.md). Repeat on independent units. |
| Stock conversion to OpenWrt 25.12.6 | Two physical units on two stock releases (`R3.2.3` and `R2.0.19.5`) completed the same pinned route. Unit B was checked as a fresh install only. See the [install walkthrough](stock.md) and [field record](test-record.md). Direct Jio web-dashboard upload remains unsupported. |
| 25.12.6 → 25.12.7 | One upgrade with settings comparison on Unit A. Repeated dry runs are not additional upgrades. |
| Other versions, wired gateway and bridged AP | Documentation and simulated checks only. Need hardware reports per layout and version. |
| Restore from a configuration backup | One same-unit 25.12.7 settings restore and reboot passed on Unit A. See the [controlled test](test-record.md). No stock firmware recovery was attempted. |
| Original firmware recovery | No verified return procedure. Both units were backed up privately before flashing, but restoring those partitions was not exercised. [Stock install notes](stock.md). |
| Community success rates | Unknown. Report distinct units, failures, incomplete tests and denominator before drawing conclusions. |

## Submit a result

Use the [field report form](https://github.com/Destroyer-official/JIDU6701-OpenWrt-Guide/issues/new?template=field-report.yml) or the offline worksheet in GUIDE.html. Review the draft before sharing. Submit no device identifiers, network names, addresses or raw logs. Reports are voluntary, public and subject to selection bias. Do not equate software tests with independent hardware trials.

[Recovery decisions](recovery.md) · [Home](../README.md)
