# Install

For a Mac, see [On macOS](macos.md); for Windows, [On Windows](windows.md).

ttb was called ttb59 up to 0.1.0, so that release still has the old name. [What becomes of what you have](#from-ttb59) is below.

ttb59 0.1.0 runs on 64-bit Linux: glibc 2.34 or newer and an x86-64-v3 processor (AVX2, most since 2013).

```sh
v=0.1.0; f=ttb59-$v-linux-x86_64.tar.gz
curl -fLO https://github.com/nathabonfim59/ttb/releases/download/v$v/$f
curl -fLO https://github.com/nathabonfim59/ttb/releases/download/v$v/SHA256SUMS
sha256sum -c SHA256SUMS
tar -xzf $f
install -Dm755 ttb59-$v/ttb59 ~/.local/bin/ttb59
ttb59 doctor
```

Then `ttb59 window` opens the window, and `ttb59` alone the same in this terminal.

![The window with one shell in the folder storefront and an empty sidebar beside it.](assets/manual/first-light.webp "The window after its first start, in the folder of a project.")

That is version 0.1.0, a tarball. Later releases also come as packages, with an entry in the desktop's menu:

```sh
sudo apt install ./ttb_*_amd64.deb              # Debian, Ubuntu
sudo pacman -U ttb-*-x86_64.pkg.tar.zst         # Arch
```

There is an AppImage too, which needs no installing: make it executable and open it, and it is a window; in a terminal it is
the command. It copies the program to `~/.local/share/ttb/appimage`, because your shells go on after the window.

```sh
chmod +x ttb-*-linux-x86_64.AppImage && ./ttb-*-linux-x86_64.AppImage
```

From the version after 0.1.0 there are builds for arm64 as well: `linux-arm64`, `_arm64.deb` and `-aarch64.pkg.tar.zst`.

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

The window runs on Wayland, or on X11 when there is no Wayland session. The desktop draws its title bar, or `ttb` does
where the desktop leaves it to programs, as GNOME does: drag it to move the window, double-click it for the whole screen,
right-click it for the desktop's menu, and drag the edges and corners to resize. To have it use X11 (or XWayland) in a
Wayland session, start it with `WAYLAND_DISPLAY= ttb window`. Without either, `ttb` works in any terminal.
On X11, letters come from the keyboard layout and accent keys, and from an input method (as for Chinese or Japanese)
that runs as IBus does; Fcitx can. `XMODIFIERS=@im=none` leaves it out.

## Update

The version after 0.1.0 updates itself; from 0.1.0, put the new binary in place by hand once.

ttb looks for a new version when it starts and every six hours, fetches it in the background and compares it with
its checksum. Nothing is installed until you say so: *Install Update and Restart Window* in the palette, or
*Version* at the end of the settings. The window opens again as the new version and **your shells keep running**. If
the new version doesn't open its window, the old one is put back.

In a terminal:

```sh
ttb update --check   # only look
ttb update           # fetch, check and install
```

The server goes on as the old version until you choose *Restart the Server…* or run `ttb server restart`. On Linux
and macOS **everything in the panes goes on** then, also full-screen programs and agents: the server becomes the new
version in place, and windows connect again by themselves. If the new file can't run, the old server stays. On Windows,
and when the server is 0.1.0, programs end: layout, folders and screens come back, with a fresh shell in each pane.

| Setting | |
|---|---|
| `check_for_updates` | `false` never looks by itself |
| `auto_download_updates` | `false` only tells you, for metered connections |
| `update_channel` | `stable`, or `nightly` for builds of the latest code when there are any. They are not tested like a release |
| `http_proxy` | like `http://127.0.0.1:7890` or `socks5://127.0.0.1:1080`, for updates and the GitHub page. Without it the proxy that macOS or Windows is set to is taken, then `HTTPS_PROXY` and `ALL_PROXY`. Programs in the panes go by their own environment |

Looking asks GitHub for the latest release, and sends nothing else. It needs `curl`. A ttb from a system package is
never replaced: it tells you about the new version, and your package manager brings it.

## From ttb59

Up to 0.1.0 ttb was called ttb59. Nothing has to be done by hand:

- Settings, layout, saved screens and machines move to `~/.config/ttb` and `~/.local/state/ttb` when its server first
  starts. Links with the old names stay behind.
- A server of ttb59 that runs goes on, and ttb shows its workspaces. `ttb server restart` makes it the new version with
  everything in the panes going on, except for 0.1.0 itself, whose programs end.
- Variables that begin with `TTB59_` still count, `ttb59` works as a command inside the panes, and hooks of agents go on.
  `ttb hooks install all` writes them anew.
- Passwords in the keychain are found. A repository's `.ttb59/setup` and checkouts in `.ttb59/worktrees` keep working.
- Another machine may still have ttb59: ttb uses it there until `ttb machine install`.

On macOS the app is another one to the system, so permissions and the default terminal have to be given again.

## When something goes wrong

`ttb doctor` checks the setup. `ttb server logs` prints the end of the server's log and where it is, with a crash if
there was one; three older logs lie beside it. `TTB_LOG=debug` before the server starts writes down every request by
name, `TTB_LOG=off` nothing. What you type and what programs print is never in it, but folders are: read it
before you pass it on.

## Remove

`ttb hooks remove all`, `ttb server stop`, then delete the binary, `~/.config/ttb` (settings) and
`~/.local/state/ttb` (layout and saved screens).
