#!/usr/bin/env python3
"""Check for dev-util/claude-code updates, vendor the ebuild, re-sign, commit.

Forked/vendored copy of dev-util/claude-code lives in this overlay so we can
track upstream ahead of ::gentoo (e.g. to pick up TUI fixes fast). The ebuild
is fully ${PV}-parameterised — it just downloads one native binary from
Anthropic's release bucket — so a version bump is a straight copy + re-manifest.

Two channels are tracked:
    stable  -> keyworded "amd64 arm64"   (the default provider)
    latest  -> keyworded "~amd64 ~arm64" (testing)

On --apply the tool: downloads the binary, verifies its sha256 against the
official manifest.json (the ebuild fetches from an unbranded GCS bucket, so we
cross-check the bytes), generates the ebuild with channel-appropriate KEYWORDS,
runs `ebuild ... manifest` (reusing the pre-downloaded binary), refreshes
md5-cache, re-signs the gemato root Manifest, and commits explicit paths.

Usage:
    claude-code-update.py                    # show channel versions vs overlay
    claude-code-update.py --apply            # bump the stable channel
    claude-code-update.py --channel latest --apply
    claude-code-update.py --version 2.1.210 --channel latest --apply
"""

import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path
from urllib.error import URLError
from urllib.request import Request, urlopen

SCRIPT_DIR = Path(__file__).resolve().parent
OVERLAY_DIR = SCRIPT_DIR.parent
EBUILD_DIR = OVERLAY_DIR / "dev-util" / "claude-code"
PN = "claude-code"
CATEGORY = "dev-util"

# The gemato signing key for this overlay (same key git commits are signed with).
SIGN_KEY = "0xE27325A392D70FFB"

# Official release endpoint: channel pointers + per-version manifest.json (with
# sha256 checksums). This is the branded host used by upstream's bootstrap.sh.
OFFICIAL_BASE = "https://downloads.claude.ai/claude-code-releases"

# Channel -> KEYWORDS the generated ebuild gets.
CHANNELS = {
    "stable": "amd64 arm64",
    "latest": "~amd64 ~arm64",
}

# We vendor/verify the amd64 glibc build (this overlay is amd64). This is the
# SRC_URI rename target in the ebuild (`-> claude-amd64-glibc-${PV}`) and the
# manifest.json platform key.
DIST_PLATFORM = "linux-x64"
DIST_NAME_TMPL = "claude-amd64-glibc-{ver}"
BINARY_URL_TMPL = (
    "https://storage.googleapis.com/"
    "claude-code-dist-86c565f3-f756-42ad-8dfa-d59b1c096819/"
    "claude-code-releases/{ver}/linux-x64/claude"
)

# Anthropic's release signing key (vendored in the sec-keys package) and its
# fingerprint. manifest.json.sig is a detached OpenPGP signature over the
# manifest; verifying it anchors the sha256 in a real Anthropic signature.
KEY_FILE = (OVERLAY_DIR / "sec-keys" / "openpgp-keys-anthropic"
            / "files" / "anthropic.asc")
SIGNING_FPR = "31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE"


def _get(url: str, timeout: int = 15) -> bytes:
    req = Request(url, headers={"User-Agent": "claude-code-update/1"})
    return urlopen(req, timeout=timeout).read()


def get_channel_version(channel: str) -> str | None:
    """Read the version a channel currently points at."""
    try:
        ver = _get(f"{OFFICIAL_BASE}/{channel}").decode().strip()
    except URLError as e:
        print(f"  ERROR: could not read channel '{channel}': {e}", file=sys.stderr)
        return None
    if not re.match(r"^\d+\.\d+\.\d+", ver):
        print(f"  ERROR: '{channel}' returned unexpected content: {ver!r}",
              file=sys.stderr)
        return None
    return ver


def fetch_manifest(ver: str) -> bytes | None:
    """Raw manifest.json bytes (the exact bytes the signature covers)."""
    try:
        return _get(f"{OFFICIAL_BASE}/{ver}/manifest.json")
    except URLError as e:
        print(f"  ERROR: could not read manifest.json for {ver}: {e}",
              file=sys.stderr)
        return None


