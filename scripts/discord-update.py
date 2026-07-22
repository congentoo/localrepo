#!/usr/bin/env python3
"""Check for Discord updates, generate ebuild, commit, prompt for emerge.

Queries Discord's update API, compares with the overlay, and if a new
version is available: generates the ebuild, runs manifest, refreshes the
md5-cache, gemato-signs the root Manifest, commits, and prints the emerge
command (or opens a terminal if not interactive).

The generator is a within-family straight copy and refuses to span a
version-family change (e.g. 0.0.x -> 1.0.x, which reworked Discord's
packaging) — port those by hand.

Usage:
    discord-update.py           # check only
    discord-update.py --apply   # check + generate + commit + prompt
"""

import argparse
import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path
from urllib.request import Request, urlopen
from urllib.error import URLError

SCRIPT_DIR = Path(__file__).resolve().parent
OVERLAY_DIR = SCRIPT_DIR.parent
EBUILD_DIR = OVERLAY_DIR / "net-im" / "discord"
PN = "discord"

# gemato signing key (same key git uses for signed commits). See CLAUDE.md.
SIGNING_KEY = "0xE27325A392D70FFB"

# Discord release channels:
#   stable      - production release (default)
#   ptb         - Public Test Build
#   canary      - bleeding edge
#   development - internal dev builds
DISCORD_CHANNELS = ("stable", "ptb", "canary", "development")
DISCORD_API = "https://discord.com/api/updates/{channel}?platform=linux"


def get_latest_upstream(channel: str = "stable") -> tuple[str, str] | None:
    """Query Discord API for latest Linux version on a given channel."""
    url = DISCORD_API.format(channel=channel)
    try:
        req = Request(url)
        req.add_header("User-Agent", "Mozilla/5.0")
        resp = urlopen(req, timeout=10)
        data = json.loads(resp.read())
        return data["name"], data.get("pub_date", "")
    except (URLError, KeyError) as e:
        print(f"  ERROR: could not query Discord API ({channel}): {e}",
              file=sys.stderr)
        return None


def get_overlay_version() -> str | None:
    """Latest discord version in the overlay."""
    versions = []
    for eb in EBUILD_DIR.glob(f"{PN}-*.ebuild"):
        ver = eb.stem.removeprefix(f"{PN}-")
        versions.append(ver)
    if not versions:
        return None
    versions.sort(key=lambda v: [int(p) for p in v.replace("-r", ".").split(".")])
    return versions[-1]


def generate_ebuild(new_ver: str, current_ver: str) -> Path | None:
    """Copy the latest ebuild as template for the new version."""
    target = EBUILD_DIR / f"{PN}-{new_ver}.ebuild"
    if target.exists():
        print(f"  Ebuild already exists: {target.name}")
        return target

    # The straight copy is only safe within a version family. Discord's
    # 0.0.x -> 1.0.x jump changed the whole packaging model (single tarball
    # -> brotli .distro archives + node-module bootstrap), so copying across
    # families yields a broken ebuild. Refuse; the port must be done by hand.
    if new_ver.split(".")[:2] != current_ver.split(".")[:2]:
        print(f"  ERROR: version family changed ({current_ver} -> {new_ver}); "
              f"packaging may differ. Port the ebuild by hand — don't copy.",
              file=sys.stderr)
        return None

    template = EBUILD_DIR / f"{PN}-{current_ver}.ebuild"
    if not template.exists():
        print(f"  ERROR: template {template.name} not found", file=sys.stderr)
        return None

    # Discord ebuilds derive version from PV, so a straight copy works
    target.write_text(template.read_text())
    print(f"  Generated: {target.name}")
    return target


def run_manifest(ebuild: Path) -> bool:
    # Use a private temp dir as DISTDIR fallback when the system distdir
    # isn't writable by the current user. Put it on disk-backed /var/tmp,
    # not tmpfs /tmp — the 1.0.x .distro set is a few hundred MB and would
    # otherwise be pulled straight into RAM.
    with tempfile.TemporaryDirectory(prefix="discord-dist-", dir="/var/tmp") as tmpdir:
        env = os.environ.copy()
        env.setdefault("DISTDIR", tmpdir)
        result = subprocess.run(
            ["ebuild", str(ebuild), "manifest"],
            cwd=str(EBUILD_DIR),
            capture_output=True, text=True,
            env=env,
        )
    if result.returncode != 0:
        print(f"  Manifest failed: {result.stderr.strip()[:200]}")
        return False
    print(f"  Manifest updated")
    return True


def run_md5_cache() -> bool:
    """Refresh md5-cache for the discord package only.

    Scoped with an explicit target + --if-modified, the same discipline as
    staging explicit paths — a bare regen rewrites the whole repo's cache
    and dumps unrelated drift into the commit.
    """
    result = subprocess.run(
        ["pkgdev", "manifest", "--if-modified", f"net-im/{PN}"],
        cwd=str(OVERLAY_DIR),
        capture_output=True, text=True,
    )
    if result.returncode != 0:
        print(f"  md5-cache refresh failed: {result.stderr.strip()[:200]}")
        return False
    print("  md5-cache refreshed")
    return True


