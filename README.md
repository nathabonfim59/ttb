# ttb59

A terminal workbench whose shells outlive its windows, written in [Blood](https://blood-lang.org)
with the standard library, libc and some of Blood's own packages (terminal engine, pictures,
regular expressions, markdown, fuzzy search, syntax colors, SVG and Mermaid). It is one binary that needs only libc.

> [!WARNING]
> **Early.** Linux, macOS and Windows; the table below says what is still missing.

A background daemon owns every shell. Close the client and they keep running; scripts and agents can
open panes, type into them, wait for commands and read the result.

## Install

Get the binary from the [releases](https://github.com/nathabonfim59/ttb59/releases); [Install](docs/install.md)
has the steps.

**[Docs](https://nathabonfim59.github.io/ttb59/):** [On macOS](docs/macos.md) · [On Windows](docs/windows.md) · [Using it](docs/using.md) · [Settings](docs/settings.md) · [Agents and scripts](docs/agents.md) ·
[Other machines](docs/remote.md) · [On the phone](docs/phone.md) · [Changelog](CHANGELOG.md)

## Build

Needs Blood 0.0.19 and Clang 19.

```sh
blood pkg fetch                         # once, for the packages it uses
BLOOD_CC=clang-19 blood build -o bin/ttb59
BLOOD_CC=clang-19 scripts/check.sh      # type check, unit tests and end-to-end checks
```

For Windows, see [there](docs/windows.md#build).

## Use

```sh
ttb59                           # open the workspace here; Ctrl-B d leaves it running
ttb59 window                    # the same in a window of its own
ttb59 ~/code                    # a tab there in the window, or a window
ttb59 new ~/code --name demo    # a workspace with a shell in it; starts the daemon
ttb59 pane ls
ttb59 split %3 --h              # a second pane to the right
ttb59 send %3 'make test' --enter
ttb59 wait %3 --until free
ttb59 capture %3 --tail 20
ttb59 run -- make lint          # streams the output, exits with its code
ttb59 hooks install             # let Claude Code report its status
ttb59 agents
ttb59 -m devbox attach           # the same on another machine, after `ttb59 machine install devbox`
```

`ttb59 help` lists the rest. Inside a pane, `$TTB59_PANE` and `$TTB59_WS` are the defaults.

## Status

| Works | Not yet |
|---|---|
| Persistent shells, workspaces, tabs, split panes | |
| Blood's `vt` engine: colors, wide characters, scrollback, reflow, links; kitty pictures (also moving, and in placeholder cells) and sixel; kitty's keyboard protocol in the window | |
| Command line: `run`, `exec`, `split`, `send`, `capture`, `wait`, `events`, `procs` with ports, `doctor`, JSON output | |
| Git worktrees per task: `ttb59 worktree new --agent claude --task "..."` | |
| A skill for coding agents: `ttb59 skill install` | |
| Terminal client and a window on Wayland, X11, macOS or Windows: tabs, splits, zoom, resize, swap, dragging panes and tabs anywhere, tabs at the side or on top | |
| Search Everywhere (Ctrl-Shift-P, or Ctrl-B Space): actions, tabs, past Claude Code and Codex sessions, ssh hosts | Sessions of other agents |
| Sidebar by repository or in pinned groups, with branch and agent status, or only the agents; find in the scrollback | |
| Side panel: processes and ports, files, find in files, git changes (stage, discard, commit, push, history), GitHub issues and pull requests | |
| A small editor with undo and find, diffs in one or two columns, rendered Markdown with Mermaid diagrams, pictures, and any file byte by byte | |
| At the prompt (bash, zsh, PowerShell): lines of several lines, suggestions from the history, colors, completion with descriptions, Ctrl-R search; fish and nushell bring their own | |
| Themes (13, your own YAML with gradients and pictures, or `.itermcolors`), `config.json`, settings and shortcut pages; English, Chinese, Japanese and Russian | |
| Mouse, selection, copy and paste, scrolling back, Ctrl-click on addresses and files, notifications, a tray icon with the agents, input methods (not yet tried with a real one) | |
| Other machines over `ssh`: `machine add`, `machine install`, `-m HOST` on any command, `machine forward`; the Files tab of an `ssh` pane browses, edits and copies over SFTP; a lost connection comes back by itself; ports of a remote workspace are forwarded by themselves | |
| Shell integration for bash, zsh, fish, nushell and PowerShell, with a history for each pane if you like | |
| Layout, folders and screens come back after a crash or reboot | |
| Agents: detection, live status (read from the screen without hooks), an inbox and a board, `wait --until done`, resume after a restart, fork, hooks for 20 agents | Hooks for TraeCode, Prime Agent, Empryo, Muse and jcode |

The full list of what is missing is in [docs/parity.md](docs/parity.md).

## Credits

ttb59 follows the ideas and command line of [tty59](https://github.com/nathabonfim59/tty59), a fork of
[tty7](https://github.com/l0ng-ai/tty7) by l0ng-ai. It is a new implementation and shares no code with
either.

MIT, see [LICENSE](LICENSE). Notices for the Blood code in the binary are in [licenses](licenses).
