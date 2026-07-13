# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# Live ebuild: crates are fetched by cargo_live_src_unpack, no CRATES list.

# Cargo.toml declares edition 2024
RUST_MIN_VER="1.85.0"

inherit cargo gnome2-utils meson xdg git-r3

EGIT_REPO_URI="https://github.com/htkhiem/euphonica.git"

DESCRIPTION="MPD client with a focus on visuals, built with GTK4 and libadwaita"
HOMEPAGE="https://github.com/htkhiem/euphonica"

LICENSE="GPL-3+"
# Dependent crate licenses (as of 0.99.5-beta; live checkouts may vary)
LICENSE+="
    Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD-2 BSD ISC LGPL-2.1+
    MIT MPL-2.0 UoI-NCSA Unicode-3.0 ZLIB
"
SLOT="0"

# src/meson.build only passes --release to cargo when the meson buildtype is
# exactly 'release'; the eclass default 'plain' would ship a debug binary.
EMESON_BUILDTYPE="release"

# gtk4-rs 0.10 with the gnome_48 feature needs GTK 4.18; the adw crate is
# built with v1_8. openssl/sqlite/libsecret/pipewire are linked from the
# system by their -sys crates.
DEPEND="
    app-crypt/libsecret:=
    dev-db/sqlite:3=
    dev-libs/glib:2=
    dev-libs/openssl:0=
    >=gui-libs/gtk-4.18:4=
    >=gui-libs/libadwaita-1.8:1=
    media-video/pipewire:=
"
RDEPEND="${DEPEND}"
# clang: libspa-sys generates its bindings with bindgen at build time
BDEPEND="
    dev-libs/glib:2
    llvm-core/clang
    sys-devel/gettext
    virtual/pkgconfig
"

# rust does not use *FLAGS from make.conf, silence portage warning
QA_FLAGS_IGNORED="usr/bin/euphonica"

src_unpack() {
    git-r3_src_unpack
    cargo_live_src_unpack
}

src_prepare() {
    # xdg_src_prepare is banned in EAPI 8; inline what it did (env reset + default).
    xdg_environment_reset
    default

    # meson.build overrides CARGO_HOME to ${BUILD_DIR}/cargo-home; symlink it
    # to the eclass CARGO_HOME so cargo sees the vendored-crates config.toml
    # (same hack as media-sound/pwvucontrol / games-strategy/naev; BUILD_DIR
    # must be set here because cargo_env runs in a subshell).
    BUILD_DIR=${WORKDIR}/${P}-build
    mkdir -p -- "${BUILD_DIR}" || die
    ln -snf -- "${CARGO_HOME}" "${BUILD_DIR}"/cargo-home || die
}

src_configure() {
    local emesonargs=(
        # upstream defaults to the 'dev' profile (.Devel app id)
        -Dprofile=default
    )
    cargo_env meson_src_configure
}

src_compile() {
    cargo_env meson_src_compile
}

src_test() {
    cargo_env meson_src_test
}

src_install() {
    cargo_env meson_src_install
}

pkg_postinst() {
    xdg_pkg_postinst
    gnome2_schemas_update
}

pkg_postrm() {
    xdg_pkg_postrm
    gnome2_schemas_update
}
