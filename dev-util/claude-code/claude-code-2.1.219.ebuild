# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit verify-sig

DESCRIPTION="Claude Code - an agentic coding tool by Anthropic"
HOMEPAGE="https://claude.com/product/claude-code"

# Claude Code's official install is curl|bash: it fetches a version, a manifest
# of files, and one native binary from an unbranded GCS bucket. We add verify-sig:
# manifest.json is OpenPGP-signed by Anthropic's release key (see
# sec-keys/openpgp-keys-anthropic) and carries the per-platform sha256, so the
# signature chains to the binary. Provenance write-up:
#   claude-code-provenance-findings-2026-07-15.md (with the overlay maintainer notes).
#
# Trimmed to amd64 glibc (this is a personal amd64 overlay). ::gentoo's ebuild
# also carries arm64 + musl; re-add those SRC_URI branches if ever needed.
GCS_BUCKET="https://storage.googleapis.com/claude-code-dist-86c565f3-f756-42ad-8dfa-d59b1c096819/claude-code-releases"
OFFICIAL="https://downloads.claude.ai/claude-code-releases"
SRC_URI="
	${GCS_BUCKET}/${PV}/linux-x64/claude -> claude-amd64-glibc-${PV}
	verify-sig? (
		${OFFICIAL}/${PV}/manifest.json -> ${P}-manifest.json
		${OFFICIAL}/${PV}/manifest.json.sig -> ${P}-manifest.json.sig
	)"
S="${WORKDIR}"

LICENSE="all-rights-reserved"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
QA_PREBUILT="opt/bin/claude"

RDEPEND="sys-apps/ripgrep"

IUSE="cpu_flags_x86_avx cpu_flags_x86_avx2 +verify-sig"
REQUIRED_USE="cpu_flags_x86_avx cpu_flags_x86_avx2"

# Append (never override) — the verify-sig eclass already put gpg + gemato here.
BDEPEND+=" verify-sig? ( sec-keys/openpgp-keys-anthropic )"

RESTRICT="bindist mirror strip"

VERIFY_SIG_OPENPGP_KEY_PATH="/usr/share/openpgp-keys/anthropic.asc"

src_unpack() {
	# A single native binary (amd64 glibc) — nothing to extract; install from
	# DISTDIR. Verify provenance here when verify-sig is enabled.
	if use verify-sig; then
		# 1. manifest.json is OpenPGP-signed by Anthropic's release key.
		verify-sig_verify_detached \
			"${DISTDIR}/${P}-manifest.json" \
			"${DISTDIR}/${P}-manifest.json.sig"

		# 2. Tie our binary to the now-trusted manifest via its sha256.
		local want got
		want=$(sed -n '/"linux-x64":/,/}/p' "${DISTDIR}/${P}-manifest.json" \
			| grep -oiE '[a-f0-9]{64}') \
			|| die "no linux-x64 checksum in manifest.json"
		got=$(sha256sum "${DISTDIR}/claude-amd64-glibc-${PV}" | cut -d' ' -f1)
		[[ ${want} == "${got}" ]] \
			|| die "binary sha256 mismatch (signed ${want}, got ${got})"
		einfo "verify-sig: binary matches Anthropic-signed manifest"
	fi
}

src_compile() {
	:
}

src_install() {
	exeinto /opt/bin
	newexe "${DISTDIR}/claude-amd64-glibc-${PV}" claude

	insinto /etc/${PN}
	newins "${FILESDIR}/managed-settings-native.json" managed-settings.json
}

pkg_postinst() {
	if ! grep -q DISABLE_INSTALLATION_CHECKS /etc/claude-code/managed-settings.json; then
		ewarn "Ensure you run etc-update or dispatch-conf before executing claude."
		ewarn "Failure to properly integrate changes to /etc/claude-code/managed-settings.json"
		ewarn "may lead to claude installing itself to your homedir without asking."
	fi
}
