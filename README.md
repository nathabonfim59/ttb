# ttb

A terminal workbench whose shells outlive its windows, written in [Blood](https://blood-lang.org)
with the standard library, libc and some of Blood's own packages (terminal engine, pictures,
regular expressions, markdown, fuzzy search, syntax colors, SVG and Mermaid). It is one binary that needs only libc.

> [!WARNING]
> **Early.** Linux, macOS and Windows; the list below says what it does.

A background daemon owns every shell. Close the client and they keep running; scripts and agents can
open panes, type into them, wait for commands and read the result.

## Install

Get the binary from the [releases](https://github.com/nathabonfim59/ttb/releases); [Install](docs/install.md)
has the steps.

**[Docs](https://nathabonfim59.github.io/ttb/overview.html):** [First steps](docs/first-steps.md) · [On macOS](docs/macos.md) · [On Windows](docs/windows.md) ·
[Keys](docs/keys.md) · [Settings](docs/settings.md) · [Agents](docs/agents.md) · [Commands](docs/commands.md) · [Other machines](docs/remote.md) ·
[On the phone](docs/phone.md) · [all pages](docs/overview.md) · [Changelog](CHANGELOG.md)

## Build

Needs Blood 0.0.23 and Clang 19.

```sh
blood pkg fetch                         # once, for the packages it uses
BLOOD_CC=clang-19 blood build -o bin/ttb
BLOOD_CC=clang-19 scripts/check.sh      # type check, unit tests and end-to-end checks
```

Sizes, gaps, corners and tints of everything around the terminals are in one place, `client/look.blood`; [DESIGN.md](DESIGN.md) says how to use them.

For Windows, see [there](docs/windows.md#build).

## Use

```sh
ttb                           # open the workspace here; Ctrl-B d leaves it running
ttb window                    # the same in a window of its own
ttb ~/code                    # a tab there in the window, or a window
ttb new ~/code --name demo    # a workspace with a shell in it; starts the daemon
ttb pane ls
ttb split %3 --h              # a second pane to the right
ttb send %3 'make test' --enter
ttb wait %3 --until free
ttb capture %3 --tail 20
ttb run -- make lint          # streams the output, exits with its code
ttb hooks install             # let Claude Code report its status
ttb agents
ttb -m devbox attach           # the same on another machine, after `ttb machine install devbox`
```

`ttb help` lists the rest. Inside a pane, `$TTB_PANE` and `$TTB_WS` are the defaults.

## Status

- Persistent shells, workspaces, tabs, split panes
- Blood's `vt` engine: colors, wide characters, scrollback, reflow, links; kitty pictures (also moving, and in placeholder cells) and sixel; kitty's keyboard protocol in the window
- Command line: `run`, `exec`, `split`, `send`, `capture`, `wait`, `events`, `procs` with ports, `doctor`, JSON output
- Git worktrees per task: `ttb worktree new --agent claude --task "..."`
- A skill for coding agents: `ttb skill install`
- Terminal client and a window on Wayland, X11, macOS or Windows: tabs, splits, zoom, resize, swap, dragging panes and tabs anywhere, tabs at the side or on top
- Search Everywhere (Ctrl-Shift-P, or Ctrl-B Space): actions, tabs, past sessions of 13 coding agents, ssh hosts
- Sidebar by repository or in pinned groups, with branch and agent status, or only the agents; find in the scrollback
- Side panel: processes and ports, files, find in files, git changes (stage, discard, commit, push, history), GitHub issues and pull requests
- A small editor, or your own Neovim in its place; undo and find, diffs in one or two columns, rendered Markdown with Mermaid diagrams, pictures, and any file byte by byte
- At the prompt (bash, zsh, PowerShell): lines of several lines, suggestions from the history, colors, completion with descriptions, Ctrl-R search; fish and nushell bring their own
- Themes (13, your own YAML with gradients and pictures, or `.itermcolors`), `config.json`, settings and shortcut pages; English, Portuguese, Chinese, Japanese and Russian
- Mouse, selection, copy and paste, scrolling back, Ctrl-click on addresses and files, notifications, a tray icon with the agents, input methods
- Other machines over `ssh`: `machine add`, `machine install`, `-m HOST` on any command, `machine forward`; the Files tab of an `ssh` pane browses, edits and copies over SFTP; a lost connection comes back by itself; ports of a remote workspace are forwarded by themselves
- Shell integration for bash, zsh, fish, nushell and PowerShell, with a history for each pane if you like
- Layout, folders and screens come back after a crash or reboot
- Agents: detection, live status (read from the screen without hooks), an inbox and a board, `wait --until done`, resume after a restart, fork, hooks for 25 agents

## Credits

ttb follows the ideas and command line of [tty59](https://github.com/nathabonfim59/tty59), a fork of
[tty7](https://github.com/l0ng-ai/tty7) by l0ng-ai. It is a new implementation and shares no code with
either.

MIT, see [LICENSE](LICENSE). Notices for the Blood code in the binary are in [licenses](licenses).
