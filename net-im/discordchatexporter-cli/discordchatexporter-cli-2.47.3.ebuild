# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Export Discord chat logs to a file (self-contained .NET CLI)"
HOMEPAGE="https://github.com/Tyrrrz/DiscordChatExporter"
# Upstream ships a self-contained linux-x64 build (bundles its own CoreCLR),
# so no dev-dotnet/dotnet-runtime dependency is needed.
SRC_URI="https://github.com/Tyrrrz/DiscordChatExporter/releases/download/${PV}/DiscordChatExporter.Cli.linux-x64.zip -> ${P}-linux-x64.zip"
S="${WORKDIR}"

# MIT for DiscordChatExporter itself; the self-contained bundle also carries the
# .NET runtime and assorted assemblies, all under MIT/Apache-2.0/BSD.
LICENSE="Apache-2.0 BSD MIT"
SLOT="0"
KEYWORDS="-* ~amd64"
RESTRICT="mirror strip"

# The interop shims dlopen these lazily (ldd doesn't show them): OpenSSL for TLS
# to the Discord API, ICU for globalization / text handling. Confirmed against
# 2.47.3 — `--version` fails without them.
RDEPEND="
	dev-libs/icu
	dev-libs/openssl:0=
"
BDEPEND="app-arch/unzip"

# Prebuilt upstream binary — skip the usual ELF/host QA.
QA_PREBUILT="*"

src_install() {
	local destdir="/opt/${PN}"

	# Install the whole self-contained tree; the apphost resolves its sibling
	# assemblies relative to its own location.
	insinto "${destdir}"
	doins -r "${S}"/*
	# doins clears the exec bit; the launcher apphost needs it back (the .so's
	# are dlopen'd/mmap'd and don't).
	fperms +x "${destdir}/DiscordChatExporter.Cli"

	# Thin wrapper on PATH — exec the apphost by absolute path so it finds its
	# assembly dir regardless of how the wrapper was invoked.
	cat > "${T}/${PN}" <<-EOF || die
		#!/bin/sh
		exec "${destdir}/DiscordChatExporter.Cli" "\$@"
	EOF
	dobin "${T}/${PN}"
}

pkg_postinst() {
	elog "Installed as: ${PN}"
	elog ""
	elog "Reading history from a server you cannot add a bot to requires a user"
	elog "token, which is against Discord's ToS — use at your own risk and keep"
	elog "the token secret. Bot tokens are the supported path where you control"
	elog "the server. Usage:"
	elog "    ${PN} channels -t <token> -g <guildId>"
	elog "    ${PN} export   -t <token> -c <channelId> -f Json"
}
