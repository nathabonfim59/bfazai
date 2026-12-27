#!/usr/bin/env bash
# Makes the installer for Windows out of a zip of scripts/package-win.ps1, and its checksum. Runs on Linux and
# needs makensis (NSIS 3.08 or later), unzip and python3.
# Usage: scripts/windows-setup.sh bfazai-VERSION-windows-CPU.zip OUT-FOLDER
set -euo pipefail
zip=$(realpath "$1"); mkdir -p "$2"; out=$(realpath "$2"); cd "$(dirname "$0")/.."
name=$(basename "$zip" .zip)
[[ $name =~ ^bfazai-([0-9]+\.[0-9]+\.[0-9]+)-windows-(x86_64|arm64)$ ]] || { echo "$name isn't a package for Windows" >&2; exit 1; }
version=${BASH_REMATCH[1]} cpu=${BASH_REMATCH[2]}
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
unzip -q "$zip" -d "$work"
# The program's icon as a file, which is the same pictures behind a list of them, and the last page's picture.
python3 - "$work/bfazai.ico" "$work/side.bmp" <<'P'
import pathlib, struct, sys, zlib
sizes = [16, 24, 32, 48, 64, 128, 256]
pngs = [pathlib.Path(f"design/logo/final/{n}.png").read_bytes() for n in sizes]
head, at = struct.pack("<HHH", 0, 1, len(sizes)), 6 + 16 * len(sizes)
for n, png in zip(sizes, pngs):
    head += struct.pack("<BBBBHHII", n % 256, n % 256, 0, 0, 1, 32, len(png), at)
    at += len(png)
pathlib.Path(sys.argv[1]).write_bytes(head + b"".join(pngs))


def pixels(png, n):
    """The rows of a square RGBA picture without interlacing."""
    assert png[24:29] == b"\x08\x06\0\0\0"
    at, data = 8, b""
    while at < len(png):
        size = int.from_bytes(png[at:at + 4], "big")
        if png[at + 4:at + 8] == b"IDAT": data += png[at + 8:at + 8 + size]
        at += size + 12
    data, rows, up = zlib.decompress(data), [], bytes(4 * n)
    for y in range(n):
        kind, row = data[y * (4 * n + 1)], bytearray(data[y * (4 * n + 1) + 1:(y + 1) * (4 * n + 1)])
        for i in range(4 * n):
            a, b, c = row[i - 4] if i > 3 else 0, up[i], up[i - 4] if i > 3 else 0
            near = min((abs(b - c), 0, a), (abs(a - c), 1, b), (abs(a + b - 2 * c), 2, c))[2]
            row[i] = (row[i] + (0, a, b, (a + b) // 2, near)[kind]) & 255
        rows.append(row); up = row
    return rows


# The logo on a plain ground, drawn at twice the size for fine screens. BMP goes from the bottom up.
wide, high, n, ground = 328, 628, 128, (0xF4, 0xF4, 0xF5)
logo, left, top, body = pixels(pngs[sizes.index(n)], n), (wide - n) // 2, (high - n) // 2, b""
for y in reversed(range(high)):
    row = bytearray(bytes(reversed(ground)) * wide)
    if top <= y < top + n:
        for x in range(n):
            r, g, b, a = logo[y - top][4 * x:4 * x + 4]
            row[3 * (left + x):3 * (left + x) + 3] = bytes((c * a + p * (255 - a)) // 255 for c, p in zip((b, g, r), reversed(ground)))
    body += row + bytes(-len(row) % 4)
pathlib.Path(sys.argv[2]).write_bytes(b"BM" + struct.pack("<IIIIiiHHIIiiII", 54 + len(body), 0, 54, 40, wide, high, 1, 24, 0, len(body), 0, 0, 0, 0) + body)
P
makensis -V2 -WX -INPUTCHARSET UTF8 "-DVERSION=$version" "-DCPU=$cpu" "-DFILES=$work/$name" "-DICON=$work/bfazai.ico" \
    "-DSIDE=$work/side.bmp" "-DSIZE=$(du -sk "$work/$name" | cut -f1)" "-DOUT=$out/$name-setup.exe" packaging/windows/bfazai.nsi
cd "$out"; sha256sum "$name-setup.exe" | tee SHA256SUMS
