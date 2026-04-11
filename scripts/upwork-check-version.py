#!/usr/bin/env python3
"""Detect, fetch, and mirror new Upwork desktop app versions.

Scans Upwork client logs and AUR for version/hash strings, probes the
CDN, downloads new .deb files, and uploads them as GitHub releases to
congentoo/upwork-dist for use as a distfiles mirror.

Usage:
    upwork-check-version.py --aur                  # check AUR for latest
    upwork-check-version.py --aur --mirror          # check + download + upload
    upwork-check-version.py --probe VERSION HASH    # probe a specific version
    upwork-check-version.py --mirror VERSION HASH   # fetch + upload one version

Requires: gh CLI (authenticated), curl
"""

import argparse
import hashlib
import re
import subprocess
import sys
import tempfile
from pathlib import Path
from urllib.request import Request, urlopen
from urllib.error import URLError

SCRIPT_DIR = Path(__file__).resolve().parent
# Overlay ebuild dir (if script lives in localrepo/scripts/)
OVERLAY_EBUILD_DIR = SCRIPT_DIR.parent / "app-office" / "upwork"
# Fallback: try sibling localrepo
if not OVERLAY_EBUILD_DIR.is_dir():
    OVERLAY_EBUILD_DIR = SCRIPT_DIR.parent / "localrepo" / "app-office" / "upwork"

GITHUB_REPO = "congentoo/upwork-dist"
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

# Curl args matching the headers above
CURL_HEADER_ARGS = [
    "-H", "sec-fetch-site: none",
    "-H", "sec-fetch-mode: no-cors",
    "-H", "sec-fetch-dest: empty",
    "-A", CDN_HEADERS["User-Agent"],
]

# Patterns found in Upwork logs and update URLs
VERSION_RE = re.compile(
    r"v(?P<ver>\d+_\d+_\d+_\d+)_(?P<hash>[0-9a-f]{16})"
)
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
    return ver.replace("_", ".")


def dotted_to_underscore(ver: str) -> str:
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
        for m in VERSION_RE.finditer(text):
            ver = underscore_to_dotted(m.group("ver"))
            found[ver] = m.group("hash")
        for m in URL_RE.finditer(text):
            ver = underscore_to_dotted(m.group("ver"))
            found[ver] = m.group("hash")
    return found


def probe_cdn(version: str, hash_: str) -> dict | None:
    """HEAD-check if a version exists on the CDN."""
    ver_us = dotted_to_underscore(version)
    filename = f"upwork_{version}_amd64.deb"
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
            "filename": filename,
            "size_mb": round(size / 1024 / 1024, 1),
            "last_modified": last_modified,
        }
    except URLError:
        return None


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


# --- GitHub mirror -----------------------------------------------------------

def gh_release_exists(version: str) -> bool:
    """Check if a GitHub release already exists for this version."""
    result = subprocess.run(
        ["gh", "release", "view", f"v{version}", "--repo", GITHUB_REPO],
        capture_output=True, text=True,
    )
    return result.returncode == 0


def gh_list_releases() -> list[str]:
    """List existing release tags."""
    result = subprocess.run(
        ["gh", "release", "list", "--repo", GITHUB_REPO,
         "--json", "tagName", "--jq", ".[].tagName"],
        capture_output=True, text=True,
    )
    if result.returncode != 0:
        return []
    return [t.removeprefix("v") for t in result.stdout.strip().split("\n") if t]


def download_from_cdn(url: str, dest: Path) -> bool:
    """Download a file from Upwork's CDN with the required headers."""
    print(f"  Downloading from CDN...")
    result = subprocess.run(
        ["curl", *CURL_HEADER_ARGS, "-fL", "--retry", "3",
         "--retry-delay", "3", "-o", str(dest), url],
        capture_output=False,
    )
    if result.returncode != 0:
        print(f"  ERROR: curl failed with code {result.returncode}")
        return False
    print(f"  Downloaded: {dest.name} ({dest.stat().st_size / 1024 / 1024:.1f} MB)")
    return True


