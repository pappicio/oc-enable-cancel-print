#!/bin/sh
# Removes what install_sbc.sh added. Run on the SBC as your normal user.
set -eu
N=oc-enable-cancel-print; U=oc_enable_cancel_print
K=${KLIPPER_DIR:-$HOME/klipper}
M=${MOONRAKER_DIR:-$HOME/moonraker}
C=${CONFIG_DIR:-$HOME/printer_data/config}
rm -f "$K/klippy/plugins/$U.py" "$K/klippy/extras/$U.py" "$M/moonraker/components/$U.py" "$C/$N.cfg"
sed -i "/^\[include $N\.cfg\]/d" "$C/printer.cfg"
sed -i "/^\[$U\]/d" "$C/moonraker.conf"
rm -rf "$HOME/$N"
echo "DONE. Now run: sudo systemctl restart moonraker klipper"
