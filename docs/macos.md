# On macOS

ttb59 runs on macOS 15 or newer with Apple silicon, in a window of its own or in any terminal. The first release for it
is the one after 0.1.0; until then, [build it](https://github.com/nathabonfim59/ttb59#build).

## Install

A release has `ttb59-VERSION-macos-arm64.app.zip` with `ttb59.app`, and a `.tar.gz` with only the program. The app is
not signed by a developer Apple knows, so macOS refuses it when a browser fetched it. `curl` avoids that:

```sh
v=VERSION; f=ttb59-$v-macos-arm64.app.zip
curl -fLO https://github.com/nathabonfim59/ttb59/releases/download/v$v/$f
curl -fLO https://github.com/nathabonfim59/ttb59/releases/download/v$v/SHA256SUMS
shasum -a 256 --ignore-missing -c SHA256SUMS
unzip -q $f -d /Applications
ln -s /Applications/ttb59.app/Contents/MacOS/ttb59 /usr/local/bin/ttb59   # for the command line, perhaps with sudo
```

## Keys

Cmd takes the place of Ctrl-Shift, so Ctrl stays with the programs in the terminal. What isn't listed has the key of the
[other table](using.md) with Cmd-Shift for Ctrl-Shift. All of them can be [changed](settings.md); `secondary` in a
shortcut means Cmd here and Ctrl elsewhere.

| | |
|---|---|
| Search Everywhere | Cmd-P |
| New tab, close pane, reopen a tab | Cmd-T, Cmd-W, Cmd-Shift-T |
| Tab 1 to 9; next, previous | Cmd-1 to Cmd-9; Cmd-Shift-], Cmd-Shift-[ |
| Split right, down | Cmd-D, Cmd-Shift-D |
| Next, previous pane; by direction | Cmd-], Cmd-[; Cmd-Option-arrows |
| Zoom a pane, full screen | Cmd-Shift-Enter, Cmd-Enter |
| Copy, paste, select all | Cmd-C, Cmd-V, Cmd-A |
| Find, next, previous | Cmd-F, Cmd-G, Cmd-Shift-G |
| Sidebar, panel, files | Cmd-B, Cmd-J, Cmd-Shift-E |
| Font size | Cmd-+, Cmd--, Cmd-0 |
| Clear the scrollback | Cmd-K |
| Settings | Cmd-, |
| New agent tab, next agent that needs you | Cmd-Shift-A, Cmd-Shift-U |
| Hide, minimize | Cmd-H, Cmd-M |
| Leave, shells keep running | Cmd-Q |

In the editor and in text fields, Cmd does what Ctrl does elsewhere: Cmd-S saves, Cmd-Z takes back. Cmd-click opens links.

Option types the signs on your keyboard, like `@` or `|` on many. `"macos_option_as_alt": true` makes it Alt for programs
in the terminal instead.

## What is different

- Shells are login shells, as in other terminals here, so `~/.zprofile` and `~/.bash_profile` count.
- The tray icon is an entry in the menu bar, and a waiting agent also puts a mark on the icon in the Dock.
- Closing the window (Cmd-Shift-W, or its red button) leaves ttb59 in the Dock and the menu bar, and a click there opens it
  again. Cmd-Q ends it; the shells go on either way.
- Passwords go to the login keychain.
- Without a font in the settings it uses Menlo. Characters no font has, and emoji, are drawn by the system.

## The default terminal

*Make ttb59 the Default Terminal* in Search Everywhere has macOS open scripts (`.command`), `ssh:` addresses and
`x-man-page:` addresses with ttb59.app, each in a tab of its own. *Open With* in the Finder works without that, also for
folders. An address only opens when it is a plain name of a machine or page.

A click on a notification of ttb59.app brings the pane it is about to the front. The program alone, outside the app,
shows its notifications through *Script Editor*, and a click on those does nothing here.
