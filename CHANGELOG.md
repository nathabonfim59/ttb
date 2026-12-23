# Changelog

## Unreleased

- Fixed: a click on a row of a menu only closed the menu, so *Move to Group…* and the rest worked with the keyboard alone. Rows, tabs and fields of every menu and form can be clicked now, and the wheel scrolls them.
- A right click below the tabs makes a new tab or group.
- The editor keeps several files open in a tab, has several cursors, replaces, goes to lines, names and brackets, comments, moves, doubles, joins and sorts lines, saves under another name and has a menu.
- UTF-16, UTF-8 with BOM and Windows-1252 files can be edited and stay as they are. `.editorconfig` is followed.
- *Give to Agent* types the file and the selected lines for the agent in the tab.
- *Info* shows the processor and memory of each process, on Linux and macOS.
- Suggestions prefer what you ran in this folder and leave out commands that failed. Search Everywhere finds actions in every language of the interface.
- Forking a conversation while its agent is in the middle of a turn warns first.
- Ctrl-G in an open file goes to a line; F3 finds the next one.
- Windows: the window, the server and the command line, with PowerShell, Command Prompt, Git Bash and WSL, the tray, the Credential Manager, Mica and Acrylic, and a zip to install from. [What is different there](https://nathabonfim59.github.io/ttb59/windows.html).
- A window on macOS 15 and newer (Apple silicon), with its menu bar, Cmd shortcuts, input methods, the login keychain and `ttb59.app`. [What is different there](https://nathabonfim59.github.io/ttb59/macos.html).
- Builds and packages for Linux on arm64.
- Tabs with an agent show its letter in its color.
- Pictures in rendered Markdown files, and in issues and pull requests when GitHub hosts them.
- Paths that an agent prints from another folder than the pane's are found and open.
- Ctrl-Shift-Enter in an open file lets it fill the window, and docks it again.
- `font_thicken` draws heavier letters. On macOS a window that isn't opaque blurs what is behind it.
- `ttb59 server restart` keeps every program in the panes running, on Linux and macOS: the server becomes the new version in place.
- Fixed: after a full-screen program ended, the cursor of a window that was opened meanwhile was on the wrong line.
- Paths are also found in quotes with spaces in them, behind `--option=` or `note:`, with `(10,2)`, `#L10` or `", line 10` after them, and with what `ls -F` adds.
- A click with Ctrl on a path in an `ssh` pane opens it from that machine, or shows the folder there.
- A right click on a path or address offers to open it, to show it in the file manager and to copy it.
- An agent that was stopped with Escape or Ctrl-C in the middle no longer counts as working.
- Ctrl and Shift with a click pick several tabs, to move them to a group or close them together, with one question about all their worktrees.
- Closing what still runs has *Keep it open* as the first answer. A click on the `◆` of a group no longer deletes it.
- Programs hear whether the theme is light or dark (DEC 2031), and its real colors when they ask.
- A split of a tab on another machine, or with a shell you picked, has the same in it; so has a tab that is reopened.
- Tab numbers, *Next Tab* and *Close Tabs Below* go by the order in the sidebar. Repositories with the same name show the folder they are in.
- *Wake Tab*, *Copy Pane Address*. Going left and then right again ends in the pane it began in.
- That an agent is done is told a moment later, and not at all when it goes on.
- Fixed: a worktree was offered for removal although a pane in the background was still in it.
- Fixed: a theme chosen while following the desktop was forgotten.
- Fixed: the settings opened at their last line.
- *Keyboard Shortcuts…* records a shortcut by pressing it, asks before taking it from another action, and gives back one default or all.
- *Settings…* marks what you changed, can show only that, finds settings by their key and shortcuts too, resets one with Ctrl-E, and lists the fonts.
- *Agent Hooks…* in the settings installs, updates and removes the hooks, also on another machine. `ttb59 hooks ls` shows which are outdated.
- `LaunchAgent:claude` and the like can have a shortcut. *New Agent Tab* knows every agent. A progress bar (OSC 9;4) counts as work.
- Emoji in color, from any of the usual kinds of font. Families, flags, skin tones and letters with several accents stay whole, also when copied.
- Tab completes the values of flags, and branches, `make` targets, `npm` scripts, `cargo` packages, containers, units and hosts.
- Copies to and from other machines run in the background, with a list to follow and cancel them. Files of a remote workspace can be downloaded, and have *Copy as host:path*.
- Files over `ssh` begins in the folder the shell there is in, and has a menu.
- Port forwards take an address to listen on and a note, and can be kept for a saved machine.
- Remote workspaces open in a window of their own. Past sessions show age and branch, and those of the other machine are found.
- `ttb59 machine install` fetches the right build for another kind of machine.
- `ttb59 PATH` opens a tab there in the window, or starts one. `ttb59 new --open`.
- `--group` for `tab new` and `worktree new`; `tab ls` shows the group. Every command that changes something answers with `--json`.
- `ttb59 ls` says who shows a workspace, `ttb59 agents` when an agent's hooks are missing, and `pane close` goes on after one that fails.
- `hooks`, `skill` and `server logs` work with `-m`. The skill has two more files, `ttb59 skill show commands` and `tasks`.
- The log has times, levels (`TTB59_LOG`) and three older files.
- Fixed: an agent started after another one in the same pane showed the status of the first.
- The editor selects, copies and cuts, shows line and column, and notices when another program changes the file. Each tab has its own open file.
- The edges of the sidebar, the panel and an open file can be dragged. Widths, and whether the panel is open, are kept.
- Pictures can be looked at closely and moved around, and are known by their content.
- *Open All Changes*: one diff for everything, new files too. Enter on a diff opens the file at that line.
- Search looks in the repositories of every pane and marks what matched. Info has the shell and the changes, and copies.
- Closing names the programs that still run, and asks about files that aren't saved.
- *About*, *Maximize or Restore the Window*, *Cut*.
- At the prompt, a click places the caret, a selection can be replaced, deleted or cut, and Ctrl-Z takes back. fish has the prompt features too.
- Shells over `ssh` say their folder, prompts and exit codes. Saved machines have *Shell Integration* and *Run After Signing In*.
- Ctrl over a link underlines it. Paths broken over several lines open, and `file:12:5` opens at the column.
- A double click takes a wrapped address whole, and Japanese and Chinese by script.
- The folder of a pane is known without shell integration. Notifications by OSC 99.
- Fixed: scrollback over 10,000 lines didn't show, Ctrl-3 to Ctrl-8 sent nothing, Ctrl-0 forgot the configured font size.
- Files can be dragged into the window from other programs, and out of the Files tab.
- *Switch Repository…* on the Changes page, *Set Current Launch Args as Default* for agents.
- Fixed: restarting the server could now and then leave none running, or close the window.
- The GitHub tab works without `gh`, loads in the background, and has labels, more than 50 rows, stacks of pull requests, the files of one with their patches, and a choice of remote. Info links to the branch at GitHub.
- Ctrl-R shows when a command last ran and whether it failed, and puts first what you run often or in this folder. Enter now takes the command to the prompt; Alt-Enter runs it.
- Completions for 107 more programs.
- Search Everywhere finds the past sessions of every agent with hooks.
- *SSH Machines…*: saved machines with a form, defaults, port forwards, and an import from `~/.ssh/config`. `verify_host_keys`.
- *New Worktree Tab…* asks for name, branch and agent. Closing the last tab in a worktree offers to remove it.
- Tabs can hibernate and workspaces stop: their programs end, the rest stays. `ttb59 tab sleep`, `ttb59 ws stop`.
- *New Agent Tab*, and forks of an agent's session beside, above or below its pane.
- Search Everywhere puts first what you use most, lists other shells, and has a menu for workspaces and sessions (Ctrl-E).
- An `ssh` tab whose connection failed stays and connects again on Enter; Ctrl-Shift-R does it at any time.
- Ctrl-V pastes at the prompt. `copy_join_wrapped`, and *Copy as Shown* (Ctrl-Alt-C).
- `--config-dir`, `restore_session`. A `config.json` that can't be read is kept as `config.json.corrupt`.
- Changes: menus for files, groups and commits, stash, commit and push in one step, publishing a branch, solving conflicts, and going on with or aborting a merge or rebase.
- The history draws branches in color, filters by message and shows all branches or one. From a commit: cherry-pick, revert, reset, branch.
- Files shows what git says of each file, goes to a file by name, and makes, renames and deletes files. `files_show_hidden` keeps hidden files shown.
- Search looks as you type, with case, whole words and regular expressions, and folds by file.
- The window runs on X11 too.
- ttb59 updates itself: it finds, fetches and checks a new version, and installs it when you say so. Shells keep running. `ttb59 update` does it in a terminal.
- *Restart the Server…* in the palette, for the server to follow an update.
- Packages for Debian and Arch, and an entry in the desktop's menu.
- Fixed: a server couldn't be started from a window whose program had been replaced.
- Fixed: the window ended when the pointer was on the very first row while scrolling by pixels.
- The switcher shows the workspaces of other machines and goes there in the same window.
- Passwords for `ssh` can be kept in the keychain of the desktop; `ttb59 machine forget NAME` takes them out.
- `machine install` and `-m` work with a password too.
- Ligatures and other features of the font: `font_ligatures`, `font_features`.
- Everything around the terminals can have its own font and size: `ui_font_family`, `ui_font_size`.
- A touchpad scrolls by pixels, and a wheel glides.
- Fixed: turning the wheel back while it still glided lost some rows.
- Kitty pictures show in Unicode placeholder cells (as in tmux), beside other pictures, and as animations.
- Programs may copy text (OSC 52) and text or pictures (OSC 5522) once allowed: `program_clipboard` for this machine, `ttb59 machine clipboard NAME on` for another.
- Shift-Enter or Alt-Enter breaks the line at the prompt, and Enter runs all of it.
- `per_pane_history` gives each pane a history of its own, which goes back to the real one when the pane closes.
- Nushell and PowerShell report their folder, prompt and exit codes.
- Fixed: `wait --until free` could return before a new shell was ready.
- The interface in Chinese, Japanese and Russian (`gui_language`). Search finds the names in both languages.
- Themes can have a gradient or a picture as background, a selection color and an opacity. `.itermcolors` files work as
  themes, and Edit Theme Colors changes one color by color.
- An inbox with the agents that need you and their live terminals (Ctrl-Shift-Y), and a board (Ctrl-Alt-Shift-Y).
- Hooks for eleven more agents, among them OpenCode, Crush, Goose, Grok, Qoder and Pi, and resuming their sessions.
- The status of agents without hooks is read from what they show.
- `-m HOST attach` and `-m HOST window` keep their place when the connection is lost, and connect again.
- A pane that ends at the wrong moment no longer closes the client.
- Ports that programs of a remote workspace listen on come out on this machine by themselves. In an `ssh` tab, the
  Info page forwards them on a key press. Ctrl-click on a `localhost` address of another machine works.
- Files that aren't text can be edited byte by byte, and Ctrl-O shows any file that way.
- Mermaid sequences, states, classes, entities, pies, Gantt charts, mind maps and timelines are drawn too.
- Pictures and Mermaid flowcharts open as such, also inside rendered Markdown.
- Search Everywhere finds past Codex sessions too, and resumes them.
- Tabs can be dragged in the sidebar, and one where something happened while you were elsewhere is marked.
- Panes, and the lines between them, can be dragged; a tab dropped on the panes joins them, and a pane dropped on the
  sidebar gets a tab.
- Tabs can be in a strip on top. Ctrl-Tab shows the recent tabs while Ctrl is held.
- A scrollbar while scrolling, which can be dragged, and a wheel that eases.
- Shortcuts of several keys, like `ctrl-b n`, a prefix of your own, and Alt-1 to 9 within a group.
- A zoomed pane says so, and the zoom stays with its tab.
- Fixed: the window closed on the next key after a mouse was unplugged.
- Fixed: in a terminal, the last column of every line stayed empty.
- Long lines can wrap in the editor (Alt-Z), and a click puts the cursor on the letter.
- Ctrl-click can open files with the system's program or a command of your own.
- Folders of another machine can be deleted with what is in them.
- Pinned groups in the sidebar, by name or for a folder. Groups fold, and tabs and groups have a menu on right click.
- The sidebar can list the running agents instead of the tabs, and puts `ssh` tabs under their machine.
- A tray icon that turns amber when an agent waits for you. Its menu lists the agents, and a click leads to one.
- A click on a notification leads to its pane.
- The theme can follow the system's light and dark setting.
- Every agent tty59 knows is recognized, and your own names for them with `agent_commands`.
- A menu on right click in a pane. A double click takes whole addresses, paths and what is between brackets; Shift-click
  extends a selection; a double click on a tab names it.
- Copy, paste, font size and full screen work from Search Everywhere in the window too.
- Bold and italic text use the font's own bold and italic faces. `font_fallbacks` names further fonts.
- `hooks install` knows Copilot, Kimi and Vibe too, and Kimi and Hermes sessions resume after a restart.
- New settings: shell, starting folder and environment of new panes, the pointer and the wheel, readable bright colors,
  the window at startup, line height, window opacity, blinking cursor and bell. Edits to `config.json` apply at once.
- Go to Workspace 1 to 9, for keys of your own.
- `hooks install all` says so when it finds no agents.

## 0.1.0 (2026-12-23)

The first release, for Linux.

- Shells, tabs and splits that outlive the window, and a layout that survives a reboot.
- A client for any terminal and a Wayland window, with kitty and sixel pictures and kitty's keyboard protocol.
- Search Everywhere; a sidebar by repository; a panel with processes, files, search, git changes and GitHub.
- A small editor with undo, diffs and rendered markdown.
- Suggestions, colors and completion at the prompt in bash and zsh.
- Commands for scripts and coding agents, live agent status, a skill, and a git worktree per task.
- Other machines over `ssh`: saved machines, port forwarding, files over SFTP, and ttb59 on the far side.

Not there yet: macOS, Windows and X11, reconnecting, languages other than English. The README has the list.
