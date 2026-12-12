#!/data/data/com.termux/files/usr/bin/bash
# One-time Termux setup for downloading from a Garmin Forerunner 410
# (ANTUSB2 dongle 0fcf:1008) on Android. Run from a checkout of this repo:
#
#   bash contrib/termux-setup.sh
#
# Installs git/python-lxml/pyusb/pyserial, creates ~/.antd, and installs
# contrib/termux-download.sh as ~/fr410-download. Pairing keys are never
# copied automatically; see the hints printed at the end.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DOWNLOAD_SRC="$REPO_DIR/contrib/termux-download.sh"
DOWNLOAD_DST="$HOME/fr410-download"

if [ ! -f "$DOWNLOAD_SRC" ]; then
    echo "error: $DOWNLOAD_SRC not found (run from a repo checkout)" >&2
    exit 1
fi

echo "==> Updating Termux packages"
pkg update -y
pkg install -y git python-lxml

echo "==> Installing Python dependencies"
pip install pyusb pyserial

echo "==> Creating ~/.antd"
mkdir -p "$HOME/.antd"
chmod 700 "$HOME/.antd"

echo "==> Installing download wrapper to $DOWNLOAD_DST"
cp "$DOWNLOAD_SRC" "$DOWNLOAD_DST"
chmod +x "$DOWNLOAD_DST"

echo
echo "Setup complete. Next steps:"
echo "  1. Plug the ANTUSB2 dongle into the phone (USB-C OTG adapter)."
echo "  2. Wake the FR410 and enable pairing if prompted."
echo "  3. Run:  $DOWNLOAD_DST"
echo "     (tap Allow on the Android USB permission dialog)"
echo
echo "Pairing: on first run the watch must accept pairing and a key is"
echo "saved to ~/.antd/known_devices.cfg. To reuse a key from another"
echo "machine instead, copy it before first run, e.g.:"
echo "  scp -P 8022 ~/.antd/known_devices.cfg <user>@<phone-ip>:/data/data/com.termux/files/home/.antd/known_devices.cfg"
echo
echo "Optional: run 'termux-setup-storage' once (tap Allow) so TCX files"
echo "under ~/storage/shared are reachable from other Android apps."
echo "Keep the phone awake/plugged in during a download and set Termux"
echo "battery optimisation to Unrestricted."
