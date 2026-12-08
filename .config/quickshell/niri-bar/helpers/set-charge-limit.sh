#!/bin/sh
case "$1" in
    '' | *[!0-9]*) exit 2 ;;
esac
[ "$1" -ge 40 ] && [ "$1" -le 100 ] || exit 2
for f in /sys/class/power_supply/*/charge_control_end_threshold; do
    [ -e "$f" ] && echo "$1" > "$f"
done
conf=/etc/tlp.d/60-charge-limit.conf
[ -w "$conf" ] && echo "STOP_CHARGE_THRESH_BAT0=$1" > "$conf"
exit 0
