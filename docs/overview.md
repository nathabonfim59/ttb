# Overview

ttb is a terminal whose shells live in a server of their own. A window, a terminal or the browser of a phone shows them.
Close any of these and the shells go on; open one again and you are where you left off.

This manual has six parts. New here? [Install it](install.md), then go through the [first steps](first-steps.md): ten
minutes.

## How it fits together

- **The server** runs in the background and owns every shell. ttb starts it by itself when it is needed.
- **A workspace** is a set of tabs, for example one for each project or one for everything. A window shows one
  workspace.
- **A tab** has one or more **panes**, side by side or below each other. Each pane is a shell.
- **The window** (`ttb window`) and **the terminal** (`ttb`) show the same workspace. The window has shortcuts of its
  own, the terminal has Ctrl-B and a key.
- **The panel** at the right shows the files, the changes and the GitHub page of the repository that the pane is in.

![The window with tabs of two repositories in the sidebar and a shell at the right.](assets/manual/tabs-light.webp "Tabs stand under their repository. The dots and letters are agents, the right end of the status line says who needs you.")

## What outlives what

| When | Your programs | Tabs, splits, folders |
|---|---|---|
| you close the window or the terminal | go on | stay |
| the connection to another machine is lost | go on over there | stay |
| ttb updates itself, on Linux and macOS | go on | stay |
| the server ends, the computer crashes or restarts | end | come back, with what was on the screens |

In the last case each pane gets a fresh shell in its old folder, and coding agents go on with their session where ttb
knows it. What was on the screen comes back up to 2,000 lines. It is written down every five seconds.

### Programs that come back

A program can tell ttb how to start it again, by the
[Program Resume Protocol](https://www.superlogical.com/rex/docs/build/program-resume) (OSC 7577). After a restart, or
when its tab wakes up, ttb types `ttb resume` at the first prompt of the pane. That prints the command and becomes the
program, in the folder it was in and as a job of your shell. In a pane that was opened on the program itself, such as
with `ttb split --v -- nvim`, it takes the place of the shell, so the pane closes when you quit it, as before; PowerShell and the
command prompt can't make way like that and stay. A program that you quit doesn't come back, nor one that
couldn't be started the last time.

Only programs that run in the pane on this computer can do that: they prove it with a secret in their environment
(`OSC7577_TOKEN`). A file that you print or a machine you are connected to with `ssh` can't. But whatever runs as you
in the pane can name any command. *Resume programs after a restart* turns all of it off; after that, new panes get no
secret. As root nothing comes back unless `"restore_programs": true` is in the [settings file](settings.md).

## Where to find what

- **Start:** [Install](install.md), [On macOS](macos.md), [On Windows](windows.md) and the
  [first steps](first-steps.md).
- **The window:** [tabs and panes](tabs.md), [the sidebar](sidebar.md), how to [find anything](search.md),
  [the prompt](prompt.md), and [copying and links](copy.md).
- **Files and code:** [the panel](panel.md), [files](files.md), [the editor](editor.md) or your own [Neovim](neovim.md),
  [changes](changes.md) and the [history](history.md) in git, and [GitHub](github.md).
- **Agents:** [run them](agents.md), [see who needs you](inbox.md), get their [exact status](hooks.md), give each task
  [a checkout](worktrees.md), and let agents and scripts [run ttb](scripts.md).
- **Other machines:** [connect](remote.md), [copy files](remote-files.md), [forward ports](ports.md), keep
  [shells over there](remote-workspaces.md), and use it [on the phone](phone.md).
- **Reference:** [keys](keys.md), [settings](settings.md) with [the list of all](all-settings.md), [themes](themes.md),
  [commands](commands.md), [updating](update.md), and [what to do when it doesn't work](problems.md).