def compute_sha256(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(8192), b""):
            h.update(chunk)
    return h.hexdigest()


def upload_to_github(version: str, hash_: str, filepath: Path) -> bool:
    """Create a GitHub release and upload the deb as an asset."""
    tag = f"v{version}"
    sha256 = compute_sha256(filepath)

    notes = (
        f"Upwork Desktop App {version} (amd64 .deb)\n\n"
        f"CDN hash: `{hash_}`\n"
        f"SHA256: `{sha256}`\n"
        f"Source: `{CDN_BASE}/v{dotted_to_underscore(version)}_{hash_}/"
        f"upwork_{version}_amd64.deb`\n\n"
        f"AUR ref: https://aur.archlinux.org/packages/upwork"
    )

    print(f"  Creating GitHub release {tag}...")
    result = subprocess.run(
        ["gh", "release", "create", tag,
         str(filepath),
         "--repo", GITHUB_REPO,
         "--title", f"Upwork {version}",
         "--notes", notes],
        capture_output=True, text=True,
    )
    if result.returncode != 0:
        print(f"  ERROR: gh release create failed:\n{result.stderr}")
        return False
    print(f"  Uploaded: {result.stdout.strip()}")
    return True


def mirror_version(version: str, hash_: str) -> bool:
    """Download from CDN and upload to GitHub as a release."""
    if gh_release_exists(version):
        print(f"  Release v{version} already exists on GitHub, skipping.")
        return True

    info = probe_cdn(version, hash_)
    if info is None:
        print(f"  ERROR: version {version} not found on CDN")
        return False

    print(f"  Mirroring {version} ({info['size_mb']} MB, {info['last_modified']})")

    with tempfile.TemporaryDirectory() as tmpdir:
        dest = Path(tmpdir) / info["filename"]
        if not download_from_cdn(info["url"], dest):
            return False
        if not upload_to_github(version, hash_, dest):
            return False

    return True


# --- Ebuild generation -------------------------------------------------------

def get_current_versions() -> list[str]:
    """List ebuild versions currently in the overlay."""
    if not OVERLAY_EBUILD_DIR.is_dir():
        return []
    versions = []
    for ebuild in sorted(OVERLAY_EBUILD_DIR.glob("upwork-*.ebuild")):
        ver = ebuild.stem.removeprefix("upwork-")
        if "_p" not in ver:  # skip old hex-encoded versions
            versions.append(ver)
    return versions


def get_latest_template() -> Path | None:
    if not OVERLAY_EBUILD_DIR.is_dir():
        return None
    candidates = []
    for ebuild in OVERLAY_EBUILD_DIR.glob("upwork-[0-9]*.ebuild"):
        ver = ebuild.stem.removeprefix("upwork-")
        if "_p" in ver or "-r" in ver:
            continue
        candidates.append((ver, ebuild))
    if not candidates:
        return None
    candidates.sort(key=lambda x: [int(p) for p in x[0].split(".")])
    return candidates[-1][1]


def generate_ebuild(version: str, hash_: str) -> Path | None:
    target = OVERLAY_EBUILD_DIR / f"upwork-{version}.ebuild"
    if target.exists():
        print(f"  Ebuild already exists: {target.name}")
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
    print(f"  Generated ebuild: {target.name} (from {template.name})")
    return target


# --- Main --------------------------------------------------------------------

