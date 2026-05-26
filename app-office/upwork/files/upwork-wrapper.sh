#!/bin/bash
# Wrapper for Upwork desktop app running on system Electron.
# The app directory and native addons live under /usr/lib/upwork/.
# Uses electron-36 (slotted) to match the NODE_MODULE_VERSION of
# the bundled native addons.
exec electron-36 --gtk-version=3 /usr/lib/upwork/app "$@"
