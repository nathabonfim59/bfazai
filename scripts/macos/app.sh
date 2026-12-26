#!/bin/bash
# Makes bfazai.app from a built program, and with --zip an archive of it. It needs the Command Line Tools
# and never opens or installs the app.
#   scripts/macos/app.sh bin/bfazai dist [--zip]
# The archive's name says which processor the program is for: arm64 or x86_64.
# The signature is an ad-hoc one unless BFAZAI_SIGN_IDENTITY names a certificate. With an ad-hoc one macOS
# asks for the permissions again after each new version.
set -euo pipefail
program=$1; out=$2; zip=${3:-}
root=$(cd "$(dirname "$0")/../.." && pwd -P)
ver=$(sed -n 's/^    version: "\(.*\)"$/\1/p' "$root/package.blood")
[ -n "$ver" ] || { echo "app.sh: no version in package.blood" >&2; exit 1; }
mkdir -p "$out"; app=$out/bfazai.app; work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
rm -rf "$app"; mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources/extension"
cp "$program" "$app/Contents/MacOS/bfazai"
cp "$root/packaging/macos/Info.plist" "$app/Contents/Info.plist"
plutil -replace CFBundleShortVersionString -string "$ver" "$app/Contents/Info.plist"
plutil -replace CFBundleVersion -string "$ver" "$app/Contents/Info.plist"
# The mark on the rounded tile that icons have there.
mark=$(sed -e 's/^<svg[^>]*>//' -e 's/<\/svg>$//' "$root/design/logo/final/bfazai.svg")
printf '<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024"><rect x="100" y="100" width="824" height="824" rx="185" fill="#26262b"/><g transform="translate(212 212) scale(6)">%s</g></svg>\n' "$mark" >"$work/icon.svg"
sips -s format png "$work/icon.svg" --out "$work/icon.png" >/dev/null
mkdir "$work/bfazai.iconset"
for n in 16 32 128 256 512; do
  sips -z $n $n "$work/icon.png" --out "$work/bfazai.iconset/icon_${n}x$n.png" >/dev/null
  sips -z $((n * 2)) $((n * 2)) "$work/icon.png" --out "$work/bfazai.iconset/icon_${n}x$n@2x.png" >/dev/null
done
iconutil -c icns "$work/bfazai.iconset" -o "$app/Contents/Resources/bfazai.icns"
for f in "$root"/extension/*; do case $f in *test*) ;; *) cp -R "$f" "$app/Contents/Resources/extension/" ;; esac; done
cp "$root/LICENSE" "$app/Contents/Resources/LICENSE"
xattr -cr "$app"
# The hardened runtime keeps other code out of a process that can see and use the screen.
codesign --force --options runtime --timestamp=none --sign "${BFAZAI_SIGN_IDENTITY:--}" "$app"
codesign --verify --strict --deep "$app"
echo "$app"
if [ "$zip" = --zip ]; then
  name=bfazai-$ver-macos-$(lipo -archs "$program").zip
  ditto -c -k --norsrc --noextattr --noqtn --noacl --keepParent "$app" "$out/$name"; echo "$out/$name"
fi
