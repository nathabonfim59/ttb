---
title: What is still missing
---
# What is still missing

ttb59 aims at everything [tty59](https://github.com/nathabonfim59/tty59) does. This is what it doesn't do yet.

The lists below come from tty59's documentation. Its changelog names more; this is what is missing of that:

- [ ] The window's interface: icons, and buttons for what the panels and dialogs do with keys
- [ ] Windows: a restart of the server ends the programs in the panes
- [ ] Editor: language servers, a split, marks for changed lines, GB18030
- [ ] Files over 16 MB as bytes; copying and saving pictures that are shown
- [ ] GitHub: checks, reviews and whether a pull request can be merged; several `gh` accounts
- [ ] Changes: a filter, a tree, a diff that stays current, folding files in it
- [ ] Agents: a composer for long messages, the question itself beside *waiting*, pasting pictures
- [ ] `ssh` panes: completing paths there, files dropped on a pane
- [ ] Addresses wrapped in tables
- [ ] Machines: *Test* in the form, updating from the menu, choosing from one machine, how far away it is
- [ ] Underlines in their styles and colors, kitty pictures from files and shared memory
- [ ] Info: processor and memory of each process on Windows
- [ ] macOS: a click on a notification, being the default terminal
- [ ] A companion on the phone; screen readers

## Platforms

- [x] X11, except for input methods
- [x] macOS on Apple silicon, Linux on arm64
- [x] Windows on x86-64
- [ ] Windows on arm64 as a build of its own: Blood has none; the other one runs there in emulation where that knows AVX2
- [x] Packages (tarball, Debian, Arch, `ttb59.app`, a zip for Windows) and updates; no AppImage or setup program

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
- [x] A graphical interface in the window: interface font, surfaces, rounded selections, cards with shadows, menus at the pointer
- [x] Editor: selecting, changes on disk, line and column, several open files in each tab, several cursors, replacing, lines and names to go to, encodings, `.editorconfig`, *Save As*, a menu
- [x] Dragging the edges of the sidebar, the panel and the document; looking closely at pictures
- [x] All changes in one diff; Search in the repositories of every pane; more in Info
- [x] Asking before closing names what runs, *About*

Missing:

- [x] Remote: installing for another system, downloads and *Copy as host:path* in Files, a list of transfers, other bind addresses and descriptions for ports, remote workspaces in their own window, searching sessions and sending diffs there
- [x] Color emoji, joined sequences and flags included
- [x] Completions for the values of flags
- [x] Settings: recording shortcuts, resetting them, showing only what was changed, choosing a font
- [x] Agents: hooks from the settings page, a mark when they are outdated, progress (OSC 9;4), `LaunchAgent:<name>` as a key, more programs in quick launch
- [x] Command line: `ttb59 PATH`, `--group`, `new --open`, JSON from every command, a skill in several files
- [x] Log levels and older logs
