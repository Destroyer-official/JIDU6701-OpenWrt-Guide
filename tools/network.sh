#!/bin/sh
# JIDU6J01 post-install checks. No settings writes, active Wi-Fi scans or reboots.
export LC_ALL=C
board=$(ubus call system board 2>/dev/null) || exit 2
field() { printf '%s\n' "$board" | jsonfilter -e "$1" 2>/dev/null; }
if [ "$(field '@.board_name')" != jiorouter,ax6000-jidu6j01 ] ||
   [ "$(field '@.release.target')" != mediatek/filogic ] ||
   [ "$(field '@.release.distribution')" != OpenWrt ]; then
    echo 'STOP: expected OpenWrt JIDU6J01 mediatek/filogic.'
    exit 2
fi
case "$1" in
    hotspot|gateway|bridge) mode=$1 ;;
    *) echo 'Choose hotspot, gateway or bridge.'; exit 2 ;;
esac
review=0
unknown=0
check() {
    case "$1" in REVIEW) review=$((review+1));; UNKNOWN) unknown=$((unknown+1));; esac
    printf '[%s] %s\n' "$1" "$2"
}
echo "JIDU6J01 / $mode / IPv4 network snapshot"
if [ "$(ubus call network.interface.lan status 2>/dev/null | jsonfilter -e '@.up' 2>/dev/null)" = true ]; then
    check PASS 'LAN interface is up'
else check REVIEW 'Check the LAN interface name and state'; fi
routes=$(ip -4 route 2>/dev/null)
dev=$(printf '%s\n' "$routes" | awk '$1=="default"{for(i=1;i<NF;i++) if($i=="dev"){print $(i+1);exit}}')
case "$dev" in
    '') check REVIEW 'No IPv4 default device in main routing table' ;;
    *) check PASS 'Default IPv4 path exists in main routing table' ;;
esac
if [ "$mode" != bridge ]; then
    if [ "$(cat /proc/sys/net/ipv4/ip_forward 2>/dev/null)" = 1 ]; then
        check PASS 'IPv4 forwarding enabled'
    else check REVIEW 'IPv4 forwarding unavailable or off'; fi
    if command -v nft >/dev/null; then
        if nft list table inet fw4 >/dev/null 2>&1; then
            check PASS 'fw4 table present (policy not tested)'
        else check REVIEW 'Check running firewall and custom rules'; fi
    else check UNKNOWN 'nft not installed'; fi
fi
if [ "$mode" = hotspot ]; then
    if [ -z "$dev" ]; then check UNKNOWN 'No default interface to check for association'
    elif ! command -v iw >/dev/null; then check UNKNOWN 'iw unavailable'
    elif iw dev "$dev" link 2>/dev/null | grep -q '^Connected to '; then
        check PASS 'Default device is an associated Wi-Fi client'
    else check REVIEW 'Default path is not a directly associated Wi-Fi client'; fi
fi
if [ "$mode" = bridge ]; then
    if [ "$(uci -q get dhcp.lan.ignore)" = 1 ]; then
        check PASS 'LAN DHCP ignore flag set (verify upstream lease separately)'
    else check REVIEW 'Verify only the main router serves DHCP on this LAN'; fi
fi
aps=$(ubus list 'hostapd.*' 2>/dev/null)
enabled=0
for ap in $aps; do
    if [ "$(ubus call "$ap" get_status 2>/dev/null | jsonfilter -e '@.status' 2>/dev/null)" = ENABLED ]; then
        enabled=$((enabled+1))
    fi
done
if [ "$enabled" -gt 0 ]; then check PASS "Enabled access points: $enabled"
elif [ "$mode" = hotspot ]; then check REVIEW 'No enabled home AP detected'
else check INFO 'No enabled AP detected. Wired-only use may be intentional.'; fi

if command -v nslookup >/dev/null; then
    if nslookup downloads.openwrt.org >/dev/null 2>&1; then check PASS 'Router DNS lookup succeeded'
    else check REVIEW 'DNS lookup failed. Check resolver and uplink'; fi
else check UNKNOWN 'No nslookup command'; fi
if command -v wget >/dev/null; then
    if wget -4 -q -T 12 -O /dev/null https://downloads.openwrt.org/ 2>/dev/null; then
        check PASS 'Router HTTPS request succeeded'
    else check REVIEW 'HTTPS failed. Check DNS, clock, CA bundle and uplink'; fi
else check UNKNOWN 'No wget command'; fi
echo "Router checks needing review: $review / unavailable: $unknown"
echo 'Always test an actual LAN client and an actual Wi-Fi client separately.'
echo 'END OF NETWORK SNAPSHOT'
[ "$review" -eq 0 ] && [ "$unknown" -eq 0 ] || exit 3
