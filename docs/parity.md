---
title: What is still missing
---
# What is still missing

ttb59 aims at everything [tty59](https://github.com/nathabonfim59/tty59) documents. This is what it doesn't do yet.

## Platforms

- [x] X11, except for input methods
- [ ] macOS
- [ ] Windows
- [x] Packages (tarball, Debian, Arch) and updates; no AppImage

## Window

- [x] Chinese, Japanese and Russian
- [x] Scrolling by less than a row
- [x] Ligatures, a size of its own for everything around the terminal
- [x] Theme gradients and background images, `.itermcolors` files, a color editor

## Terminal

- [x] Several lines at the prompt, a history for each pane
- [x] PowerShell and nushell
- [x] Images from programs on an `ssh` host to the clipboard (OSC 5522)
- [x] Pictures placed by characters, and moving ones (kitty)

## Agents

- [x] Inbox and Kanban
- [x] Status read from the screen for agents without hooks
- [x] Hooks for the agents that document theirs
- [ ] Hooks for TraeCode, Prime Agent, Empryo, Muse and jcode: I found no description of theirs
- [x] Resuming sessions

## Files

- [x] Mermaid diagrams: flowcharts, sequences, states, classes, entities, pies, Gantt charts, mind maps and timelines

## Other machines

- [x] Workspaces of other machines in the switcher
- [x] Passwords in the system's keychain

## Found when comparing with tty59's documentation again

- [x] Git: stash, commit and push in one step, publish a branch, start a repository, solve conflicts, discard everything
- [x] Git history: branches as lines, a filter, all branches, and a commit's menu (cherry-pick, revert, reset, branch from here)
- [x] Git: choose between several repositories below a folder
- [x] Files: `files_show_hidden`; search as you type, with case, whole word and folding by file
- [x] Tabs: new worktree tab, offer to remove a worktree with its tab, hibernate, new agent tab, fork beside or below
- [x] Workspaces: stop one, open one in another window, its tabs in the switcher
- [x] Copy: `copy_join_wrapped`, copy the rows as shown, Ctrl-V at the prompt
- [x] Prompt: when a command last ran and whether it failed, ranking by folder, more command descriptions
- [x] Search Everywhere: what you use most comes first, other shells (`custom_shells`), a menu for a row
- [x] Sessions of more agents than Claude Code and Codex
- [x] SSH: reconnect a pane
- [x] SSH: a page for saved hosts with defaults and forwards, import from `~/.ssh/config`
- [x] GitHub: label filter, more than 50, stacked pull requests, changed files, choice of remote, without `gh`
- [x] Files dragged in from the desktop
- [x] Settings: `restore_session`, `config.json.corrupt`, `--config-dir`

## Found by a second comparison

Done:

- [x] Shell integration over `ssh`, a line to run first
- [x] Mouse editing and undo at the prompt, prompt features in fish, typing on its own row behind a long prompt
- [x] Links underlined under the pointer, paths broken over lines, columns
- [x] Scrollback over 10,000 lines, OSC 99, folders without shell integration

Missing:

- [ ] Remote: installing for another system, downloads and *Copy as host:path* in Files, a list of transfers, other bind addresses and descriptions for ports, remote workspaces in their own window, searching sessions and sending diffs there
- [ ] Color emoji
- [ ] Completions for the values of flags
- [ ] Editor: selecting text, noticing changes on disk, line and column, one document for each tab
- [ ] Dragging the edges of the sidebar, the panel and the document, and keeping their widths
- [ ] Pictures: zoom, moving around, telling them by content
- [ ] All changed files in one diff, new files as a diff
- [ ] Info: shell, changes, copying from its rows. Search in the repositories of every pane
- [ ] Asking before closing names what runs. *About*
- [ ] Settings: recording shortcuts, resetting them, showing only what was changed, choosing a font
- [ ] Agents: hooks from the settings page, a mark when they are outdated, progress (OSC 9;4), `LaunchAgent:<name>` as a key, more programs in quick launch
- [ ] Command line: `ttb59 PATH`, `--group`, `new --open`, JSON from every command, a skill in several files
- [ ] Log levels and older logs
