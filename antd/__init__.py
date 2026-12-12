# Copyright (c) 2012, Braiden Kindt.
# All rights reserved.
# 
# Redistribution and use in source and binary forms, with or without
# modification, are permitted provided that the following conditions
# are met:
# 
#   1. Redistributions of source code must retain the above copyright
#      notice, this list of conditions and the following disclaimer.
# 
#   2. Redistributions in binary form must reproduce the above
#      copyright notice, this list of conditions and the following
#      disclaimer in the documentation and/or other materials
#      provided with the distribution.
# 
# THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDER AND CONTRIBUTORS
# ''AS IS'' AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
# LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS
# FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE
# COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT,
# INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING,
# BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
# LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
# CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT
# LIABILITY, OR TORT(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY
# WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
# POSSIBILITY OF SUCH DAMAGE.


import logging
import os

import antd.ant as ant
import antd.antfs as antfs
import antd.garmin as garmin
import antd.cfg as cfg
try:
    import antd.hw as hw
except ImportError:
    hw = None
try:
    import antd.tcx as tcx
except ImportError:
    tcx = None
try:
    import antd.connect as connect
except ImportError:
    connect = None

Host = antfs.Host
Beacon = antfs.Beacon
Core = ant.Core
Session = ant.Session
Channel = ant.Channel
Network = ant.Network
Device = garmin.Device

AntError = ant.AntError
AntTimeoutError = ant.AntTimeoutError
AntTxFailedError = ant.AntTxFailedError
AntChannelClosedError = ant.AntChannelClosedError
DeviceNotSupportedError = garmin.DeviceNotSupportedError

__all__ = [
    "UsbAntFsHost",
    "Host",
    "Beacon",
    "Core",
    "Session",
    "Channel",
    "Network",
    "Device",
    "AntError",
    "AntTimeoutError",
    "AntTxFailedError",
    "AntChannelClosedError",
    "DeviceNotSupportedError",
]


# vim: ts=4 sts=4 et
