# ADB over Tailscale

KernelSU / Magisk module: use **adb from anywhere** (Wi-Fi or mobile data) through your
[Tailscale](https://tailscale.com) network, with the port **closed to every other network**.

*Italiano più sotto.*

## Why

Android's Wireless debugging only works on the Wi-Fi network where you turned it on and switches itself off when
the network changes. This module makes adbd also listen on TCP port 5555 and puts a firewall in front of it that
lets in **only** connections coming from the Tailscale interface with a Tailscale address.

## What it does

- `post-fs-data.sh`: adds the firewall rules, then (only if they are in place) sets `service.adb.tcp.port=5555`
  before adbd starts.
- `service.sh`: netd flushes the `INPUT` chain when it starts, so the rules are checked every second for the first
  5 minutes and every 30 seconds after that, and put back if missing. If they cannot be put back, network adb is
  turned off.
- Rules (chain `ADB_TAILSCALE`, IPv4 and IPv6): loopback allowed; `tun+` from `100.64.0.0/10` /
  `fd7a:115c:a1e0::/48` allowed; everything else on port 5555 dropped.
- adb authorization still applies: only computers you have already allowed ("Allow USB debugging?") can connect.
- Log: `/data/adb/modules/adb_over_tailscale/log.txt`.

## Use

1. Install the Tailscale app on the phone and log in to the same tailnet as your PC.
2. Install the module zip from Releases (or build it with `python3 build_module.py 1`) and reboot.
3. With Tailscale on: `adb connect <phone Tailscale IP>:5555` (see `tailscale status` on the PC).

Turn Tailscale off on the phone and nobody can reach the port. To start it automatically after a reboot, set
Tailscale as "Always-on VPN" in Android settings (optional).

**Uninstall:** remove or disable the module and reboot.

## Notes

- For a few seconds during boot, between netd flushing the rules and `service.sh` putting them back, the port is
  not filtered. adb authorization still protects it.
- On Wi-Fi the phone still announces `_adb._tcp` over mDNS, but the port does not answer there.

## Tested on

- OnePlus 15, LineageOS 24.0, KernelSU Next, Tailscale for Android; adb over 4G with Wi-Fi off.

## License

Apache-2.0.

---

## Italiano

Modulo KernelSU / Magisk per usare **adb da ovunque** (Wi-Fi o dati) attraverso la tua rete Tailscale, con la porta
5555 **chiusa a tutte le altre reti**.

1. Installa Tailscale sul telefono e accedi con lo stesso account del PC.
2. Installa lo zip del modulo e riavvia.
3. Con Tailscale acceso: `adb connect <IP Tailscale del telefono>:5555`.

Con Tailscale spento nessuno raggiunge la porta. Serve comunque il PC già autorizzato al debug. Per toglierlo:
disattiva o rimuovi il modulo e riavvia.
