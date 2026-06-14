# localrepo

Personal Gentoo overlay for miscellaneous packages not in the main tree,
version bumps, divergent versions, and a custom profile.

## Scope

This is the main "catch-all" personal overlay. Narrower-scope packages
have been moved to dedicated overlays:

- [**llvm15**](https://github.com/congentoo/llvm15) — LLVM 15 toolchain
  - legacy Intel GPU OpenCL stack
- [**llvm14**](https://github.com/congentoo/llvm14) — LLVM 14 toolchain
  (sibling of llvm15)

Only packages that don't fit into the above live here.

## Packages

| Category    | Packages                                         |
| ----------- | ------------------------------------------------ |
| app-crypt   | bit-babbler (TRNG USB hardware)                  |
| app-office  | upwork (binary RPM repackage, multiple versions) |
| app-text    | doxygen (custom LLVM_COMPAT)                     |
| dev-python  | rye                                              |
| dev-util    | pygount, zk (Go zettelkasten tool)               |
| mail-client | nmh                                              |
| media-gfx   | pix (photo viewer)                               |
| net-im      | discord (binary, system-electron WIP)             |
| net-irc     | srain                                            |
| sys-power   | dptfxtract                                       |

## Custom profile

`profiles/local/linux/amd64/23.0/split-usr/llvm-hardened-desktop-gnome`
combines three stock Gentoo profiles:

- `default/linux/amd64/23.0/split-usr/hardened/`
- `default/linux/amd64/23.0/split-usr/llvm/`
- `default/linux/amd64/23.0/split-usr/desktop/gnome/`

This provides the LLVM-based toolchain with hardening defaults and GNOME
desktop USE flags.

## Notes

Some packages in this overlay track bleeding-edge or divergent versions
from the main tree. See individual package metadata.xml for details.

## Enabling the overlay

```ini
# /etc/portage/repos.conf/localrepo.conf
[localrepo]
location = /var/db/repos/localrepo
sync-type = git
sync-uri = https://github.com/congentoo/localrepo.git
auto-sync = yes
```

Then: `emerge --sync localrepo`.

## Signing & verification

Commits and the gemato root `Manifest` are GPG-signed with key
`0xE27325A392D70FFB` (Ivan Anishchuk; public key shipped at
`metadata/key.asc`).

**Verify on sync** — install the trust anchor and enable commit-signature
checking:

```bash
install -Dm644 /var/db/repos/localrepo/metadata/key.asc \
  /etc/portage/gnupg-keys/localrepo.asc
```
```ini
# add to /etc/portage/repos.conf/localrepo.conf
sync-git-verify-commit-signature = yes
sync-openpgp-key-path = /etc/portage/gnupg-keys/localrepo.asc
```

**Re-sign (maintainer)** — after any version bump or Manifest change, from
the repo root, then commit the regenerated `Manifest`:

```bash
~/.local/bin/gemato create -p ebuild -c 100000000 -f -s -k 0xE27325A392D70FFB .
gpg --verify Manifest   # -> Good signature
```

`-c 100000000` keeps sub-Manifests uncompressed (this repo's layout); `-f`
forces the re-sign. Only the root `Manifest` is signed. See
[CONTRIBUTING.md](CONTRIBUTING.md) for the full workflow.

## Related overlays

- [llvm15](https://github.com/congentoo/llvm15),
  [llvm14](https://github.com/congentoo/llvm14) (see above)

## Development

See [CONTRIBUTING.md](CONTRIBUTING.md) for the maintenance workflow and
[SECURITY.md](SECURITY.md) for the security policy.