def main():
    parser = argparse.ArgumentParser(
        description="Detect, fetch, and mirror Upwork desktop versions"
    )
    parser.add_argument(
        "--log-dir", type=Path,
        help="Upwork client log directory to scan",
    )
    parser.add_argument(
        "--aur", action="store_true",
        help="Check AUR for latest version",
    )
    parser.add_argument(
        "--probe", nargs=2, metavar=("VERSION", "HASH"),
        help="Probe CDN for a specific version and hash",
    )
    parser.add_argument(
        "--mirror", action="store_true",
        help="Download new versions and upload to GitHub as releases",
    )
    parser.add_argument(
        "--mirror-one", nargs=2, metavar=("VERSION", "HASH"),
        help="Mirror a specific version to GitHub",
    )
    parser.add_argument(
        "--generate", action="store_true",
        help="Generate overlay ebuild for new versions",
    )
    args = parser.parse_args()

    # Single probe mode
    if args.probe:
        ver, hash_ = args.probe
        info = probe_cdn(ver, hash_)
        if info:
            print(f"FOUND: {info['version']} ({info['size_mb']} MB, "
                  f"{info['last_modified']})")
            print(f"  URL: {info['url']}")
        else:
            print(f"NOT FOUND: {ver} hash={hash_}")
        return

    # Mirror a single specific version
    if args.mirror_one:
        ver, hash_ = args.mirror_one
        ok = mirror_version(ver, hash_)
        sys.exit(0 if ok else 1)

    print("=== Upwork Version Check ===\n")

    # Gather known versions
    current_ebuilds = get_current_versions()
    mirrored = gh_list_releases()
    print(f"Ebuild versions: {', '.join(current_ebuilds) or 'none'}")
    print(f"Mirrored releases: {', '.join(mirrored) or 'none'}")

    # Scan logs
    all_found: dict[str, str] = {}
    log_dirs = [args.log_dir] if args.log_dir else DEFAULT_LOG_DIRS
    for d in log_dirs:
        if d.is_dir():
            found = scan_logs(d)
            if found:
                print(f"\nLog scan ({d}):")
                for ver, hash_ in sorted(found.items()):
                    markers = []
                    if ver not in current_ebuilds:
                        markers.append("NEW-EBUILD")
                    if ver not in mirrored:
                        markers.append("NEW-MIRROR")
                    tag = f" [{', '.join(markers)}]" if markers else ""
                    print(f"  {ver}  hash={hash_}{tag}")
                all_found.update(found)

    # Check AUR
    if args.aur:
        print("\nChecking AUR...")
        aur = fetch_aur_version()
        if aur:
            ver, hash_ = aur
            markers = []
            if ver not in current_ebuilds:
                markers.append("NEW-EBUILD")
            if ver not in mirrored:
                markers.append("NEW-MIRROR")
            tag = f" [{', '.join(markers)}]" if markers else ""
            print(f"  AUR latest: {ver}  hash={hash_}{tag}")
            all_found[ver] = hash_
        else:
            print("  Could not fetch AUR PKGBUILD")

    # Find versions to act on
    new_for_mirror = {v: h for v, h in all_found.items() if v not in mirrored}
    new_for_ebuild = {v: h for v, h in all_found.items()
                      if v not in current_ebuilds}

    if new_for_mirror:
        print(f"\n--- New versions to mirror: {', '.join(sorted(new_for_mirror))} ---")
        for ver, hash_ in sorted(new_for_mirror.items()):
            info = probe_cdn(ver, hash_)
            if info:
                print(f"  CDN: {ver} ({info['size_mb']} MB, {info['last_modified']})")
                if args.mirror:
                    mirror_version(ver, hash_)
            else:
                print(f"  CDN: {ver} NOT FOUND (hash={hash_})")

    if new_for_ebuild and args.generate:
        print(f"\n--- Generating ebuilds ---")
        for ver, hash_ in sorted(new_for_ebuild.items()):
            generate_ebuild(ver, hash_)

    if not all_found:
        print("\nNo versions discovered. Try --aur or provide --log-dir.")

    print(f"\nAUR reference: https://aur.archlinux.org/packages/upwork")
    print(f"Mirror repo: https://github.com/{GITHUB_REPO}")


if __name__ == "__main__":
    main()