def verify_manifest_sig(ver: str, manifest: bytes) -> bool:
    """Verify manifest.json.sig against the vendored Anthropic key.

    Uses a throwaway keyring containing only that key, so a zero exit from
    `gpg --verify` already means the signature is from Anthropic's release key.
    """
    if not KEY_FILE.exists():
        print(f"  ERROR: signing key not found at {KEY_FILE}", file=sys.stderr)
        return False
    try:
        sig = _get(f"{OFFICIAL_BASE}/{ver}/manifest.json.sig")
    except URLError as e:
        print(f"  ERROR: could not fetch manifest.json.sig: {e}", file=sys.stderr)
        return False
    with tempfile.TemporaryDirectory(prefix="cc-gpg-") as td:
        home = Path(td)
        home.chmod(0o700)
        (home / "m.json").write_bytes(manifest)
        (home / "m.sig").write_bytes(sig)
        env = {**os.environ, "GNUPGHOME": str(home)}
        imp = subprocess.run(["gpg", "--batch", "--quiet", "--import",
                              str(KEY_FILE)], env=env, capture_output=True)
        if imp.returncode != 0:
            print(f"  ERROR: could not import key: {imp.stderr.decode()[:200]}",
                  file=sys.stderr)
            return False
        res = subprocess.run(
            ["gpg", "--batch", "--status-fd", "1", "--verify",
             str(home / "m.sig"), str(home / "m.json")],
            env=env, capture_output=True, text=True,
        )
    ok = res.returncode == 0 and f"VALIDSIG {SIGNING_FPR}" in res.stdout
    if not ok:
        print(f"  ERROR: manifest signature did NOT verify against "
              f"{SIGNING_FPR}\n{res.stdout}{res.stderr}", file=sys.stderr)
    return ok


def manifest_sha256(manifest: bytes) -> str | None:
    """The amd64 glibc binary's sha256 from a (verified) manifest.json."""
    checksum = (json.loads(manifest).get("platforms", {})
                .get(DIST_PLATFORM, {}).get("checksum"))
    if not checksum or not re.match(r"^[a-f0-9]{64}$", checksum):
        print(f"  ERROR: no valid {DIST_PLATFORM} checksum in manifest.json",
              file=sys.stderr)
        return None
    return checksum


def overlay_versions() -> list[str]:
    """All claude-code versions currently vendored, newest last."""
    versions = [eb.stem.removeprefix(f"{PN}-")
                for eb in EBUILD_DIR.glob(f"{PN}-*.ebuild")]
    versions.sort(key=lambda v: [int(p) for p in v.split(".")])
    return versions


def download_binary(ver: str, dest: Path) -> str:
    """Download the amd64 glibc binary to dest; return its sha256."""
    url = BINARY_URL_TMPL.format(ver=ver)
    print(f"  Downloading {url} ...")
    data = _get(url, timeout=600)
    dest.write_bytes(data)
    return hashlib.sha256(data).hexdigest()


def generate_ebuild(ver: str, channel: str) -> Path | None:
    """Copy the newest vendored ebuild as a template; set channel KEYWORDS."""
    target = EBUILD_DIR / f"{PN}-{ver}.ebuild"
    existing = overlay_versions()
    if not existing:
        print("  ERROR: no template ebuild to copy from", file=sys.stderr)
        return None
    template = EBUILD_DIR / f"{PN}-{existing[-1]}.ebuild"
    text = template.read_text()
    text = re.sub(r'^KEYWORDS=.*$', f'KEYWORDS="{CHANNELS[channel]}"',
                  text, flags=re.MULTILINE)
    target.write_text(text)
    print(f"  Generated {target.name} (KEYWORDS=\"{CHANNELS[channel]}\")")
    return target


def run(cmd: list[str], cwd: Path) -> subprocess.CompletedProcess:
    return subprocess.run(cmd, cwd=str(cwd), capture_output=True, text=True)


def run_manifest(ebuild: Path, distdir: Path) -> bool:
    """`ebuild ... manifest` reusing the pre-downloaded binary in distdir."""
    res = subprocess.run(
        ["ebuild", str(ebuild), "manifest"],
        cwd=str(EBUILD_DIR), capture_output=True, text=True,
        env={**os.environ, "DISTDIR": str(distdir)},
    )
    if res.returncode != 0:
        print(f"  Manifest failed: {res.stderr.strip()[:300]}", file=sys.stderr)
        return False
    print("  Manifest updated")
    return True


def refresh_md5_cache() -> bool:
    res = run(["pkgdev", "manifest", "--if-modified", f"{CATEGORY}/{PN}"],
              OVERLAY_DIR)
    if res.returncode != 0:
        print(f"  md5-cache refresh failed: {res.stderr.strip()[:300]}",
              file=sys.stderr)
        return False
    print("  md5-cache refreshed")
    return True


