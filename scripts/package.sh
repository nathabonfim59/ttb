#!/usr/bin/env bash
# Packs a release build: a tarball, a Debian, an RPM and an Arch package, an AppImage, and their checksums.
# Needs dpkg-deb, rpmbuild, zstd, mksquashfs and curl. Usage: scripts/package.sh bin/ttb OUT-FOLDER
set -euo pipefail
t=$(realpath "$1"); mkdir -p "$2"; out=$(realpath "$2"); cd "$(dirname "$0")/.."
v=$("$t" version | cut -d' ' -f2); [ -n "$v" ]
# What the kinds of package call the processor.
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
d=$work/ttb-$v; mkdir "$d"
install -m755 "$t" "$d/ttb"; strip "$d/ttb" 2>/dev/null || true
install -m644 packaging/ttb.desktop packaging/ttb.svg LICENSE README.md CHANGELOG.md "$d"; cp -r licenses "$d/licenses"
pack -C "$work" -czf "$out/ttb-$v-linux-$cpu.tar.gz" "ttb-$v"
# The same as a system has it.
r=$work/root; mkdir "$r"
install -Dm755 "$d/ttb" "$r/usr/bin/ttb"
# Hooks and scripts from before the program got its name call it by the old one.
ln -s ttb "$r/usr/bin/ttb59"
install -Dm644 packaging/ttb.desktop "$r/usr/share/applications/ttb.desktop"
install -Dm644 packaging/ttb.svg "$r/usr/share/icons/hicolor/scalable/apps/ttb.svg"
install -Dm644 -t "$r/usr/share/licenses/ttb" LICENSE licenses/*
size=$(du -sk "$r" | cut -f1); about="Terminal with persistent sessions, panes, remote machines and coding agents"
# In all of them a nightly build has to sort before the release it leads to.
deb=${v/-nightly/\~nightly}; rpm=$deb; arch=${v/-nightly./nightly}
{
    echo "pkgname = ttb"; echo "pkgbase = ttb"; echo "pkgver = $arch-1"; echo "pkgdesc = $about"
    echo "url = https://github.com/nathabonfim59/ttb"; echo "builddate = $SOURCE_DATE_EPOCH"; echo "packager = nathabonfim59 <nathabonfim59@users.noreply.github.com>"
    echo "size = $((size * 1024))"; echo "arch = $archcpu"; echo "license = MIT"; echo "depend = glibc>=2.34"
    echo "conflict = ttb59"; echo "provides = ttb59"; echo "replaces = ttb59"
    echo "optdepend = fontconfig: fonts for the window"; echo "optdepend = git: changes, branches and worktrees"; echo "optdepend = openssh: other machines"
    echo "optdepend = github-cli: the GitHub tab"; echo "optdepend = curl: news of updates"
} > "$r/.PKGINFO"
(cd "$r" && pack --zstd -cf "$out/ttb-$arch-1-$archcpu.pkg.tar.zst" .PKGINFO usr)
rm "$r/.PKGINFO"
# The RPM package, from the same files. Nothing is compiled, stripped or searched for what it needs.
cat > "$work/ttb.spec" <<S
Name: ttb
Version: $rpm
Release: 1
Summary: $about
License: MIT
URL: https://github.com/nathabonfim59/ttb
Packager: nathabonfim59 <nathabonfim59@users.noreply.github.com>
AutoReqProv: no
Requires: libc.so.6(GLIBC_2.34)(64bit)
Recommends: fontconfig
Recommends: git
Recommends: openssh-clients
Suggests: gh
Suggests: curl
Conflicts: ttb59
Obsoletes: ttb59 < $rpm
%description
$about.
%install
cp -a "$r/." "%{buildroot}/"
%files
%defattr(-,root,root)
/usr/bin/ttb
/usr/bin/ttb59
/usr/share/applications/ttb.desktop
/usr/share/icons/hicolor/scalable/apps/ttb.svg
/usr/share/licenses/ttb
S
rpmbuild -bb --quiet --target "$archcpu-linux" --define "_topdir $work/rpm" --define "_rpmdir $work" --define "_build_name_fmt made.rpm" \
    --define "__os_install_post %{nil}" --define "debug_package %{nil}" --define "_build_id_links none" --define "_buildhost ttb" \
    --define "_binary_payload w19.zstdio" --define "use_source_date_epoch_as_buildtime 1" --define "clamp_mtime_to_source_date_epoch 1" "$work/ttb.spec"
mv "$work/made.rpm" "$out/ttb-$rpm-1.$archcpu.rpm"
mkdir "$r/DEBIAN" "$r/usr/share/doc"; mv "$r/usr/share/licenses/ttb" "$r/usr/share/doc/ttb"; rmdir "$r/usr/share/licenses"
mv "$r/usr/share/doc/ttb/LICENSE" "$r/usr/share/doc/ttb/copyright"
cat > "$r/DEBIAN/control" <<C
Package: ttb
Version: $deb-1
Architecture: $debcpu
Maintainer: nathabonfim59 <nathabonfim59@users.noreply.github.com>
Installed-Size: $size
Depends: libc6 (>= 2.34)
Recommends: fontconfig, git, openssh-client
Suggests: gh, curl, libnotify-bin
Conflicts: ttb59
Replaces: ttb59
Provides: ttb59
Section: x11
Priority: optional
Homepage: https://github.com/nathabonfim59/ttb
Description: $about
C
dpkg-deb --root-owner-group -Zxz --build "$r" "$out/ttb_$deb-1_$debcpu.deb" >/dev/null
# The AppImage: the loader of the AppImage project, checked, and the program as a compressed folder.
case $cpu in x86_64) sum=2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d;; *) sum=00cbdfcf917cc6c0ff6d3347d59e0ca1f7f45a6df1a428a0d6d8a78664d87444;; esac
curl -fsSL --retry 3 -o "$work/loader" "https://github.com/AppImage/type2-runtime/releases/download/20251108/runtime-$archcpu"
echo "$sum  $work/loader" | sha256sum -c - >/dev/null
a=$work/app; mkdir -p "$a/licenses"; install -m755 "$d/ttb" "$a/ttb"; install -m755 packaging/AppRun "$a/AppRun"; echo "$v" > "$a/version"
install -m644 packaging/ttb.desktop packaging/ttb.svg "$a"; install -m644 LICENSE licenses/* "$a/licenses"; ln -s ttb.svg "$a/.DirIcon"
echo "The first part of this file is the loader of https://github.com/AppImage/type2-runtime (20251108), which has its licenses." > "$a/licenses/AppImage"
app=ttb-$v-linux-$cpu.AppImage
(unset SOURCE_DATE_EPOCH; mksquashfs "$a" "$work/files" -root-owned -noappend -no-xattrs -comp zstd -mkfs-time "$epoch" -all-time "$epoch" -quiet -no-progress >/dev/null)
cat "$work/loader" "$work/files" > "$out/$app"; chmod 755 "$out/$app"
cd "$out" && sha256sum "ttb-$v-linux-$cpu.tar.gz" "$app" "ttb-$arch-1-$archcpu.pkg.tar.zst" "ttb_$deb-1_$debcpu.deb" "ttb-$rpm-1.$archcpu.rpm" > SHA256SUMS
cat SHA256SUMS
