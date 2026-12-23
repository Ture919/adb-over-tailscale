#!/system/bin/sh
# ADB over Tailscale (Ture919) - before adbd starts: close port 5555 to everything but Tailscale and, only if
# the rules are in place, tell adbd to listen on that port too.
MODDIR=${0%/*}
. "$MODDIR/common.sh"
LOG="$MODDIR/log.txt"

apply_rules
if rules_ok; then
    setprop service.adb.tcp.port $PORT
    echo "$(date '+%F %T') post-fs-data: rules ok, port $PORT on" > "$LOG"
else
    echo "$(date '+%F %T') post-fs-data: rules NOT applied, port left off" > "$LOG"
fi