def gemato_sign() -> bool:
    """Re-sign the gemato root Manifest (whole-tree Merkle signature)."""
    res = run(["gemato", "create", "-p", "ebuild", "-c", "100000000",
               "-f", "-s", "-k", SIGN_KEY, "."], OVERLAY_DIR)
    if res.returncode != 0:
        print(f"  gemato sign failed: {res.stderr.strip()[:300]}", file=sys.stderr)
        return False
    verify = run(["gpg", "--verify", "Manifest"], OVERLAY_DIR)
    if "Good signature" not in verify.stderr:
        print(f"  gpg verify did not report Good signature:\n{verify.stderr}",
              file=sys.stderr)
        return False
    print("  Root Manifest re-signed (Good signature)")
    return True


def git_commit(ver: str, channel: str) -> bool:
    paths = [
        f"{CATEGORY}/{PN}/{PN}-{ver}.ebuild",
        f"{CATEGORY}/{PN}/Manifest",
        # Category + metadata hash-chain Manifests that gemato re-signing
        # rewrites (the root Manifest chains through them). Omitting these left
        # every vendor commit internally inconsistent — the signed root
        # referenced category/metadata files that never got committed.
        f"{CATEGORY}/Manifest",
        f"metadata/md5-cache/{CATEGORY}/{PN}-{ver}",
        f"metadata/md5-cache/{CATEGORY}/Manifest",
        f"metadata/md5-cache/Manifest",
        "metadata/Manifest",
        "Manifest",
    ]
    # Stage explicit paths only — never git add -A / a bare directory.
    run(["git", "add", *paths], OVERLAY_DIR)
    msg = (f"feat({CATEGORY}/{PN}): vendor {ver} ({channel} channel)\n\n"
           f"Track upstream ahead of ::gentoo. manifest.json.sig verified against "
           f"Anthropic's release key and the binary sha256 matched the signed "
           f"manifest before manifesting; gemato root re-signed.")
    res = run(["git", "commit", "-m", msg], OVERLAY_DIR)
    if res.returncode != 0:
        print(f"  Commit failed: {res.stdout.strip()} {res.stderr.strip()}",
              file=sys.stderr)
        return False
    print(f"  Committed: {res.stdout.strip().splitlines()[0]}")
    return True


def main() -> None:
    ap = argparse.ArgumentParser(description="Vendor/bump dev-util/claude-code")
    ap.add_argument("--apply", action="store_true",
                    help="Generate ebuild, verify, manifest, sign, commit")
    ap.add_argument("--channel", default="stable", choices=sorted(CHANNELS),
                    help="Release channel (default: stable)")
    ap.add_argument("--version",
                    help="Target a specific version instead of the channel pointer")
    args = ap.parse_args()

    print(f"=== claude-code update check ({args.channel}) ===\n")
    vendored = overlay_versions()
    print(f"  Vendored: {', '.join(vendored) or 'none'}")
    for ch in sorted(CHANNELS):
        print(f"  {ch:7s}-> {get_channel_version(ch) or '(error)'}")

    target = args.version or get_channel_version(args.channel)
    if target is None:
        sys.exit(1)
    print(f"\n  Target: {target} ({args.channel})")

    if target in vendored:
        print("  Already vendored — up to date.")
        return
    if not args.apply:
        print("\n  Run with --apply to vendor it.")
        return

    print()
    # Provenance: fetch the manifest, verify Anthropic's OpenPGP signature over
    # it, then trust its per-platform sha256.
    manifest = fetch_manifest(target)
    if manifest is None:
        sys.exit(1)
    if not verify_manifest_sig(target, manifest):
        sys.exit(1)
    print(f"  manifest.json.sig OK (signed by {SIGNING_FPR[-16:]})")
    expected = manifest_sha256(manifest)
    if expected is None:
        sys.exit(1)

    with tempfile.TemporaryDirectory(prefix="cc-dist-") as tmp:
        distdir = Path(tmp)
        binary = distdir / DIST_NAME_TMPL.format(ver=target)
        actual = download_binary(target, binary)
        if actual != expected:
            print(f"  sha256 MISMATCH\n    expected {expected}\n    got      {actual}",
                  file=sys.stderr)
            sys.exit(1)
        print(f"  sha256 OK ({actual[:16]}...)")

        ebuild = generate_ebuild(target, args.channel)
        if ebuild is None or not run_manifest(ebuild, distdir):
            sys.exit(1)

    if not refresh_md5_cache() or not gemato_sign():
        print("  Aborting before commit — tree left for inspection.", file=sys.stderr)
        sys.exit(1)
    git_commit(target, args.channel)

    print(f"\n  To install:\n    sudo emerge -av1 "
          f"={CATEGORY}/{PN}-{target}::localrepo\n")


if __name__ == "__main__":
    main()
