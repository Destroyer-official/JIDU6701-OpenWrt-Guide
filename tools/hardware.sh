#!/bin/sh
# Read-only local snapshot for a JIDU6701 already running OpenWrt.
# Use only fixed paths and selected fields. Never print raw configuration.
export LC_ALL=C
board=$(ubus call system board 2>/dev/null) || { echo 'STOP: OpenWrt system information unavailable.'; exit 2; }
field() { printf '%s\n' "$board" | jsonfilter -e "$1" 2>/dev/null; }
if [ "$(field '@.board_name')" != 'jiorouter,ax6000-jidu6j01' ] ||
   [ "$(field '@.release.target')" != 'mediatek/filogic' ] ||
   [ "$(field '@.release.distribution')" != 'OpenWrt' ]; then
    echo 'STOP: Expected OpenWrt JIDU6J01 mediatek/filogic.'
    exit 2
fi

number() {
    value=$(cat "$1" 2>/dev/null)
    case "$value" in ''|*[!0-9]*) echo '?' ;; *) echo "$value" ;; esac
}
report() { printf '[%-7s] %-14s %s\n' "$1" "$2" "$3"; }
counter() {
    case "$2" in
        '?') report UNKNOWN "$1" 'Counter unavailable' ;;
        0) report OK "$1" 0 ;;
        *) report REVIEW "$1" "$2" ;;
    esac
}

echo 'JIDU6J01 | OpenWrt hardware snapshot'
echo 'Shared board profile. Confirm the JIDU6701 label separately.'
version=$(field '@.release.version' | tr -cd '0-9A-Za-z._-')
kernel=$(field '@.kernel' | tr -cd '0-9A-Za-z._-')
report INFO System "OpenWrt $version / Linux $kernel"
if tr '\000' '\n' </proc/device-tree/compatible | grep -qx 'mediatek,mt7986a'; then
    report OK SoC 'MT7986A reported by device tree'
else
    report UNKNOWN SoC 'MT7986A identifier not found'
fi
cores=$(grep -c '^processor[[:space:]]*:' /proc/cpuinfo 2>/dev/null)
case "$cores" in
    4) report OK CPU '4 processors online' ;;
    0|'') report UNKNOWN CPU 'Processor count unavailable' ;;
    *) report REVIEW CPU "$cores processors online, expected 4" ;;
esac
awk '{printf "[INFO   ] Uptime         %.1f minutes\n",$1/60}' /proc/uptime
awk '/^MemTotal:/{t=$2}/^MemAvailable:/{a=$2}
END{if(t && a!="") printf "[INFO   ] Memory         %.1f MiB available / %.1f MiB OS-visible\n",a/1024,t/1024
else print "[UNKNOWN] Memory         Counters unavailable"}' /proc/meminfo
temp=$(number /sys/class/thermal/thermal_zone0/temp)
if [ "$temp" = '?' ]; then
    report UNKNOWN Temperature 'No thermal zone 0 reading'
else
    awk -v t="$temp" 'BEGIN{printf "[INFO   ] Temperature    %.1f C (thermal zone 0)\n",t/1000}'
fi

echo
echo 'Storage | counters, no raw flash reads'
df -k /overlay 2>/dev/null | awk '$NF=="/overlay" && $4~/^[0-9]+$/ {seen=1;printf "[INFO   ] Overlay        %.1f MiB free of %.1f MiB\n",$4/1024,$2/1024}
END{if(!seen)print "[UNKNOWN] Overlay        No persistent overlay reported"}'
counter 'UBI read-only' "$(number /sys/class/ubi/ubi0/ro_mode)"
counter 'UBI bad blocks' "$(number /sys/class/ubi/ubi0/bad_peb_count)"
report INFO 'UBI erase max' "$(number /sys/class/ubi/ubi0/max_ec)"
count=0
for part in /sys/class/mtd/mtd[0-9]*; do
    case "$part" in *[!0-9]) continue ;; esac
    [ -d "$part" ] || continue
    count=$((count+1))
    ecc=$(number "$part/ecc_failures")
    corrected=$(number "$part/corrected_bits")
    bad=$(number "$part/bad_blocks")
    level=REVIEW
    if [ "$ecc:$bad" = '0:0' ]; then
        level=OK
        [ "$corrected" = 0 ] || level=INFO
    fi
    case "$ecc:$bad:$corrected" in *'?'*) level=UNKNOWN ;; esac
    case "$ecc:$bad" in [1-9]*|*:[1-9]*) level=REVIEW ;; esac
    report "$level" "$(basename "$part")" "uncorrectable=$ecc corrected_bits=$corrected bad_blocks=$bad"
done
[ "$count" -eq 8 ] || report REVIEW Partitions "$count entries, reference layout has 8"

echo
echo 'Ethernet | logical link readings, not physical cable tests'
for port in lan1 lan2 lan3 lan4 wan; do
    base=/sys/class/net/$port
    if [ ! -d "$base" ]; then report UNKNOWN "$port" 'Interface not exposed'; continue; fi
    case "$(number "$base/carrier")" in
        1) link="up $(number "$base/speed") Mbps" ;;
        0) link='no link' ;;
        *) link='carrier unavailable or disabled' ;;
    esac
    rx=$(number "$base/statistics/rx_errors")
    tx=$(number "$base/statistics/tx_errors")
    level=INFO
    case "$rx:$tx" in [1-9]*|*:[1-9]*) level=REVIEW ;; esac
    report "$level" "$port" "$link / RX errors=$rx TX errors=$tx"
done

echo
echo 'Radios and USB | no network scan'
radios=0
for phy in /sys/class/ieee80211/phy*; do
    [ -d "$phy" ] && radios=$((radios+1))
done
if [ "$radios" -eq 2 ]; then report OK Radios '2 PHYs registered'
else report REVIEW Radios "$radios PHYs registered, check drivers or missing hardware"; fi
if command -v iw >/dev/null; then
    iw dev 2>/dev/null | awk '
    $1=="Interface" {role="other"}
    $1=="type" && $2=="AP" {role="access point"}
    $1=="type" && $2=="managed" {role="client"}
    $1=="channel" && $2~/^[0-9]+$/ {
      freq=$3; gsub(/[^0-9]/,"",freq)
      printf "[INFO   ] Wi-Fi          %s / channel %s / %s MHz\n",role,$2,freq; n++
    } END{if(!n)print "[UNKNOWN] Wi-Fi          No active channels reported"}'
    for iface in /sys/class/net/phy*-sta*; do
        [ -d "$iface" ] || continue
        iw dev "$(basename "$iface")" link 2>/dev/null | awk '
        $1=="signal:" && $2~/^-?[0-9]+$/ {print "[INFO   ] Client signal  "$2" dBm"; found=1}
        END{if(!found)print "[UNKNOWN] Client signal  No signal sample"}'
    done
else report UNKNOWN Wi-Fi 'iw unavailable'; fi
if [ -d /sys/bus/usb/devices ]; then
    devices=0
    for item in /sys/bus/usb/devices/[0-9]*-*; do
        [ -f "$item/idVendor" ] && devices=$((devices+1))
    done
    report INFO USB "$devices non-root devices enumerated (including hubs)"
else report UNKNOWN USB 'USB bus unavailable'; fi
echo
echo 'Review nonzero errors over time. A snapshot cannot certify physical health.'
echo 'END OF HARDWARE SNAPSHOT'
