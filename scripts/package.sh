#!/usr/bin/env bash
# Packs a release build: a tarball, a Debian and an Arch package, an AppImage, and their checksums.
# Needs dpkg-deb, zstd, mksquashfs and curl. Usage: scripts/package.sh bin/ttb59 OUT-FOLDER
set -euo pipefail
t=$(realpath "$1"); mkdir -p "$2"; out=$(realpath "$2"); cd "$(dirname "$0")/.."
v=$("$t" version | cut -d' ' -f2); [ -n "$v" ]
# What the three kinds of package call the processor.
case $(uname -m) in x86_64) cpu=x86_64; debcpu=amd64;; aarch64) cpu=arm64; debcpu=arm64;; *) echo "no packages for $(uname -m)"; exit 1;; esac
archcpu=$(uname -m)
# The packages promise glibc 2.34.
newest=$(objdump -T "$t" | grep -o 'GLIBC_[0-9.]*' | cut -d_ -f2 | sort -Vu | tail -1)
[ "$(printf '%s\n2.34\n' "$newest" | sort -V | tail -1)" = 2.34 ] || { echo "the program needs glibc $newest"; exit 1; }
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
export SOURCE_DATE_EPOCH=${SOURCE_DATE_EPOCH:-$(git log -1 --format=%ct 2>/dev/null || date +%s)}
epoch=$SOURCE_DATE_EPOCH
pack() { tar --sort=name --owner=0 --group=0 --numeric-owner --mtime="@$SOURCE_DATE_EPOCH" "$@"; }
# The tarball: the program, what a desktop needs to list it, and the licenses.
d=$work/ttb59-$v; mkdir "$d"
install -m755 "$t" "$d/ttb59"; strip "$d/ttb59" 2>/dev/null || true
install -m644 packaging/ttb59.desktop packaging/ttb59.svg LICENSE README.md CHANGELOG.md "$d"; cp -r licenses "$d/licenses"
pack -C "$work" -czf "$out/ttb59-$v-linux-$cpu.tar.gz" "ttb59-$v"
# The same as a system has it.
r=$work/root; mkdir "$r"
install -Dm755 "$d/ttb59" "$r/usr/bin/ttb59"
install -Dm644 packaging/ttb59.desktop "$r/usr/share/applications/ttb59.desktop"
install -Dm644 packaging/ttb59.svg "$r/usr/share/icons/hicolor/scalable/apps/ttb59.svg"
install -Dm644 -t "$r/usr/share/licenses/ttb59" LICENSE licenses/*
size=$(du -sk "$r" | cut -f1); about="Terminal with persistent sessions, panes, remote machines and coding agents"
# In both systems a nightly build has to sort before the release it leads to.
deb=${v/-nightly/\~nightly}; arch=${v/-nightly./nightly}
{
    echo "pkgname = ttb59"; echo "pkgbase = ttb59"; echo "pkgver = $arch-1"; echo "pkgdesc = $about"
    echo "url = https://github.com/nathabonfim59/ttb59"; echo "builddate = $SOURCE_DATE_EPOCH"; echo "packager = nathabonfim59 <nathabonfim59@users.noreply.github.com>"
    echo "size = $((size * 1024))"; echo "arch = $archcpu"; echo "license = MIT"; echo "depend = glibc>=2.34"
    echo "optdepend = fontconfig: fonts for the window"; echo "optdepend = git: changes, branches and worktrees"; echo "optdepend = openssh: other machines"
    echo "optdepend = github-cli: the GitHub tab"; echo "optdepend = curl: news of updates"
} > "$r/.PKGINFO"
(cd "$r" && pack --zstd -cf "$out/ttb59-$arch-1-$archcpu.pkg.tar.zst" .PKGINFO usr)
rm "$r/.PKGINFO"; mkdir "$r/DEBIAN" "$r/usr/share/doc"; mv "$r/usr/share/licenses/ttb59" "$r/usr/share/doc/ttb59"; rmdir "$r/usr/share/licenses"
mv "$r/usr/share/doc/ttb59/LICENSE" "$r/usr/share/doc/ttb59/copyright"
cat > "$r/DEBIAN/control" <<C
Package: ttb59
Version: $deb-1
Architecture: $debcpu
Maintainer: nathabonfim59 <nathabonfim59@users.noreply.github.com>
Installed-Size: $size
Depends: libc6 (>= 2.34)
Recommends: fontconfig, git, openssh-client
Suggests: gh, curl, libnotify-bin
Section: x11
Priority: optional
Homepage: https://github.com/nathabonfim59/ttb59
Description: $about
C
dpkg-deb --root-owner-group -Zxz --build "$r" "$out/ttb59_$deb-1_$debcpu.deb" >/dev/null
# The AppImage: the loader of the AppImage project, checked, and the program as a compressed folder.
case $cpu in x86_64) sum=2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d;; *) sum=00cbdfcf917cc6c0ff6d3347d59e0ca1f7f45a6df1a428a0d6d8a78664d87444;; esac
curl -fsSL --retry 3 -o "$work/loader" "https://github.com/AppImage/type2-runtime/releases/download/20251108/runtime-$archcpu"
echo "$sum  $work/loader" | sha256sum -c - >/dev/null
a=$work/app; mkdir -p "$a/licenses"; install -m755 "$d/ttb59" "$a/ttb59"; install -m755 packaging/AppRun "$a/AppRun"; echo "$v" > "$a/version"
install -m644 packaging/ttb59.desktop packaging/ttb59.svg "$a"; install -m644 LICENSE licenses/* "$a/licenses"; ln -s ttb59.svg "$a/.DirIcon"
echo "The first part of this file is the loader of https://github.com/AppImage/type2-runtime (20251108), which has its licenses." > "$a/licenses/AppImage"
app=ttb59-$v-linux-$cpu.AppImage
(unset SOURCE_DATE_EPOCH; mksquashfs "$a" "$work/files" -root-owned -noappend -no-xattrs -comp zstd -mkfs-time "$epoch" -all-time "$epoch" -quiet -no-progress >/dev/null)
cat "$work/loader" "$work/files" > "$out/$app"; chmod 755 "$out/$app"
cd "$out" && sha256sum "ttb59-$v-linux-$cpu.tar.gz" "$app" "ttb59-$arch-1-$archcpu.pkg.tar.zst" "ttb59_$deb-1_$debcpu.deb" > SHA256SUMS
cat SHA256SUMS
