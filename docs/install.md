# Install

ttb59 0.1.0 runs on 64-bit Linux: glibc 2.34 or newer and an x86-64-v3 processor (AVX2, most since 2013).

```sh
v=0.1.0; f=ttb59-$v-linux-x86_64.tar.gz
curl -fLO https://github.com/nathabonfim59/ttb59/releases/download/v$v/$f
curl -fLO https://github.com/nathabonfim59/ttb59/releases/download/v$v/SHA256SUMS
sha256sum -c SHA256SUMS
tar -xzf $f
install -Dm755 ttb59-$v/ttb59 ~/.local/bin/ttb59
ttb59 doctor
```

To build it yourself, see the [README](https://github.com/nathabonfim59/ttb59#build).

## Programs it uses when they are there

| Program | For |
|---|---|
| `fc-match` (fontconfig) | finding fonts for the window |
| `git` | changes, branches and worktrees |
| `ssh`, `sftp` | other machines |
| `gh` | the GitHub tab |
| `notify-send` | notifications from the window |

The window runs on Wayland, or on X11 when there is no Wayland session. To have it use X11 (or XWayland) in a
Wayland session, start it with `WAYLAND_DISPLAY= ttb59 window`. Without either, `ttb59` works in any terminal.
On X11, letters come from the keyboard layout and accent keys; an input method (as for Chinese or Japanese) works
on Wayland only.

## Update

Put the new binary in place, then run `ttb59 server restart`. Layout, folders and screens come back,
but **programs running in the panes end**: a pane gets a fresh shell.

## Remove

`ttb59 hooks remove all`, `ttb59 server stop`, then delete the binary, `~/.config/ttb59` (settings) and
`~/.local/state/ttb59` (layout and saved screens).
