#!/usr/bin/env python3
"""Detect new Discord versions and generate ebuilds.

Probes Discord's CDN for new Linux releases, compares against
existing ebuilds, and generates new ones from the latest template.

Usage:
    discord-check-version.py              # check for new versions
    discord-check-version.py --generate   # check + generate ebuilds
    discord-check-version.py --full       # generate + manifest + md5-cache

Discord's version scheme is 0.0.N where N generally increments, though
versions may be skipped. The CDN URL is predictable:
https://dl.discordapp.net/apps/linux/VERSION/discord-VERSION.tar.gz
"""

import argparse
import subprocess
import sys
from pathlib import Path
from urllib.request import Request, urlopen
from urllib.error import URLError

SCRIPT_DIR = Path(__file__).resolve().parent
OVERLAY_DIR = SCRIPT_DIR.parent
EBUILD_DIR = OVERLAY_DIR / "net-im" / "discord"

CDN_BASE = "https://dl.discordapp.net/apps/linux"


def probe_version(version: str) -> bool:
    """HEAD-check if a version exists on Discord's CDN."""
    url = f"{CDN_BASE}/{version}/discord-{version}.tar.gz"
    try:
        req = Request(url, method="HEAD")
        req.add_header("User-Agent", "Mozilla/5.0")
        resp = urlopen(req, timeout=10)
        return resp.status == 200
    except URLError:
        return False


def get_current_versions() -> list[str]:
    """List ebuild versions in the overlay."""
    versions = []
    for ebuild in sorted(EBUILD_DIR.glob("discord-*.ebuild")):
        ver = ebuild.stem.removeprefix("discord-")
        versions.append(ver)
    return versions


def get_latest_template() -> tuple[str, Path] | None:
    """Find the latest ebuild to use as template."""
    candidates = []
    for ebuild in EBUILD_DIR.glob("discord-[0-9]*.ebuild"):
        ver = ebuild.stem.removeprefix("discord-")
        candidates.append((ver, ebuild))
    if not candidates:
        return None
    candidates.sort(key=lambda x: [int(p) for p in x[0].split(".")])
    return candidates[-1]


def generate_ebuild(version: str) -> Path | None:
    """Generate a new ebuild from the latest template."""
    target = EBUILD_DIR / f"discord-{version}.ebuild"
    if target.exists():
        print(f"  Already exists: {target.name}")
        return target

    latest = get_latest_template()
    if latest is None:
        print("  ERROR: No template ebuild found", file=sys.stderr)
        return None

    _, template = latest
    # Discord ebuilds use MY_PV="${PV/-r*/}" so a straight copy works
    # for simple version bumps (no patches to update).
    content = template.read_text()
    target.write_text(content)
    print(f"  Generated: {target.name} (from {template.name})")
    return target


def run_manifest(version: str) -> bool:
    """Run ebuild manifest for the new version."""
    ebuild = EBUILD_DIR / f"discord-{version}.ebuild"
    if not ebuild.exists():
        return False
    print(f"  Running: ebuild {ebuild.name} manifest")
    result = subprocess.run(
        ["ebuild", str(ebuild), "manifest"],
        cwd=str(EBUILD_DIR),
        capture_output=True, text=True,
    )
    if result.returncode != 0:
        # Try with sudo if permission denied
        print(f"  ebuild manifest returned {result.returncode}")
        if "Permission denied" in result.stderr or "write access" in result.stderr:
            print("  Hint: may need to run as root or set DISTDIR")
        return False
    print("  Manifest updated")
    return True


def run_md5_cache() -> bool:
    """Regenerate md5-cache for the overlay."""
    script = OVERLAY_DIR / ".ci" / "regen-md5-cache.sh"
    if not script.exists():
        print("  No .ci/regen-md5-cache.sh found, skipping")
        return False
    print("  Regenerating md5-cache...")
    result = subprocess.run(
        [str(script), str(OVERLAY_DIR)],
        capture_output=True, text=True,
    )
    return result.returncode == 0


def find_new_versions(current: list[str], scan_range: int = 10) -> list[str]:
    """Probe CDN for versions beyond the latest known."""
    if not current:
        print("  No current versions to scan from")
        return []

    # Parse latest version: 0.0.N
    latest = max(current, key=lambda v: [int(p) for p in v.split(".")])
    parts = latest.split(".")
    major, minor, patch = int(parts[0]), int(parts[1]), int(parts[2])

    new = []
    misses = 0
    max_consecutive_misses = 3
    print(f"  Scanning from {latest} (+1 to +{scan_range})...")
    for i in range(1, scan_range + 1):
        candidate = f"{major}.{minor}.{patch + i}"
        sys.stdout.write(f"    {candidate}... ")
        sys.stdout.flush()
        if probe_version(candidate):
            print("FOUND")
            new.append(candidate)
            misses = 0
        else:
            print("not found")
            misses += 1
            if misses >= max_consecutive_misses:
                break

    return new


def main():
    parser = argparse.ArgumentParser(
        description="Detect and generate Discord version bumps"
    )
    parser.add_argument(
        "--generate", action="store_true",
        help="Generate ebuilds for new versions",
    )
    parser.add_argument(
        "--full", action="store_true",
        help="Generate + manifest + md5-cache",
    )
    parser.add_argument(
        "--range", type=int, default=10,
        help="How many versions ahead to probe (default: 10)",
    )
    args = parser.parse_args()

    if args.full:
        args.generate = True

    print("=== Discord Version Check ===\n")

    current = get_current_versions()
    print(f"Overlay versions: {', '.join(current) or 'none'}")

    # Also check what Gentoo tree has
    gentoo_dir = Path("/var/db/repos/gentoo/net-im/discord")
    if gentoo_dir.is_dir():
        gentoo_versions = []
        for eb in gentoo_dir.glob("discord-*.ebuild"):
            gentoo_versions.append(eb.stem.removeprefix("discord-"))
        print(f"Gentoo tree versions: {', '.join(sorted(gentoo_versions))}")

    print()
    new_versions = find_new_versions(current, args.range)

    if not new_versions:
        print("\nNo new versions found.")
        return

    print(f"\nNew versions available: {', '.join(new_versions)}")

    if args.generate:
        print("\n--- Generating ebuilds ---")
        for ver in new_versions:
            ebuild = generate_ebuild(ver)
            if ebuild and args.full:
                run_manifest(ver)

        if args.full:
            run_md5_cache()

        print("\nDone. Review and commit:")
        print(f"  cd {EBUILD_DIR}")
        print(f"  git add -A && git diff --cached --stat")


if __name__ == "__main__":
    main()
