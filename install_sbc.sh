#!/bin/sh
# Tunneled mode, run on the SBC as your normal user (no oc-plugin needed).
set -eu
N=oc-enable-cancel-print; U=oc_enable_cancel_print
SRC=$(cd "$(dirname "$0")" && pwd)
DEST=$HOME/$N
K=${KLIPPER_DIR:-$HOME/klipper}
M=${MOONRAKER_DIR:-$HOME/moonraker}
C=${CONFIG_DIR:-$HOME/printer_data/config}
[ "$(id -u)" != 0 ] || { echo "ERROR: don't run as root/sudo"; exit 1; }
[ -d "$K/klippy/extras" ] && [ -d "$M/moonraker/components" ] && [ -f "$C/printer.cfg" ] && [ -f "$C/moonraker.conf" ] ||
    { echo "ERROR: Klipper, Moonraker or config not found"; exit 1; }
if [ "$SRC" != "$DEST" ]; then mkdir -p "$DEST"; cp -r "$SRC/." "$DEST/"; fi

OC_KLIPPER_DIR=$K OC_CONFIG_DIR=$C sh "$DEST/install.sh"    # old manual install cleanup

E=$K/klippy/extras; [ -d "$K/klippy/plugins" ] && E=$K/klippy/plugins
ln -sfn "$DEST/klipper/$U.py" "$E/$U.py"
ln -sfn "$DEST/moonraker/$U.py" "$M/moonraker/components/$U.py"
ln -sfn "$DEST/klipper/$N.cfg" "$C/$N.cfg"
grep -qF "[include $N.cfg]" "$C/printer.cfg" || sed -i "1i [include $N.cfg]" "$C/printer.cfg"
grep -q "^\[$U\]" "$C/moonraker.conf" || printf '\n[%s]\n' "$U" >> "$C/moonraker.conf"

# keep the git checkouts clean for the update manager
for pair in "$K:klippy/extras/$U.py" "$M:moonraker/components/$U.py"; do
    R=${pair%%:*}; F=${pair#*:}
    if [ -d "$R/.git/info" ] && ! grep -qxF "$F" "$R/.git/info/exclude" 2>/dev/null; then
        echo "$F" >> "$R/.git/info/exclude"
    fi
done
echo "DONE. Now run: sudo systemctl restart moonraker klipper"
