#!/bin/bash
# Builds dist/ from the checked-out commit: an Arch package (bfazai-<ver>-1-x86_64.pkg.tar.zst), the
# same files as a plain archive for other distributions (bfazai-<ver>-linux-x86_64.tar.zst), and
# SHA256SUMS. Needs an Arch host with base-devel, clang and blood in PATH; makepkg refuses root.
set -euo pipefail
cd "$(dirname "$0")/.."
root=$PWD
ver=$(sed -n 's/^    version: "\(.*\)"$/\1/p' package.blood)
[[ -n $ver ]] || { echo "package.sh: no version in package.blood" >&2; exit 1; }
[[ -z $(git status --porcelain) ]] || echo "package.sh: uncommitted changes are not in the package" >&2

work=$(mktemp -d)
trap 'chmod -R u+w "$work"; rm -rf "$work"' EXIT
git archive --format=tar.gz --prefix="bfazai-$ver/" -o "$work/bfazai-$ver.tar.gz" HEAD
sed "s/@PKGVER@/$ver/" packaging/arch/PKGBUILD.in >"$work/PKGBUILD"
(cd "$work" && PKGEXT=.pkg.tar.zst PKGDEST="$work/out" SRCDEST="$work" BUILDDIR="$work/build" makepkg -f --noconfirm --nodeps)

mkdir -p dist
cp "$work"/out/*.pkg.tar.zst dist/
name="bfazai-$ver-linux-x86_64"
mkdir "$work/$name"
bsdtar -xf "$work/out/bfazai-$ver-1-x86_64.pkg.tar.zst" -C "$work/$name" usr
tar -C "$work" --zstd --owner=0 --group=0 -cf "dist/$name.tar.zst" "$name"
(cd dist && sha256sum "bfazai-$ver-1-x86_64.pkg.tar.zst" "$name.tar.zst" >SHA256SUMS)
echo "in $root/dist:"
ls -1sh dist
