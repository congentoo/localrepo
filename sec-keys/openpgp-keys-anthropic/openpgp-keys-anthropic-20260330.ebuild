# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="OpenPGP key used to sign Claude Code release manifests"
HOMEPAGE="https://claude.com/product/claude-code"

# The key is vendored in files/ (exported from keyserver.ubuntu.com), not fetched
# at build time, so the bytes are pinned and auditable. PV is the key's creation
# date; bump it on a key rotation.
#   UID: Anthropic Claude Code Release Signing <security@anthropic.com>
#   fpr: 31DD DE24 DDFA B679 F42D 7BD2 BAA9 29FF 1A7E CACE
S="${WORKDIR}"

LICENSE="public-domain"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

src_install() {
	insinto /usr/share/openpgp-keys
	newins "${FILESDIR}"/anthropic.asc anthropic.asc
}
