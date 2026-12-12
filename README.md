# Python Ant Downloader (Python 3 port)

> Not sure how many people still use these old watches, but I like to keep
> mine going. I had enough of Garmin Express, so finally got around to
> trying an open source tool to get the data from it. I asked AI the best
> way and it discovered this project and ported it to Python 3 so it can
> work on modern Linux distros.
>
> — rp42

Tools for extracting data from Garmin wireless (ANT) GPS devices. The project goal is to support downloading data from GPS unit and upload to Garmin Connect. It doesn't support workout, profile, or activity uploads like the Windows "Garmin ANT Agent."

This software implements the [Garmin Device Interface Spec](http://www8.garmin.com/support/commProtocol.html) over an [ANT-FS](http://www.thisisant.com) transport. In theory it should work with any device implementing this stack. Early wireless Garmin devices should be supported, but newer hardware uses a different protocol. See "Supported Devices" below.

The software can be run as either a daemon or on-demand. In deamon mode it automatically saves TCX files to a configured directory whenever a paired device is within range and has new data. In on-demand mode the program just downloads once and terminates. The software also supports automatic upload to Garmin Connect.

> **Python 3 port — provenance and credit**
>
> This repository is a fork of
> [braiden/python-ant-downloader](https://github.com/braiden/python-ant-downloader)
> by **Braiden Kindt** (copyright 2012, BSD-2-Clause; see `LICENSE`).
> `antd/notif.py` is by **Ivan Kelly** (2012). All original copyright
> notices are retained unchanged in the source files and `LICENSE`.
>
> The Python 2 → Python 3 conversion in this fork was produced with the
> assistance of an AI coding assistant (Microsoft Copilot, Muse Ember
> model) at the request of the fork owner, who is not the original author
> and did not write the port by hand. The conversion is mechanical
> (syntax, `configparser`, `bytes`/`str` handling) plus three small
> bug fixes documented under "Python 3 port notes" below. The port was
> verified by the fork owner on real hardware (Forerunner 410 +
> ANTUSB2 `0fcf:1008`, Python 3.14 / Ubuntu 26.04: full history download
> of 112 runs and TCX export confirmed working).
>
> The bundled Garmin Connect / Strava upload plugins date from ~2015 and
> are almost certainly broken against current APIs — upload TCX files
> manually (e.g. Strava web UI) instead. Please report port bugs to this
> fork; please credit Braiden Kindt for the original implementation.

## Getting Help

Issues Tracker (original project): https://github.com/braiden/python-ant-downloader/issues

For Python 3 port issues, please open an issue on this fork.

## Supported Devices

So far this software software has been reported to work with:

  * 405
  * 405CX
  * 410

## Unsupported Devices

  * 610
  * 310
  * FR60
  * 910XT

These devices (and probably anything newer) appear to implement ANT-FS instead of "Garmin Device Interface API". You can try this: https://github.com/Tigge/Garmin-Forerunner-610-Extractor.

## Installing

### Prerequisites

 * Python 3 (verified on 3.14; code uses only stdlib + packages below)
 * [pyusb 1.0](https://github.com/walac/pyusb) - 0.4 will not work
 * [lxml](http://pypi.python.org/pypi/lxml)
 * pyserial (required for older hardware revisions of USB ANT Stick, and
   for the serial fallback path used with `0fcf:1008` sticks)
 * [requests](http://docs.python-requests.org/en/latest/) - only if you enable upload to garmin connect (plugin currently broken, see note above)
 * libusb-1.0

On Ubuntu most of these dependencies can be satisfied with:

    sudo apt-get install python3 python3-lxml python3-usb python3-serial libusb-1.0-0

### Manual Install

Clone this repository and run directly (no install step needed):

    git clone https://github.com/braiden/python-ant-downloader.git
    cd python-ant-downloader
    python3 ant-downloader.py --help

Or install as a package:

    pip install .

## Running

    $ ant-downloader --help

    usage: ant-downloader [-h] [--config f] [--daemon] [--verbose]
    optional arguments:
      -h, --help        show this help message and exit
      --config f, -c f  use provided configuration, defaults ~/.antd/antd.cfg,
      --daemon, -d      run in continuous search mode downloading data from any
                        availible devices, WILL NOT PAIR WITH NEW DEVICES
      --verbose, -v     enable all debugging output, NOISY: see config file to
                        selectively enable loggers

### First Time

Make sure you have permission to access the USB device. The minimal setup
(no custom udev rules) is to join the `dialout` group, which owns
`/dev/ttyUSB0` on Ubuntu:

    sudo usermod -aG dialout $USER

Log out and back in (or reboot) for the group to take effect. The
`0fcf:1008` ANTUSB2 stick is claimed by the kernel `usb_serial_simple`
driver and appears as `/dev/ttyUSB0`; the downloader tries libusb first
and automatically falls back to serial when the interface is busy or
permission is denied, so no driver unbinding is needed for this stick.
(For pure-bulk sticks without a serial bridge, libusb access via
`/dev/bus/usb` may still be required.)

Alternatively, grant world access with a udev rule in
`/etc/udev/rules.d/99-garmin.rules`:

    SUBSYSTEM=="usb", ATTR{idVendor}=="0fcf", ATTR{idProduct}=="1008", MODE:="666"

The first time you run the program it will need to pair with your GPS device. Make sure the the GPS unit is awake (press a button), and make sure pairing is enabled. Then just run <code>ant-downloader</code>. When prompted accept the pairing request on your GPS device. Once request is accepted a key is saved and you should not need to pair again.

You may also choose to enable "Force Downloads" on your device. This will cause all old data to be downloaded. WARNING, It will also upload all data to Garmin Connect.

Note: a full-history download over ANT is slow (~2-3 records/sec for
laps/tracks; 112 activities took ~11 minutes). Allow a generous timeout —
the raw dump is only written once the download completes. Use
`ant-downloader --force` to re-download all history even when the watch
reports no new data (e.g. after a failed Garmin Express sync left its
sync-state stale).

Also the device must not be claimed by the usbserial kernel module *for
the libusb path*.
if you get an error and dmesg says

     usb 3-1.2: usbfs: interface 0 claimed by usbserial_generic while 'ant-downloader' sets config #1

try unloading the 'usbserial' kernel module, or just use the serial
fallback (`/dev/ttyUSB0`) which works with the driver bound.

### Configuration

See antd.cfg from configuration options including where files are saved, and Garmin Connect login details. The file will be created in ~/.antd the first time you run the program.

## Python 3 port notes

Changes from the original Python 2 code (upstream unmaintained since 2021):

* Mechanical 2→3 conversion: `print()`, `configparser` (with `;` inline
  comments), `bytes`/`str` handling throughout the ANT layer
  (`tobytes()`/`hex()`, `msg[0]` instead of `ord(msg[0])`),
  `functools.reduce`, generator `return`, binary file modes for raw/TCX,
  `setuptools` instead of `distutils`.
* Optional dependencies (`requests`, `pynotify`, `usb`, `lxml`) are now
  guarded so the package imports without them; only the features needing
  them fail.
* `create_hardware()` falls back to serial on any libusb failure (busy /
  permission / not-found), not just "not found".
* Bug fixes (present in the Python 2 original, would have broken TCX):
  prefer the most-derived link protocol (`L001` over `L000`) when a device
  reports both; `extract_wpts` yielded the track header instead of the
  trackpoint data for `PID_TRK_DATA` packets.
