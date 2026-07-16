#!/usr/bin/env python3
"""Regenerate net-im/jitsi-meet-desktop's npm SRC_URI block and fix patchset.

net-im/jitsi-meet-desktop builds jitsi-meet-electron from source against a system
Electron. Instead of one self-hosted node_modules tarball, every npm dependency
is fetched individually from registry.npmjs.org via SRC_URI (like Rust CRATES);
the ebuild rewrites package-lock.json to point at the local distfiles and runs
`npm ci --offline`.

This script, given an upstream checkout, produces:
  * the SRC_URI npm block (unique registry tarballs, deterministic order), and
  * the node_modules fix patches, re-derived from transforms so they track
    upstream context shifts across bumps (hybrid patchset: our node_modules
    fixes are code here; the upstream-source patches under files/ are validated,
    not regenerated).

Usage:
  jitsi-meet-desktop-npm.py --srcdir <upstream-checkout> [--srcuri-out FILE]

The distname() here MUST match files/npm-vendor-lock.py.
"""
import argparse
import os
import subprocess
import sys
import tempfile

try:
    import json
except ImportError:  # pragma: no cover
    sys.exit("python3 required")

FILESDIR = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                        "..", "net-im", "jitsi-meet-desktop", "files")


def distname(url):
    """registry URL -> SRC_URI distfile name (scope-prefixed basename)."""
    rest = url.split("registry.npmjs.org/", 1)[1]
    fullname, basename = rest.split("/-/", 1)
    if fullname.startswith("@"):
        return f"{fullname[1:].split('/', 1)[0]}-{basename}"
    return basename


def npm_uris(lock):
    """Unique (url, distname) for every registry dep, sorted by distname."""
    seen = {}
    for meta in lock.get("packages", {}).values():
        url = meta.get("resolved", "")
        if "registry.npmjs.org/" not in url:
            continue
        seen[distname(url)] = url
    dupes = [n for n in seen if list(seen).count(n) > 1]
    if dupes:
        sys.exit(f"distname collisions: {dupes[:5]}")
    return sorted(seen.items())


def emit_srcuri(lock):
    lines = ["NPM_TARBALLS=\""]
    for name, url in npm_uris(lock):
        # Only rename when the flattened name differs from the URL basename
        # (i.e. scoped packages); otherwise `-> name` is a redundant rename.
        if url.rsplit("/", 1)[-1] == name:
            lines.append(f"\t{url}")
        else:
            lines.append(f"\t{url} -> {name}")
    lines.append("\"")
    return "\n".join(lines)


# --- node_modules fix transforms (hybrid: code, re-diffed per bump) -----------
# Each: relpath -> list of (old, new); replace_all=True items apply everywhere.
# Kept string-anchored (not line-anchored) so they survive upstream line shifts.

def _robotjs_warnings(text, path):
    subs = {
        "src/snprintf.c": [
            ("!q ? strlen(p) : (q-p);", "!q ? strlen(p) : (size_t)(q-p);"),
            ("!q ? precision : (q-str_arg);",
             "!q ? precision : (size_t)(q-str_arg);"),
            ("      const char *starting_p;\n",
             "#if defined(PERL_COMPATIBLE) || defined(LINUX_COMPATIBLE)\n"
             "      const char *starting_p;\n#endif\n"),
            ("      starting_p = p; p++;  /* skip '%' */",
             "#if defined(PERL_COMPATIBLE) || defined(LINUX_COMPATIBLE)\n"
             "      starting_p = p;\n#endif\n      p++;  /* skip '%' */"),
            ("(n>avail?avail:n)", "((size_t)n>avail?avail:(size_t)n)", True),
            ("const char *str_arg;      /* string address in case of string argument */",
             "const char *str_arg = NULL; /* string address in case of string argument */"),
        ],
        "src/keypress.c": [("\tunsigned long n;", "\tunsigned long n = 0;")],
        "src/robotjs.cc": [("\tbool down;", "\tbool down = false;")],
    }
    rel = path.split("@jitsi/robotjs/", 1)[1]
    for item in subs.get(rel, []):
        old, new = item[0], item[1]
        allrepl = len(item) > 2 and item[2]
        if old not in text:
            sys.exit(f"robotjs transform stale: {rel!r} missing {old[:40]!r}")
        text = text.replace(old, new) if allrepl else text.replace(old, new, 1)
    return text


def _squared_distance(text, path):
    # Both MMRGBColorSimilarToColor and MMRGBHexSimilarToColor share this exact
    # sqrt tail (differing only in how d1/d2/d3 are computed above), so one
    # replacement covers both occurrences.
    old = ("\t\treturn sqrt((double)(d1 * d1) +\n"
           "\t\t            (d2 * d2) +\n"
           "\t\t            (d3 * d3)) <= (tolerance * 442.0f);")
    new = ("\t\tfloat thr = tolerance * 442.0f;\n"
           "\t\treturn (double)(d1 * d1 + d2 * d2 + d3 * d3) <= (double)thr * (double)thr;")
    if text.count(old) != 2:
        sys.exit(f"squared-distance transform stale in {path} (found {text.count(old)}/2)")
    return text.replace(old, new)


