#!/usr/bin/env bash
# The first half of a build for Windows, on Linux: compiles everything into objects that
# scripts/windows-link.ps1 links on a Windows machine. Needs clang. From ttb.
# Usage: [CPU=arm64] [ENTRY=bfazai.trial.main] scripts/windows-objects.sh OUT-FOLDER [--dev]
set -euo pipefail
mkdir -p "$1"; out=$(realpath "$1"); cd "$(dirname "$0")/.."
case ${CPU:-x86_64} in x86_64) arch=x86_64;; arm64) arch=aarch64;; *) echo "not for $CPU"; exit 1;; esac
cc=${BLOOD_CC:-clang}
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
blood build ${ENTRY:-} ${2:-} --target $arch-pc-windows-msvc --emit ir -o "$work/ir"
flags=$(sed -n 's/^cflags: //p' "$work/ir/MANIFEST.txt"); [ -n "$flags" ]
# A build to try things out needn't be fast.
[ "${2:-}" != --dev ] || flags=${flags/-O3/-O1}
rm -f "$out"/*.obj
export cc flags out
find "$work/ir" -name '*.ll' -print0 | xargs -0 -P "${JOBS:-$(nproc)}" -n 1 bash -c '$cc $flags -c "$0" -o "$out/$(basename "$0" .ll).obj"'
[ "$(find "$work/ir" -name '*.ll' | wc -l)" = "$(find "$out" -name '*.obj' | wc -l)" ]
python3 scripts/windows-resource.py "$out/bfazai.res"
du -sh "$out"
