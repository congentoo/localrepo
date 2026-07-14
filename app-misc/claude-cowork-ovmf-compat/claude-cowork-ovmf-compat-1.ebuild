# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Debian-path OVMF firmware symlinks so Claude Desktop Cowork finds edk2 on Gentoo"
HOMEPAGE="https://claude.ai"

S="${WORKDIR}"

LICENSE="public-domain"
SLOT="0"
KEYWORDS="~amd64"

# Claude Desktop's Cowork feature boots a QEMU microVM and probes for OVMF
# firmware at the Debian/Ubuntu paths /usr/share/OVMF/OVMF_CODE{_4M,}.fd. Gentoo
# ships OVMF via sys-firmware/edk2-bin under /usr/share/edk2/OvmfX64/, so the
# probe finds nothing and the feature reports "unsupported"
# (virtualization_tools_missing). These compat symlinks bridge the gap.
#
# Only the raw 2M pair is linked: the app prefers OVMF_CODE_4M.fd, but Gentoo's
# 4M build is qcow2 (incompatible with the app's QEMU 'format=raw' pflash), so
# the probe falls back to OVMF_CODE.fd, which is raw. The app derives the vars
# template path by replacing OVMF_CODE -> OVMF_VARS, hence both symlinks.
RDEPEND="sys-firmware/edk2-bin"

src_install() {
	dosym ../edk2/OvmfX64/OVMF_CODE.fd /usr/share/OVMF/OVMF_CODE.fd
	dosym ../edk2/OvmfX64/OVMF_VARS.fd /usr/share/OVMF/OVMF_VARS.fd
}
