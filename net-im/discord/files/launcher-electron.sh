#!/usr/bin/env bash
# Discord launcher using system Electron.
# Replaces the bundled Electron binary with electron-37.

declare -a discord_parameters

EBUILD_SECCOMP=false
EBUILD_WAYLAND=false

"${EBUILD_SECCOMP}" || discord_parameters+=( --disable-seccomp-filter-sandbox )

"${EBUILD_WAYLAND}" && \
[[ -n "${WAYLAND_DISPLAY}" ]] && discord_parameters+=(
	--enable-features=UseOzonePlatform
	--ozone-platform=wayland
	--enable-wayland-ime
)

# Disable breaking updates (managed via ebuild)
@@DESTDIR@@/disable-breaking-updates.py

exec electron-@@ELECTRON_SLOT@@ @@DESTDIR@@/resources/app.asar "${discord_parameters[@]}" "$@"
