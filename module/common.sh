#!/system/bin/sh
# ADB over Tailscale (Ture919) - shared rules.
# Network adb on port 5555, reachable ONLY from the Tailscale network (VPN interface tun* with source in
# 100.64.0.0/10 or fd7a:115c:a1e0::/48). From Wi-Fi and mobile data the port is closed.
PORT=5555
CHAIN=ADB_TAILSCALE

apply_rules() {
    for T in iptables ip6tables; do
        $T -w -N $CHAIN 2>/dev/null
        $T -w -F $CHAIN
        $T -w -C INPUT -p tcp --dport $PORT -j $CHAIN 2>/dev/null || \
            $T -w -I INPUT 1 -p tcp --dport $PORT -j $CHAIN
        $T -w -A $CHAIN -i lo -j RETURN
    done
    iptables -w -A $CHAIN -i tun+ -s 100.64.0.0/10 -j RETURN
    ip6tables -w -A $CHAIN -i tun+ -s fd7a:115c:a1e0::/48 -j RETURN
    iptables -w -A $CHAIN -j DROP
    ip6tables -w -A $CHAIN -j DROP
}

# Are the rules in place, both IPv4 and IPv6?
rules_ok() {
    iptables -w -C INPUT -p tcp --dport $PORT -j $CHAIN 2>/dev/null && \
    ip6tables -w -C INPUT -p tcp --dport $PORT -j $CHAIN 2>/dev/null && \
    iptables -w -C $CHAIN -j DROP 2>/dev/null && \
    ip6tables -w -C $CHAIN -j DROP 2>/dev/null
}
