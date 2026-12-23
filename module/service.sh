#!/system/bin/sh
# ADB over Tailscale (Ture919) - keeps the rules in place. When netd starts it flushes the INPUT chain and
# drops the rules added in post-fs-data: they are put back here right away (every second for the first 5
# minutes, then every 30 seconds). If they cannot be put back, network adb is turned off.
MODDIR=${0%/*}
. "$MODDIR/common.sh"
LOG="$MODDIR/log.txt"

check() {
    rules_ok && return 0
    apply_rules
    if rules_ok; then
        echo "$(date '+%F %T') rules restored" >> "$LOG"
    elif [ "$(getprop service.adb.tcp.port)" = "$PORT" ]; then
        setprop service.adb.tcp.port -1
        setprop ctl.restart adbd
        echo "$(date '+%F %T') rules NOT restored: network adb turned off" >> "$LOG"
    fi
}

i=0
while [ $i -lt 300 ]; do
    check
    sleep 1
    i=$((i + 1))
done
while true; do
    check
    sleep 30
done
