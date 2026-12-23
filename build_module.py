#!/usr/bin/env python3
"""Builds the KernelSU / Magisk module zip "ADB over Tailscale".
Usage: python3 build_module.py <versionCode>
License: Apache-2.0
"""
import hashlib
import sys
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ver = int(sys.argv[1]) if len(sys.argv) > 1 else 1

prop = (
    "id=adb_over_tailscale\n"
    "name=ADB over Tailscale\n"
    f"version=v{ver}\n"
    f"versionCode={ver}\n"
    "author=Ture919\n"
    "description=Network adb on port 5555, reachable only from your Tailscale network "
    "(closed on Wi-Fi and mobile data). Disable the module and reboot to undo.\n"
)


def lf(p):
    return p.read_bytes().replace(b"\r\n", b"\n")


out = HERE / f"adb-over-tailscale-v{ver}.zip"
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    z.writestr("module.prop", prop)
    for name in ("common.sh", "post-fs-data.sh", "service.sh"):
        z.writestr(name, lf(HERE / "module" / name))
    z.writestr("skip_mount", "")
    for name in ("update-binary", "updater-script"):
        z.writestr(f"META-INF/com/google/android/{name}", lf(HERE / "module/META-INF/com/google/android" / name))

print(out, hashlib.sha256(out.read_bytes()).hexdigest())
