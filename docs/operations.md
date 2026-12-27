# Run and maintain OpenWrt

**For administrators.** Keep management on a trusted network. These examples use an authenticated SSH shell on your own OpenWrt router. Run them individually. Names, addresses and identifiers in command output are private.

## Read the system from the inside out

| Question | Router command | What to look for |
|---|---|---|
| Which board and build? | `ubus call system board` | Exact board ID, target, version and filesystem |
| Can it store changes? | `df -h /overlay /tmp` | Free persistent flash versus RAM |
| Is memory tight? | `free` | Available memory before adding services |
| Which LAN and uplink? | `ip -4 addr show` and `ip -4 route` | Distinct networks and a usable default path |
| Is the interface up? | `ifstatus wwan` | Replace wwan with your interface. Verify address, routes and DNS |
| What is the wireless link? | `iw dev` then `iw dev phy1-sta0 link` | Use the actual client name, frequency and signal |
| Are there pending edits? | `uci changes \| cut -d= -f1` | Resolve pending changes before another operation |
| Which services started? | `ubus list` and `logread \| tail -n 30` | Check service errors locally, never post raw logs |
| Is time correct? | `date` and `uptime` | Wrong clock can break package or TLS operations |

## Practice a reversible configuration change

Use a lab device. UCI is OpenWrt's configuration interface. A shell can stage changes across sessions. Keep LuCI closed during this exercise. Stop if there are pending changes or the section is unavailable.

```sh
uci get 'system.@system[0].hostname'
uci set 'system.@system[0].hostname=lab-router'
uci get 'system.@system[0].hostname'
uci revert 'system.@system[0].hostname'
uci get 'system.@system[0].hostname'
```

The final value should equal the first. This exercise does not commit or restart anything. A revert cannot recover a committed old value. For real changes, back up, review just the affected package, commit only that package and reload the affected service in a maintenance window. For network changes prefer LuCI's timed rollback and stay wired.

## Package hygiene

On **25.12** check `apk info` for installed packages. With a working clock and DNS, `apk update` refreshes repository metadata. For example, `apk add luci-app-sqm` installs the SQM interface and dependencies if available. Use official feeds matching the release, target and kernel. Never force dependencies or use a blanket package upgrade to change firmware. Older releases may use opkg.

Before an update, record the installed package list locally and compare it after boot. Check WAN, DHCP, DNS, guest separation and management access. Keep the previous backup until these checks pass. For monthly maintenance check the [stable release list](https://downloads.openwrt.org/), free space, unusual restarts, time sync and backup readability.

[Developer lab](developer.md) · [Home](../README.md)
