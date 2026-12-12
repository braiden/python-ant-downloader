#!/data/data/com.termux/files/usr/bin/bash
# Download new activities from a Garmin Forerunner 410 via the ANTUSB2
# dongle (0fcf:1008) under Termux. Extra args are passed to the downloader,
# e.g. --force to re-download all history:
#
#   ~/fr410-download
#   ~/fr410-download --force
#
# Must be run on the phone in Termux (the Android USB permission dialog
# cannot be answered over SSH). The dongle must be plugged in via OTG.
set -euo pipefail

# Resolve the repo checkout: this script lives in contrib/ when run from
# the repo, or as ~/fr410-download when installed by termux-setup.sh.
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [ -f "$SCRIPT_DIR/../ant-downloader.py" ]; then
    REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
elif [ -f "$HOME/fr410/braiden/ant-downloader.py" ]; then
    REPO_DIR="$HOME/fr410/braiden"
else
    echo "error: cannot find ant-downloader.py (expected contrib/.. or ~/fr410/braiden)" >&2
    exit 1
fi

if ! command -v termux-usb >/dev/null 2>&1; then
    echo "error: termux-usb not found - run this inside Termux" >&2
    exit 1
fi

# Inner command executed by termux-usb with TERMUX_USB_FD set. Written to a
# file because termux-usb -e takes a single command string and ~ / $HOME
# are not expanded reliably through it.
INNER="$(mktemp "$HOME/.fr410-inner.XXXXXX.sh")"
trap 'rm -f "$INNER"' EXIT
cat > "$INNER" <<EOF
#!/data/data/com.termux/files/usr/bin/bash
cd "$REPO_DIR" || exit 1
exec python3 ant-downloader.py "\$@"
EOF
chmod +x "$INNER"

# Discover the dongle's usbfs path (bus/address can change between plugs).
DEVICE=""
for dev in $(termux-usb -l 2>/dev/null | tr -d '[]" ' | tr ',' ' '); do
    [ -n "$dev" ] || continue
    if termux-usb -r "$dev" >/dev/null 2>&1; then
        DEVICE="$dev"
        break
    fi
done
if [ -z "$DEVICE" ]; then
    echo "error: no USB device granted (is the ANTUSB2 dongle plugged in via OTG?)" >&2
    echo "devices seen: $(termux-usb -l 2>/dev/null)" >&2
    exit 1
fi

termux-wake-lock 2>/dev/null || true
trap 'termux-wake-unlock 2>/dev/null || true; rm -f "$INNER"' EXIT

echo "Using $DEVICE - tap Allow on the phone if prompted..."
# -E exports the fd as TERMUX_USB_FD, which Termux's patched libusb uses.
# termux-usb rejects extra positional args after the device, so embed any
# downloader args in the -e command string (inner script receives them as $@).
# With no args, "$INNER " would pass one empty arg - omit the trailing space.
if [ $# -gt 0 ]; then
    exec termux-usb -E -e "$INNER $*" "$DEVICE"
else
    exec termux-usb -E -e "$INNER" "$DEVICE"
fi
