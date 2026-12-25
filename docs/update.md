# Update and remove

ttb updates itself. From 0.1.0, put the new binary in place by hand once.

ttb looks for a new version when it starts and every six hours, fetches it in the background and compares it with its
checksum. Nothing is installed until you say so: *Install Update and Restart Window* in the palette, or *Version* at the
end of the settings. The window opens again as the new version and **your shells keep running**. If the new version
doesn't open its window, the old one is put back.

In a terminal:

```sh
ttb update --check   # only look
ttb update           # fetch, check and install
```

## The server goes on

The server goes on as the old version until you choose *Restart the Server…* or run `ttb server restart`. On Linux and
macOS **everything in the panes goes on** then, also full-screen programs and agents: the server becomes the new version
in place, and windows connect again by themselves. If the new file can't run, the old server stays. On Windows, and when
the server is 0.1.0, programs end: layout, folders and screens come back, with a fresh shell in each pane.

Until then the window and the server have different versions, which works. `ttb doctor` says so when they do.

## Settings for updates

| Setting | |
|---|---|
| `check_for_updates` | `false` never looks by itself |
| `auto_download_updates` | `false` only tells you, for metered connections |
| `update_channel` | `stable`, or `nightly` for builds of the latest code when there are any. They are not tested like a release |
| `http_proxy` | like `http://127.0.0.1:7890` or `socks5://127.0.0.1:1080`, for updates and the GitHub page. Without it the proxy that macOS or Windows is set to is taken, then `HTTPS_PROXY` and `ALL_PROXY`. Programs in the panes go by their own environment |

Looking asks GitHub for the latest release, and sends nothing else. It needs `curl`. A ttb from a system package is
never replaced: it tells you about the new version, and your package manager brings it.

## When it doesn't update

- *updates need curl, which isn't here*: install `curl`.
- *doesn't match its checksum, so it was thrown away*: the file arrived damaged. Try again.
- Behind a proxy, set `http_proxy` as above.
- *can't replace*: the program lies in a folder where you may not write. Install it in `~/.local/bin`, or update it the
  way you installed it.

## From ttb59

Up to 0.1.0 ttb was called ttb59. Nothing has to be done by hand:

- Settings, layout, saved screens and machines move to `~/.config/ttb` and `~/.local/state/ttb` when its server first
  starts. Links with the old names stay behind.
- A server of ttb59 that runs goes on, and ttb shows its workspaces. `ttb server restart` makes it the new version with
  everything in the panes going on, except for 0.1.0 itself, whose programs end.
- Variables that begin with `TTB59_` still count, `ttb59` works as a command inside the panes, and hooks of agents go
  on. `ttb hooks install all` writes them anew.
- Passwords in the keychain are found. A repository's `.ttb59/setup` and checkouts in `.ttb59/worktrees` keep working.
- Another machine may still have ttb59: ttb uses it there until `ttb machine install`.

On macOS the app is another one to the system, so permissions and the default terminal have to be given again.

## Remove

`ttb hooks remove all`, `ttb server stop`, then delete the binary, `~/.config/ttb` (settings) and `~/.local/state/ttb`
(layout and saved screens).
