#!/usr/bin/env bash
# Packs a release build for Linux, for the processor it runs on: a Debian, an RPM and an Arch package, an
# archive for other distributions, and their checksums. Needs dpkg-deb, rpmbuild, zstd and objdump.
# After ttb's. Usage: scripts/package.sh bin/bfazai OUT-FOLDER
set -euo pipefail
t=$(realpath "$1"); mkdir -p "$2"; out=$(realpath "$2"); cd "$(dirname "$0")/.."
v=$("$t" --version | cut -d' ' -f2); [ -n "$v" ]
# What the kinds of package call the processor.
case $(uname -m) in x86_64) cpu=x86_64; debcpu=amd64;; aarch64) cpu=arm64; debcpu=arm64;; *) echo "no packages for $(uname -m)" >&2; exit 1;; esac
machine=$(uname -m)
# The oldest C library it runs with, which the packages ask for.
glibc=$(objdump -T "$t" | grep -o 'GLIBC_[0-9.]*' | cut -d_ -f2 | sort -Vu | tail -1)
[ "$(printf '%s\n2.34\n' "$glibc" | sort -V | tail -1)" = 2.34 ] || { echo "the program needs glibc $glibc" >&2; exit 1; }
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
export SOURCE_DATE_EPOCH=${SOURCE_DATE_EPOCH:-$(git log -1 --format=%ct)}
pack() { tar --sort=name --owner=0 --group=0 --numeric-owner --mtime="@$SOURCE_DATE_EPOCH" "$@"; }
about="Voice computer-use assistant for Wayland: Claude, Codex or OpenCode acts on your screen"
url=https://github.com/nathabonfim59/bfazai; who="nathabonfim59 <nathabonfim59@users.noreply.github.com>"

# The files, as a system has them.
name=bfazai-$v-linux-$cpu; r=$work/$name; mkdir "$r"
install -Dm755 "$t" "$r/usr/bin/bfazai"; strip "$r/usr/bin/bfazai"
install -Dm644 packaging/bfazai.service "$r/usr/lib/systemd/user/bfazai.service"
install -Dm644 packaging/bfazai.desktop "$r/usr/share/applications/bfazai.desktop"
install -Dm644 -t "$r/usr/share/doc/bfazai" packaging/niri-binds.kdl README.md
install -Dm644 LICENSE "$r/usr/share/licenses/bfazai/LICENSE"
icons=$r/usr/share/icons/hicolor
install -Dm644 design/logo/final/bfazai.svg "$icons/scalable/apps/bfazai.svg"
install -Dm644 design/logo/final/bfazai-symbolic.svg "$icons/symbolic/apps/bfazai-symbolic.svg"
for n in 16 22 24 32 48 64 128 256 512; do install -Dm644 "design/logo/final/$n.png" "$icons/${n}x$n/apps/bfazai.png"; done
for f in extension/*; do case $f in *test*) ;; *) install -Dm644 -t "$r/usr/share/bfazai/extension" "$f";; esac; done
size=$(du -sk "$r" | cut -f1)
pack --zstd -C "$work" -cf "$out/$name.tar.zst" "$name"

arch=bfazai-$v-1-$machine.pkg.tar.zst
{
    printf '%s\n' "pkgname = bfazai" "pkgbase = bfazai" "pkgver = $v-1" "pkgdesc = $about" "url = $url" \
        "builddate = $SOURCE_DATE_EPOCH" "packager = $who" "size = $((size * 1024))" "arch = $machine" "license = MIT" \
        "depend = glibc>=$glibc" "depend = fontconfig" \
        "optdepend = wl-clipboard: clipboard tools" "optdepend = xdg-utils: opening URLs" \
        "optdepend = gtk3: starting applications (gtk-launch)" "optdepend = at-spi2-core: accessibility tools" \
        "optdepend = curl: the list of OpenCode models that can see" "optdepend = webkitgtk-6.0: HTML pages of plugins" \
        "optdepend = gtk4-layer-shell: HTML pages of plugins"
} > "$r/.PKGINFO"
(cd "$r" && pack --zstd -cf "$out/$arch" .PKGINFO usr); rm "$r/.PKGINFO"

rpm=bfazai-$v-1.$machine.rpm
# From the same files: nothing is compiled, stripped or searched for what it needs.
cat > "$work/bfazai.spec" <<S
Name: bfazai
Version: $v
Release: 1
Summary: $about
License: MIT
URL: $url
Packager: $who
AutoReqProv: no
Requires: libc.so.6(GLIBC_$glibc)(64bit)
Requires: fontconfig
Recommends: wl-clipboard
Recommends: xdg-utils
Recommends: gtk3
Recommends: at-spi2-core
Recommends: curl
Suggests: webkitgtk6.0
Suggests: gtk4-layer-shell
%description
$about.
%install
cp -a "$r/." "%{buildroot}/"
%files
%defattr(-,root,root)
$(cd "$r" && find usr -type f -printf '/%p\n' | sort)
S
rpmbuild -bb --quiet --target "$machine-linux" --define "_topdir $work/rpm" --define "_rpmdir $work" --define "_build_name_fmt made.rpm" \
    --define "__os_install_post %{nil}" --define "debug_package %{nil}" --define "_build_id_links none" --define "_buildhost bfazai" \
    --define "_binary_payload w19.zstdio" --define "use_source_date_epoch_as_buildtime 1" --define "clamp_mtime_to_source_date_epoch 1" "$work/bfazai.spec"
mv "$work/made.rpm" "$out/$rpm"

deb=bfazai_$v-1_$debcpu.deb
mkdir "$r/DEBIAN"; mv "$r/usr/share/licenses/bfazai/LICENSE" "$r/usr/share/doc/bfazai/copyright"; rm -r "$r/usr/share/licenses"
cat > "$r/DEBIAN/control" <<C
Package: bfazai
Version: $v-1
Architecture: $debcpu
Maintainer: $who
Installed-Size: $size
Depends: libc6 (>= $glibc), fontconfig
Recommends: wl-clipboard, xdg-utils, libgtk-3-bin, at-spi2-core, curl
Suggests: libwebkitgtk-6.0-4, libgtk4-layer-shell0
Section: utils
Priority: optional
Homepage: $url
Description: $about
C
dpkg-deb --root-owner-group -Zxz --build "$r" "$out/$deb" >/dev/null
cd "$out"; sha256sum "$name.tar.zst" "$arch" "$rpm" "$deb" | tee SHA256SUMS
