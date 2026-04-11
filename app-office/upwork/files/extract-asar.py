#!/usr/bin/env python3
"""Extract an Electron asar archive to a directory.

Minimal implementation — only handles the common case (no integrity
fields, no unpacked files).  Good enough for Upwork's app.asar.

Usage: extract-asar.py <archive.asar> <output-dir>
"""

import json
import os
import struct
import sys


def read_uint32(f):
    return struct.unpack("<I", f.read(4))[0]


def extract(asar_path, out_dir):
    with open(asar_path, "rb") as f:
        # Chromium pickle header: 4 bytes payload size, then the payload
        # which itself is: 4 bytes header-string size, then the JSON.
        # Chromium pickle format:
        #   [0:4]  UInt32LE  pickle payload size
        #   [4:8]  UInt32LE  header size (includes string + alignment)
        #   [8:12] UInt32LE  header string size
        #   [12:16] UInt32LE (padding/unused)
        #   [16 : 16+header_str_size]  JSON header string
        # File data starts at offset 8 + header_size.
        _pickle_size = read_uint32(f)
        header_size = read_uint32(f)
        header_str_size = read_uint32(f)
        _padding = read_uint32(f)

        header_raw = f.read(header_str_size)
        # The header field may be padded with non-UTF-8 garbage after
        # the JSON object.  Find the end of the top-level JSON object
        # by matching braces, then decode only that portion.
        depth = 0
        json_end = 0
        for i, b in enumerate(header_raw):
            if b == ord("{"):
                depth += 1
            elif b == ord("}"):
                depth -= 1
                if depth == 0:
                    json_end = i + 1
                    break
        header = json.loads(header_raw[:json_end].decode("utf-8"))

        # File data starts at 8 + header_size (after the two size
        # fields and the padded header content).
        data_offset = 8 + header_size

        def walk(node, path):
            if "files" in node:
                os.makedirs(path, exist_ok=True)
                for name, child in node["files"].items():
                    walk(child, os.path.join(path, name))
            elif "offset" in node:
                offset = int(node["offset"])
                size = int(node["size"])
                f.seek(data_offset + offset)
                data = f.read(size)
                with open(path, "wb") as out:
                    out.write(data)
                if node.get("executable", False):
                    os.chmod(path, 0o755)

        walk(header, out_dir)


if __name__ == "__main__":
    if len(sys.argv) != 3:
        print(f"Usage: {sys.argv[0]} <archive.asar> <output-dir>", file=sys.stderr)
        sys.exit(1)
    extract(sys.argv[1], sys.argv[2])
    print(f"Extracted to {sys.argv[2]}")
