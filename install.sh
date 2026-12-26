#!/bin/sh
# Other side (SoC / SBC), mDNS, API Server and Mode Monitor: asks, and installs only what is missing. Never fatal.
sh "$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)/scripts/oc-peer.sh" any "${1:-}" || true

# Removes leftovers of the old manual installer (oc_cancel_now_install.sh), if any.
L="$OC_KLIPPER_DIR/klippy/extras/oc_cancel_now.py"
if [ -L "$L" ]; then rm -f "$L" && echo "removed old link $L"; fi
for f in my-printer.cfg printer.base.cfg printer.my.macro.cfg; do
    C="$OC_CONFIG_DIR/$f"
    if [ -f "$C" ] && grep -q '^\[oc_cancel_now\]' "$C"; then
        sed -i '/^\[oc_cancel_now\]/d' "$C" && echo "removed old [oc_cancel_now] from $f"
    fi
done
exit 0
