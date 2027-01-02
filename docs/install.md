# Install

For a Mac, see [On macOS](macos.md); for Windows, [On Windows](windows.md).

ttb was called ttb59 up to 0.1.0: see [what becomes of what you have](update.md#from-ttb59).

ttb runs on 64-bit Linux: glibc 2.34 or newer, on an x86-64-v3 processor (AVX2, most since 2013) or on arm64.

```sh
(
  set -e
  repo=https://github.com/nathabonfim59/ttb/releases
  url=$(curl -fsSL -o /dev/null -w '%{url_effective}' "$repo/latest")
  v=${url#"$repo/tag/v"}
  case "$v" in
    ''|*[!0-9.]*) echo "Could not find the latest ttb release." >&2; exit 1 ;;
  esac
  f=ttb-$v-linux-x86_64.tar.gz       # or linux-arm64
  u=$repo/download/v$v
  curl -fLO "$u/$f"
  curl -fLO "$u/SHA256SUMS"
  awk -v file="$f" '$2 == file' SHA256SUMS | sha256sum -c
  tar -xzf "$f"
  install -Dm755 "ttb-$v/ttb" "$HOME/.local/bin/ttb"
  ttb doctor
)
```

If `ttb` isn't found afterwards, `~/.local/bin` isn't in your `PATH`: add it in the start file of your shell, or call
the program by its full path.

Then `ttb window` opens the window, and `ttb` alone the same in this terminal.

![The window with one shell in the folder storefront and an empty sidebar beside it.](assets/manual/first-light.webp "The window after its first start, in the folder of a project.")

[First steps](first-steps.md) goes on from here.

## Packages

There are packages too, with an entry in the desktop's menu:

```sh
sudo apt install ./ttb_*_amd64.deb              # Debian, Ubuntu
sudo dnf install ./ttb-*.x86_64.rpm             # Fedora
sudo zypper install --allow-unsigned-rpm ./ttb-*.x86_64.rpm   # openSUSE
sudo pacman -U ttb-*-x86_64.pkg.tar.zst         # Arch
```

There is an AppImage too, which needs no installing: make it executable and open it, and it is a window; in a terminal
it is the command. It copies the program to `~/.local/share/ttb/appimage`, because your shells go on after the window.

```sh
chmod +x ttb-*-linux-x86_64.AppImage && ./ttb-*-linux-x86_64.AppImage
```

For arm64 they are `linux-arm64`, `_arm64.deb`, `.aarch64.rpm` and `-aarch64.pkg.tar.zst`.

To build it yourself, see the [README](https://github.com/nathabonfim59/ttb#build).

## Programs it uses when they are there

| Program | For |
|---|---|
| `fc-match` (fontconfig) | finding fonts for the window |
| `git` | changes, branches and worktrees |
| `ssh`, `sftp` | other machines |
| `curl` | the GitHub tab, updates |
| `gh` | its login, for private repositories in the GitHub tab |
| `tar` | updates |
| `notify-send` | notifications from the window |

## Wayland and X11

The window runs on Wayland, or on X11 when there is no Wayland session. The desktop draws its title bar, or `ttb` does
where the desktop leaves it to programs, as GNOME does: drag it to move the window, double-click it for the whole
screen, right-click it for the desktop's menu, and drag the edges and corners to resize.

To have it use X11 (or XWayland) in a Wayland session, start it with `WAYLAND_DISPLAY= ttb window`. Without either,
`ttb` works in any terminal.

On X11, letters come from the keyboard layout and accent keys, and from an input method (as for Chinese or Japanese)
that runs as IBus does; Fcitx can. `XMODIFIERS=@im=none` leaves it out.
