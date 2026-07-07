#!/bin/bash
# Wrapper for Upwork's bundled Electron.
#   --gtk-version=3             Chromium dlopens GTK4 while the bundle links
#                              GTK3; with both installed they collide and GTK
#                              aborts ("GTK 2/3 symbols detected"). Force GTK 3.
#   --ozone-platform-hint=auto  Run natively on Wayland when available (falls
#                              back to X11), so the compositor scales the app
#                              and draws proper decorations -- fixes the thin,
#                              undersized title bars on a scaled Wayland session.
#   WaylandWindowDecorations    Client-side window decorations under Wayland.
exec /opt/Upwork/upwork --gtk-version=3 --ozone-platform-hint=auto --enable-features=WaylandWindowDecorations "$@"