def gemato_sign() -> bool:
    """Re-sign the root Manifest (whole-tree Merkle signature).

    localrepo only signs the top-level Manifest; it hash-chains category and
    md5-cache Manifests down to the files. Run in the foreground (no capture)
    so a gpg pinentry prompt can reach the user if the key is locked.
    """
    result = subprocess.run(
        ["gemato", "update", "-q", "-t", "-p", "ebuild",
         "-c", "100000000", "-s", "-k", SIGNING_KEY, "."],
        cwd=str(OVERLAY_DIR),
    )
    if result.returncode != 0:
        print("  gemato signing failed — is the gpg key available?")
        return False
    print("  Manifest re-signed")
    return True


def git_commit(version: str) -> bool:
    # Stage explicit paths only — never a directory pathspec or git add -A.
    # The signed root Manifest hash-chains through the category and md5-cache
    # Manifests, so all of them belong in this one commit alongside the
    # ebuild and its md5-cache entry.
    paths = [
        f"net-im/{PN}/{PN}-{version}.ebuild",
        f"net-im/{PN}/Manifest",
        f"metadata/md5-cache/net-im/{PN}-{version}",
        "net-im/Manifest",
        "metadata/Manifest",
        "metadata/md5-cache/Manifest",
        "metadata/md5-cache/net-im/Manifest",
        "Manifest",
    ]
    subprocess.run(["git", "add", *paths],
                   cwd=str(OVERLAY_DIR), capture_output=True)
    result = subprocess.run(
        ["git", "commit", "-m", f"feat(net-im/{PN}): version bump to {version}"],
        cwd=str(OVERLAY_DIR),
        capture_output=True, text=True,
    )
    if result.returncode == 0:
        short = result.stdout.strip().split("\n")[0]
        print(f"  Committed: {short}")
        return True
    print(f"  Commit failed (nothing to commit?)")
    return False


def is_interactive() -> bool:
    """Check if stdout is a terminal."""
    return os.isatty(sys.stdout.fileno())


def prompt_emerge(atom: str):
    """Print or launch the emerge command."""
    cmd = f"sudo emerge -av1 ={atom}"

    if is_interactive():
        # We're in a terminal — just print and let the user run it
        print(f"\n  To install:\n    {cmd}\n")
    else:
        # Not in a terminal — open one via xdg
        print(f"  Opening terminal for emerge...")
        try:
            # xdg-terminal-exec is the freedesktop standard (2024+)
            subprocess.Popen(
                ["xdg-terminal-exec", "bash", "-c", f"{cmd}; exec bash"],
                start_new_session=True,
            )
        except FileNotFoundError:
            # Fallback: print the command
            print(f"\n  Run manually:\n    {cmd}")


def main():
    parser = argparse.ArgumentParser(description="Discord version bump tool")
    parser.add_argument(
        "--apply", action="store_true",
        help="Generate ebuild, commit, and prompt for emerge",
    )
    parser.add_argument(
        "--channel", default="stable", choices=DISCORD_CHANNELS,
        help="Release channel to check (default: stable)",
    )
    parser.add_argument(
        "--version",
        help="Target a specific version instead of querying the API",
    )
    parser.add_argument(
        "--list-channels", action="store_true",
        help="Show latest version on all channels and exit",
    )
    args = parser.parse_args()

    if args.list_channels:
        print("=== Discord Release Channels ===\n")
        for ch in DISCORD_CHANNELS:
            result = get_latest_upstream(ch)
            if result:
                ver, pub = result
                print(f"  {ch:12s}  {ver:10s}  ({pub})")
            else:
                print(f"  {ch:12s}  (error)")
        return

    print(f"=== Discord Update Check ({args.channel}) ===\n")

    current = get_overlay_version()
    print(f"  Overlay: {current or 'not found'}")

    if args.version:
        latest_ver = args.version
        print(f"  Target:   {latest_ver} (manually specified)")
    else:
        upstream = get_latest_upstream(args.channel)
        if upstream is None:
            sys.exit(1)
        latest_ver, pub_date = upstream
        print(f"  Upstream: {latest_ver} (published {pub_date})")

    if current == latest_ver:
        print(f"\n  Up to date.")
        return

    print(f"\n  UPDATE AVAILABLE: {current} -> {latest_ver}")

    if not args.apply:
        print(f"\n  Run with --apply to generate ebuild and commit.")
        return

    if current is None:
        print("  ERROR: no existing ebuild to use as template")
        sys.exit(1)

    print()
    ebuild = generate_ebuild(latest_ver, current)
    if ebuild is None:
        sys.exit(1)

    if not run_manifest(ebuild):
        print("  Aborting — fix manifest before committing.")
        sys.exit(1)

    if not run_md5_cache():
        print("  Aborting — fix md5-cache before committing.")
        sys.exit(1)

    if not gemato_sign():
        print("  Aborting — the Manifest must be signed before committing.")
        sys.exit(1)

    git_commit(latest_ver)

    atom = f"net-im/{PN}-{latest_ver}"
    prompt_emerge(atom)


if __name__ == "__main__":
    main()
