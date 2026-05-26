#!/usr/bin/env python3
"""Check for Discord updates, generate ebuild, commit, prompt for emerge.

Queries Discord's update API, compares with the overlay, and if a new
version is available: generates the ebuild, runs manifest, commits,
and prints the emerge command (or opens a terminal if not interactive).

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

    template = EBUILD_DIR / f"{PN}-{current_ver}.ebuild"
    if not template.exists():
        print(f"  ERROR: template {template.name} not found", file=sys.stderr)
        return None

    # Discord ebuilds derive version from PV, so a straight copy works
    target.write_text(template.read_text())
    print(f"  Generated: {target.name}")
    return target


def run_manifest(ebuild: Path) -> bool:
    # Use a private temp dir as DISTDIR fallback when the system
    # distdir isn't writable by the current user.
    with tempfile.TemporaryDirectory(prefix="discord-dist-") as tmpdir:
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
    script = OVERLAY_DIR / ".ci" / "regen-md5-cache.sh"
    if not script.exists():
        return False
    result = subprocess.run(
        [str(script), str(OVERLAY_DIR)],
        capture_output=True, text=True,
    )
    return result.returncode == 0


def git_commit(version: str) -> bool:
    # Stage only the discord ebuild dir and md5-cache — never use git add -A
    subprocess.run(
        ["git", "add",
         str(EBUILD_DIR),
         str(OVERLAY_DIR / "metadata" / "md5-cache" / f"net-im/{PN}-{version}")],
        cwd=str(OVERLAY_DIR), capture_output=True,
    )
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

    run_md5_cache()
    git_commit(latest_ver)

    atom = f"net-im/{PN}-{latest_ver}"
    prompt_emerge(atom)


if __name__ == "__main__":
    main()
