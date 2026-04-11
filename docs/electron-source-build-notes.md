# Electron source build notes

## Target: Electron 36.3.2 (for Upwork 5.8.0.41 compatibility)

- Chromium: 136.0.7103.115
- Node.js: v22.15.1
- Disk: ~25GB+ (source + build)
- RAM: 8GB minimum

## Why source build is needed

The pre-built electron-bin crashes with "GTK 2/3 symbols detected" on
this system (GNOME + Xfce + Sway with mixed GTK 3/4). Building from
source against system GTK should resolve this.

## Build dependencies (Gentoo equivalents)

- sys-devel/clang (system clang, or use Chromium's bundled)
- x11-libs/gtk+:3
- x11-libs/libnotify
- media-libs/alsa-lib
- sys-libs/libcap
- net-print/cups
- x11-libs/libXtst
- x11-libs/libXScrnSaver
- dev-libs/nss
- dev-lang/python:3
- net-libs/nodejs

## Build steps (manual, not yet automated in ebuild)

```bash
git clone https://chromium.googlesource.com/chromium/tools/depot_tools.git
export PATH="$PWD/depot_tools:$PATH"

mkdir electron-build && cd electron-build
gclient config --name "src/electron" \
  --unmanaged https://github.com/electron/electron@v36.3.2
gclient sync --with_branch_heads --with_tags

cd src
gn gen out/Release --args='
  import("//electron/build/args/release.gn")
  is_component_build = false
  use_sysroot = false
  use_custom_libcxx = false
  use_system_harfbuzz = true
  use_system_freetype = true
  cc_wrapper = ""
'
ninja -C out/Release electron
```

## Status

- electron-bin:36 (36.4.0): packaged, crashes on this system
- electron-bin:41 (41.2.0): packaged, NODE_MODULE_VERSION mismatch with Upwork
- electron source build: not yet attempted, ebuild skeleton exists
