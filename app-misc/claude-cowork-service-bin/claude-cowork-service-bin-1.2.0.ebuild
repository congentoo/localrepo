# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit systemd unpacker

MY_PN="${PN/-bin/}"

DESCRIPTION="Native Linux backend for Claude Desktop Cowork (unofficial)"
HOMEPAGE="https://github.com/patrickjaja/claude-cowork-service"
SRC_URI="https://github.com/patrickjaja/claude-cowork-service/releases/download/v${PV}/${MY_PN}_${PV}_amd64.deb"

S="${WORKDIR}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="-* ~amd64"
IUSE="systemd"
RESTRICT="mirror strip bindist"

# The daemon shells out to the Claude Code CLI (>= 2.1.86) at runtime — it is
# packaged as dev-util/claude-code, so depend on it rather than telling the user
# to npm-install it. With USE=-systemd install an OpenRC user service instead of
# the upstream systemd user unit (exactly one init integration is installed).
RDEPEND="
	app-shells/bash
	>=dev-util/claude-code-2.1.86
	systemd? ( sys-apps/systemd )
	!systemd? ( >=sys-apps/openrc-0.62 )
"
# Optional: net-misc/socat (used as health-check fallback by the daemon).

QA_PREBUILT="*"

src_install() {
	# Binary: upstream .deb installs to /usr/bin/cowork-svc-linux
	if [[ -f "${S}/usr/bin/cowork-svc-linux" ]]; then
		dobin "${S}/usr/bin/cowork-svc-linux"
	else
		die "cowork-svc-linux binary not found in unpacked .deb (path changed upstream?)"
	fi

	if use systemd; then
		# Upstream ships a systemd *user* unit (.deb may place it in /lib or /usr/lib).
		local unit_src=""
		local candidate
		for candidate in \
			"${S}/usr/lib/systemd/user/claude-cowork.service" \
			"${S}/lib/systemd/user/claude-cowork.service" \
		; do
			if [[ -f "${candidate}" ]]; then
				unit_src="${candidate}"
				break
			fi
		done
		[[ -n "${unit_src}" ]] || die "claude-cowork.service unit file not found in unpacked .deb"
		systemd_douserunit "${unit_src}"
	else
		# OpenRC user-service equivalent (supervise-daemon; forwards the desktop
		# session env the daemon needs to spawn the Claude Code CLI). Installed as
		# a system template under /etc/user/init.d, visible to `rc-service --user`.
		exeinto /etc/user/init.d
		doexe "${FILESDIR}/claude-cowork"
	fi

	# Docs if shipped
	local doc_dir="${S}/usr/share/doc/${MY_PN}"
	if [[ -d "${doc_dir}" ]]; then
		dodoc -r "${doc_dir}/."
	fi
}

pkg_postinst() {
	elog "claude-cowork-service installed."
	elog ""
	if use systemd; then
		elog "Enable and start the user service:"
		elog "  systemctl --user daemon-reload"
		elog "  systemctl --user enable --now claude-cowork"
	else
		elog "Enable and start the OpenRC user service (as your login user):"
		elog "  rc-update --user add claude-cowork default"
		elog "  rc-service --user claude-cowork start"
		elog ""
		elog "XDG_RUNTIME_DIR must be set (it is on a normal login). The service"
		elog "forwards WAYLAND_DISPLAY/DISPLAY/DBUS_SESSION_BUS_ADDRESS and the"
		elog "compositor sockets from the session you start it in, so start it"
		elog "from inside your graphical session."
	fi
	elog ""
	elog "The Claude Code CLI (>= 2.1.86) is pulled in via dev-util/claude-code;"
	elog "without it on \$PATH the daemon starts but spawn() RPCs fail."
	elog ""
	elog "After the service is active, restart Claude Desktop fully so the Cowork"
	elog "VM boot succeeds (check ~/.config/Claude/logs/cowork_vm_node.log)."
	elog ""
	elog "This is an unofficial community service. Required because Anthropic's"
	elog "official Cowork bundle does not support this platform (yukonSilver)."
	elog "Upstream: https://github.com/patrickjaja/claude-cowork-service"
}
