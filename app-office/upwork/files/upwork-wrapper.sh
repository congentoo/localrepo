#!/bin/bash
# Wrapper for Upwork desktop app running on system Electron.
# The app directory and native addons live under /usr/lib/upwork/.
exec electron /usr/lib/upwork/app "$@"
