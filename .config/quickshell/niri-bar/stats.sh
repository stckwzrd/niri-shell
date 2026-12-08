#!/bin/sh
cpu() {
    read -r _ user nice system idle iowait irq softirq _ < /proc/stat
    busy=$((user + nice + system + irq + softirq))
    total=$((busy + idle + iowait))
}
bytes() {
    rxb=0
    txb=0
    while read -r iface r _ _ _ _ _ _ _ t _; do
        case $iface in
            lo:) ;;
            *:)
                rxb=$((rxb + r))
                txb=$((txb + t))
                ;;
        esac
    done < /proc/net/dev
}
mem() {
    while read -r key val _; do
        case $key in
            MemTotal:) all=$val ;;
            MemAvailable:)
                ram=$(((all - val) * 100 / all))
                break
                ;;
        esac
    done < /proc/meminfo
}
speed() {
    sum=0
    cores=0
    for f in /sys/devices/system/cpu/cpu[0-9]*/cpufreq/scaling_cur_freq; do
        read -r khz < "$f"
        sum=$((sum + khz))
        cores=$((cores + 1))
    done
    freq=$((sum / cores / 1000))
}
net() {
    nmcli -t -f TYPE,STATE,CONNECTION device 2>/dev/null | awk -F: '$2=="connected" && ($1=="wifi" || $1=="ethernet") {print ($1=="wifi" ? "w" : "e"), $3; exit}'
}
bl=$(ls -d /sys/class/backlight/* 2>/dev/null | head -1)
bat=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -1)
hw=$(grep -lE 'k10temp|coretemp|zenpower' /sys/class/hwmon/*/name 2>/dev/null | head -1)
hw=${hw%/name}
cpu
pb=$busy
pt=$total
bytes
prx=$rxb
ptx=$txb
i=0
while true; do
    sleep 2
    cpu
    d=$((total - pt))
    [ "$d" -gt 0 ] && c=$(((busy - pb) * 100 / d)) || c=0
    pb=$busy
    pt=$total
    mem
    if [ $((i % 5)) = 0 ]; then
        disk=$(df --output=pcent / | tail -1 | tr -dc 0-9)
        n=$(net)
    fi
    i=$((i + 1))
    bri=100
    [ -n "$bl" ] && read -r now < "$bl/brightness" && read -r max < "$bl/max_brightness" && bri=$((now * 100 / max))
    cap=100
    chg=0
    if [ -n "$bat" ]; then
        read -r cap < "$bat/capacity"
        read -r status < "$bat/status"
        [ "$status" != Discharging ] && chg=1
    fi
    temp=0
    [ -n "$hw" ] && read -r milli < "$hw/temp1_input" && temp=$((milli / 1000))
    speed
    bytes
    rx=$(((rxb - prx) / 2))
    tx=$(((txb - ptx) / 2))
    prx=$rxb
    ptx=$txb
    echo "$c $ram $disk $bri $cap $chg $temp $freq $rx $tx ${n:--  off}"
done
