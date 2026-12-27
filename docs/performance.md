# Reduce lag and measure usage

**Worked example with optional packages.** On 25.12 open **System → Package Manager** or **Software** and refresh the lists while online. Check available storage first. The package names in this handbook refer to the [25.12.7 LuCI feed](https://downloads.openwrt.org/releases/25.12.7/packages/aarch64_cortex-a53/luci/).

## Find the bottleneck

1. Use a wired PC. Disable alternate internet paths during testing. Check negotiated Ethernet speed.
2. On Windows run `ping -n 30 192.168.50.1`, substituting your gateway. Repeat for the upstream router if it answers and for two external destinations. Compare idle behavior with an active upload. Networks sometimes deprioritize ping.
3. Repeat in the target room over Wi-Fi with mobile data off. Record signal, band, upload, download, latency under load and time of day. A radio link rate is not a download speed.
4. If only the room suffers, try moving the AP or using Ethernet backhaul. If the phone link is poor, move the IDU towards the phone. If the phone itself runs slowly, test mobile reception before tuning the IDU.

## Smart Queue Management

Use SQM on the router carrying internet traffic. A bridged AP is usually the wrong place. Mobile connections vary, so no single rate will fit every hour.

1. Record offload settings and baseline rates. Install `luci-app-sqm` and dependencies. Look under **Network → SQM QoS** after refreshing.
2. Select the active uplink device from the default route. The logical interface `wwan` might use a device such as `phy1-sta0`. Disable software and hardware flow offloading for the test.
3. Start near 85% of repeatable low-end measured rates. For 40 Mbps down and 10 Mbps up, enter **34000** and **8500** kbit/s respectively. Try CAKE and `piece_of_cake.qos` if available. Use overhead appropriate to the link.
4. Retest with the same workload. Check CPU usage and `tc -s qdisc show` if available. Shaping counters should rise. Lower rates slightly if latency remains high. If performance collapses, turn off SQM and restore original offload settings.

## Usage reporting

For per-host bandwidth totals, try `luci-app-nlbwmon`. Check monitored subnets and accounting interval. Test a known transfer, then compare with provider figures before relying on estimates. For graphs use `luci-app-statistics` with just the collectors needed. Keep records local, inform network users and avoid excessive writes to internal flash.

[OpenWrt SQM](https://openwrt.org/docs/guide-user/network/traffic-shaping/sqm) · [Home](../README.md)
