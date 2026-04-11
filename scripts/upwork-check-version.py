#!/usr/bin/env python3
"""Detect new Upwork desktop versions and generate ebuilds.

Scans Upwork client logs for version/hash strings, probes the CDN,
and optionally generates a new ebuild from the latest template.

Usage:
    upwork-check-version.py [--log-dir DIR] [--generate]
    upwork-check-version.py --probe VERSION HASH
"""

import argparse
import re
import sys
from pathlib import Path
from urllib.request import Request, urlopen
from urllib.error import URLError

SCRIPT_DIR = Path(__file__).resolve().parent
OVERLAY_DIR = SCRIPT_DIR.parent
EBUILD_DIR = OVERLAY_DIR / "app-office" / "upwork"

CDN_BASE = "https://upwork-usw2-desktopapp.upwork.com/binaries"

# Headers required by Upwork's CDN (CloudFlare WAF).
# Mimic the Electron auto-updater from an older version.
CDN_HEADERS = {
    "sec-fetch-site": "none",
    "sec-fetch-mode": "no-cors",
    "sec-fetch-dest": "empty",
    "User-Agent": (
        "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 "
        "(KHTML, like Gecko) Upwork/5.8.0 Chrome/100.0.4896.160 "
        "Electron/18.3.15 Safari/537.36"
    ),
}

# Patterns found in Upwork logs and update URLs
VERSION_RE = re.compile(
    r"v(?P<ver>\d+_\d+_\d+_\d+)_(?P<hash>[0-9a-f]{16})"
)
# Also match full download URLs
URL_RE = re.compile(
    r"upwork-usw2-desktopapp\.upwork\.com/binaries/"
    r"v(?P<ver>[\d_]+)_(?P<hash>[0-9a-f]+)/"
    r"upwork[_-](?P<pv>[\d.]+)[_-]"
)

DEFAULT_LOG_DIRS = [
    Path.home() / ".config" / "Upwork" / "logs",
    Path.home() / ".Upwork" / "logs",
    Path.home() / "src" / "gentoo" / "upwork-client-logs",
    Path("/tmp") / "upwork-client-logs",
]


def underscore_to_dotted(ver: str) -> str:
    """Convert '5_8_0_41' to '5.8.0.41'."""
    return ver.replace("_", ".")


def dotted_to_underscore(ver: str) -> str:
    """Convert '5.8.0.41' to '5_8_0_41'."""
    return ver.replace(".", "_")


def scan_logs(log_dir: Path) -> dict[str, str]:
    """Scan log files for version/hash pairs. Returns {version: hash}."""
    found = {}
    if not log_dir.is_dir():
        return found

    for logfile in sorted(log_dir.iterdir()):
        if not logfile.is_file():
            continue
        try:
            text = logfile.read_text(errors="replace")
        except OSError:
            continue

        # Match versioned CDN paths
        for m in VERSION_RE.finditer(text):
            ver = underscore_to_dotted(m.group("ver"))
            found[ver] = m.group("hash")

        for m in URL_RE.finditer(text):
            ver = underscore_to_dotted(m.group("ver"))
            found[ver] = m.group("hash")

    return found


def probe_cdn(version: str, hash_: str, fmt: str = "deb") -> dict | None:
    """Check if a version exists on the CDN. Returns info dict or None."""
    ver_us = dotted_to_underscore(version)
    if fmt == "deb":
        filename = f"upwork_{version}_amd64.deb"
    else:
        filename = f"upwork-{version}-1fc24.x86_64.rpm"

    url = f"{CDN_BASE}/v{ver_us}_{hash_}/{filename}"
    req = Request(url, method="HEAD")
    for k, v in CDN_HEADERS.items():
        req.add_header(k, v)

    try:
        resp = urlopen(req, timeout=10)
        size = int(resp.headers.get("Content-Length", 0))
        last_modified = resp.headers.get("Last-Modified", "unknown")
        return {
            "version": version,
            "hash": hash_,
            "url": url,
            "size_mb": round(size / 1024 / 1024, 1),
            "last_modified": last_modified,
        }
    except URLError:
        return None


def get_current_versions() -> list[str]:
    """List ebuild versions currently in the overlay."""
    versions = []
    for ebuild in sorted(EBUILD_DIR.glob("upwork-*.ebuild")):
        name = ebuild.stem  # upwork-5.8.0.41
        ver = name.removeprefix("upwork-")
        versions.append(ver)
    return versions