def _screenshare_catch(text, path):
    old = ("""                    if (source) {
                        callback({ video: source });
                    } else {
                        callback(null);
                    }
                });""")
    new = ("""                    if (source) {
                        callback({ video: source });
                    } else {
                        callback(null);
                    }
                }).catch(err => {
                    // getSources rejects when screen capture is unavailable (e.g.
                    // no xdg-desktop-portal ScreenCast interface on this session).
                    // Deny the request gracefully instead of leaving an unhandled
                    // promise rejection.
                    console.error('Failed to get screen-share sources:', err);
                    callback(null);
                });""")
    if old not in text:
        sys.exit(f"screenshare transform stale in {path}")
    return text.replace(old, new, 1)


# relpath under node_modules -> (patch-basename, transform, always-applied?)
NODE_TRANSFORMS = [
    ("@jitsi/robotjs/src/snprintf.c", "robotjs-warnings", _robotjs_warnings),
    ("@jitsi/robotjs/src/keypress.c", "robotjs-warnings", _robotjs_warnings),
    ("@jitsi/robotjs/src/robotjs.cc", "robotjs-warnings", _robotjs_warnings),
    ("@jitsi/robotjs/src/rgb.h", "robotjs-squared-distance", _squared_distance),
    ("@jitsi/electron-sdk/screensharing/main.js", "screenshare-catch",
     _screenshare_catch),
]


def regenerate_node_patches(srcdir, version):
    """Re-derive the node_modules patches from transforms; write to files/."""
    nm = os.path.join(srcdir, "node_modules")
    if not os.path.isdir(nm):
        sys.exit(f"{nm} absent -- run `npm ci` in {srcdir} first")
    # group hunks per patch-basename (robotjs-warnings spans 3 files)
    groups = {}
    for rel, base, fn in NODE_TRANSFORMS:
        groups.setdefault(base, []).append((rel, fn))
    for base, items in groups.items():
        chunks = []
        for rel, fn in items:
            src = os.path.join(nm, rel)
            with open(src) as f:
                orig = f.read()
            new = fn(orig, "node_modules/" + rel)
            if new == orig:
                continue
            with tempfile.NamedTemporaryFile("w", delete=False) as tf:
                tf.write(new)
                tmp = tf.name
            diff = subprocess.run(
                ["diff", "-u", src, tmp], capture_output=True, text=True).stdout
            os.unlink(tmp)
            a = f"a/node_modules/{rel}"
            b = f"b/node_modules/{rel}"
            lines = diff.splitlines()
            lines[0] = "--- " + a
            lines[1] = "+++ " + b
            chunks.append("\n".join(lines))
        out = os.path.join(FILESDIR, f"jitsi-meet-desktop-{version}-{base}.patch")
        header = _PATCH_HEADERS.get(base, "")
        with open(out, "w") as f:
            f.write(header + "\n".join(chunks) + "\n")
        print(f"wrote {os.path.basename(out)} ({len(chunks)} file(s))")


def validate_source_patches(srcdir, version):
    """Dry-run the upstream-source patches (kept as files, not regenerated)."""
    for base in ("google-auth-external", "disable-updater", "webhid-call-control",
                 "disable-promo-close-page"):
        p = os.path.join(FILESDIR, f"jitsi-meet-desktop-{version}-{base}.patch")
        if not os.path.exists(p):
            print(f"note: {os.path.basename(p)} absent, skipping")
            continue
        r = subprocess.run(["patch", "-p1", "--dry-run", "-i", p],
                           cwd=srcdir, capture_output=True, text=True)
        status = "OK" if r.returncode == 0 else "FAILS -- needs rebase"
        print(f"source patch {base}: {status}")


_PATCH_HEADERS = {
    "robotjs-warnings":
        "Build @jitsi/robotjs warning-clean under GCC 14+ (fixes a real\n"
        "uninitialized-keycode bug in its UTF-8 typer; sign-compare and\n"
        "maybe-uninitialized noise). Regenerated by scripts/jitsi-meet-desktop-npm.py.\n\n",
    "robotjs-squared-distance":
        "USE=fast-color: squared-distance colour matching, dropping the per-pixel\n"
        "sqrt (algebraically equivalent, faster). Regenerated by the updater.\n\n",
    "screenshare-catch":
        "@jitsi/electron-sdk: catch the Wayland getSources() rejection so an\n"
        "unavailable screen-capture portal denies the request instead of throwing\n"
        "an unhandled rejection. Regenerated by the updater.\n\n",
}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--srcdir", required=True,
                    help="upstream checkout with package-lock.json (+ node_modules for patches)")
    ap.add_argument("--version", required=True)
    ap.add_argument("--srcuri-out", help="write the NPM_TARBALLS block here")
    ap.add_argument("--skip-patches", action="store_true")
    args = ap.parse_args()

    with open(os.path.join(args.srcdir, "package-lock.json")) as f:
        lock = json.load(f)
    non_registry = [m.get("resolved") for m in lock.get("packages", {}).values()
                    if m.get("resolved", "").startswith("http")
                    and "registry.npmjs.org/" not in m["resolved"]]
    if non_registry:
        sys.exit(f"non-registry deps present, file:// model breaks: {non_registry[:3]}")

    block = emit_srcuri(lock)
    n = block.count("\t")
    if args.srcuri_out:
        with open(args.srcuri_out, "w") as f:
            f.write(block + "\n")
        print(f"wrote SRC_URI block ({n} tarballs) to {args.srcuri_out}")
    else:
        print(block)

    if not args.skip_patches:
        regenerate_node_patches(args.srcdir, args.version)
        validate_source_patches(args.srcdir, args.version)


if __name__ == "__main__":
    main()
