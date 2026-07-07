#!/bin/bash
# Wrapper for Upwork's bundled Electron.
# Chromium dlopens GTK4 at runtime while the bundled Electron is linked
# against GTK3; on systems with both installed the two collide and GTK
# aborts ("GTK 2/3 symbols detected ... not supported"). Force GTK 3.
exec /opt/Upwork/upwork --gtk-version=3 "$@"