def get_latest_template() -> Path | None:
    """Find the latest simple-versioned ebuild to use as template."""
    candidates = []
    for ebuild in EBUILD_DIR.glob("upwork-[0-9]*.ebuild"):
        ver = ebuild.stem.removeprefix("upwork-")
        # Skip old hex-encoded versions
        if "_p" in ver or "-r" in ver:
            continue
        candidates.append((ver, ebuild))

    if not candidates:
        return None
    candidates.sort(key=lambda x: [int(p) for p in x[0].split(".")])
    return candidates[-1][1]


def generate_ebuild(version: str, hash_: str) -> Path | None:
    """Generate a new ebuild from the latest template."""
    target = EBUILD_DIR / f"upwork-{version}.ebuild"
    if target.exists():
        print(f"  Already exists: {target.name}")
        return target

    template = get_latest_template()
    if template is None:
        print("  ERROR: No template ebuild found", file=sys.stderr)
        return None

    content = template.read_text()
    content = re.sub(
        r'^UPWORK_HASH="[^"]*"',
        f'UPWORK_HASH="{hash_}"',
        content,
        flags=re.MULTILINE,
    )
    target.write_text(content)
    print(f"  Generated: {target.name} (from {template.name})")
    return target


def fetch_aur_version() -> tuple[str, str] | None:
    """Fetch the latest version info from AUR PKGBUILD."""
    url = "https://aur.archlinux.org/cgit/aur.git/plain/PKGBUILD?h=upwork"
    try:
        req = Request(url)
        resp = urlopen(req, timeout=10)
        text = resp.read().decode()
        ver_m = re.search(r"pkgver=(\S+)", text)
        hash_m = re.search(r"_hashver='(\S+)'", text)
        if ver_m and hash_m:
            return ver_m.group(1), hash_m.group(1)
    except URLError:
        pass
    return None


def main():
    parser = argparse.ArgumentParser(
        description="Detect new Upwork desktop versions"
    )
    parser.add_argument(
        "--log-dir",
        type=Path,
        help="Upwork client log directory to scan",
    )
    parser.add_argument(
        "--generate",
        action="store_true",
        help="Generate ebuild for any new version found",
    )
    parser.add_argument(
        "--probe",
        nargs=2,
        metavar=("VERSION", "HASH"),
        help="Probe CDN for a specific version and hash",
    )
    parser.add_argument(
        "--aur",
        action="store_true",
        help="Check AUR for latest version",
    )
    args = parser.parse_args()

    # Single probe mode
    if args.probe:
        ver, hash_ = args.probe
        info = probe_cdn(ver, hash_)
        if info:
            print(f"FOUND: {info['version']} ({info['size_mb']} MB, {info['last_modified']})")
            print(f"  URL: {info['url']}")
        else:
            print(f"NOT FOUND: {ver} hash={hash_}")
        return

    print("=== Upwork Version Check ===\n")

    current = get_current_versions()
    print(f"Ebuild versions: {', '.join(current) or 'none'}")

    # Scan logs
    all_found: dict[str, str] = {}
    log_dirs = [args.log_dir] if args.log_dir else DEFAULT_LOG_DIRS
    scanned = False
    for d in log_dirs:
        if d.is_dir():
            found = scan_logs(d)
            if found:
                print(f"\nLog scan ({d}):")
                for ver, hash_ in sorted(found.items()):
                    marker = " [NEW]" if ver not in current else ""
                    print(f"  {ver}  hash={hash_}{marker}")
                all_found.update(found)
                scanned = True
    if not scanned:
        print("\nNo log directories found to scan.")

    # Check AUR
    if args.aur:
        print("\nChecking AUR...")
        aur = fetch_aur_version()
        if aur:
            ver, hash_ = aur
            marker = " [NEW]" if ver not in current else ""
            print(f"  AUR latest: {ver}  hash={hash_}{marker}")
            all_found[ver] = hash_
        else:
            print("  Could not fetch AUR PKGBUILD")

    # Probe new versions on CDN
    new_versions = {v: h for v, h in all_found.items() if v not in current}
    if new_versions:
        print("\nProbing CDN for new versions...")
        for ver, hash_ in sorted(new_versions.items()):
            info = probe_cdn(ver, hash_)
            if info:
                print(f"  AVAILABLE: {ver} ({info['size_mb']} MB, {info['last_modified']})")
                if args.generate:
                    generate_ebuild(ver, hash_)
            else:
                print(f"  NOT FOUND: {ver} hash={hash_}")
    elif all_found:
        print("\nNo new versions found.")

    if not all_found:
        print("\nNo versions discovered. Try --aur or provide --log-dir.")

    print(f"\nAUR reference: https://aur.archlinux.org/packages/upwork")


if __name__ == "__main__":
    main()
