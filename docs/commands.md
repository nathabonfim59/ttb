# Commands

`ttb` alone opens the workspace in this terminal. `ttb help` prints this list in short.

- **Names:** a pane is `%4`, a tab `@7`, a workspace its number or name. Inside a pane, leaving it out means the pane
  you are in.
- **For scripts:** `--json` prints one object, `-q` nothing. `ttb skill show commands` says what is in each object.
- **Elsewhere:** `-m MACHINE` runs any of them on [another machine](remote-workspaces.md), `--config-dir DIR` with other
  settings.
- **Exit codes:** 0 is done, 1 failed, 2 a command that makes no sense, 124 time ran out. `run` and `exec` pass on that
  of what they ran.

## Open and show

| Command | |
|---|---|
| `ttb PATH...` | a tab in each folder, in the window; opens one if there is none |
| `ttb attach [WS]` | a workspace in this terminal |
| `ttb window [WS]` | a workspace in a window |
| `ttb ls` | the workspaces and who shows them |
| `ttb new [PATH] [--name NAME] [--open]` | a workspace with a shell in it |
| `ttb scope` | the workspace, group, tab and pane this runs in |
| `ttb use [WS or %PANE]` | [chooses](scripts.md#choose-once) what later commands mean; `none` forgets it |

## Run and read

| Command | |
|---|---|
| `ttb run [--keep] [--cwd DIR] -- CMD...` | a command in a terminal of its own |
| `ttb exec [%PANE] [--timeout SECS] -- LINE` | a line at an open prompt |
| `ttb send [%PANE] TEXT [--enter] [--key KEY]` | types text or keys, such as `C-c`, `Escape` or `F5` |
| `ttb send [%PANE] --stdin`, `--from-file PATH` | types what comes from a pipe or a file |
| `ttb capture [%PANE] [--tail N] [--scrollback] [--ansi]` | what is on the screen |
| `ttb wait [%PANE] [--until STATE,...] [--changed] [--timeout SECS]` | [waits](scripts.md#wait-for-something) |
| `ttb procs [%PANE]` | its processes and the ports they listen on |
| `ttb events` | what happens, a JSON object per line |

## Arrange

| Command | |
|---|---|
| `ttb split [%PANE] --v` or `--h` | a pane below, or to the right; `--ratio 0.3` for its share |
| `ttb ws tree`, `new`, `rename`, `stop`, `rm`, `detach` | workspaces; `stop` lets one hibernate, `rm` ends its shells |
| `ttb tab ls`, `new`, `rename`, `move`, `sleep`, `close` | tabs |
| `ttb tab group @TAB... GROUP` | puts tabs into a group; `none` takes them out |
| `ttb tab select`, `wake`, `closed`, `reopen` | brings a tab to the front, wakes it, lists the closed ones, brings one back |
| `ttb group ls`, `new`, `rename`, `move`, `fold`, `unfold`, `rm` | the groups of the [sidebar](sidebar.md#pinned-groups), by name or id |
| `ttb group color GROUP COLOR` | `red`, `yellow`, `green`, `cyan`, `blue`, `magenta`, one like `7fb4ca`, or `none` |
| `ttb group folder GROUP DIR` | tabs in that folder join by themselves; `none` ends that |
| `ttb pane ls`, `state`, `close` | panes |
| `ttb pane focus`, `swap`, `resize`, `clear`, `restart`, `handled` | what a window does with panes |
| `ttb pane move %PANE [--to %PANE --side SIDE]` | to the `left`, `right`, `up` or `down` side of another pane, or into a tab of its own |

## Agents and worktrees

| Command | |
|---|---|
| `ttb agents` | the running agents and what they are doing |
| `ttb hooks ls`, `install`, `remove` | [exact status](hooks.md) |
| `ttb skill install`, `show` | [teaches agents](scripts.md#the-skill) these commands |
| `ttb worktree new`, `ls`, `rm`, `clean`, `restore` | [a checkout per task](worktrees.md#on-the-command-line) |

## Machines and the phone

| Command | |
|---|---|
| `ttb machine ls`, `add`, `rm` | [saved machines](remote.md) |
| `ttb machine install HOST` | puts ttb there |
| `ttb machine ports [HOST]`, then `add`, `rm`, `on` or `off` | [ports that open with every connection](ports.md#ports-of-a-machine) |
| `ttb machine forward HOST PORT...` | [ports](ports.md#from-the-command-line), for as long as it runs |
| `ttb machine forget NAME` | takes its passwords out of the keychain |
| `ttb machine clipboard NAME on` or `off` | whether its programs may copy here |
| `ttb phone [--tailscale]`, `phone ls`, `phone rm NAME` | [the phone](phone.md) |

## The program itself

| Command | |
|---|---|
| `ttb doctor` | checks the setup |
| `ttb server start`, `stop`, `restart`, `status`, `logs` | the server; `stop` ends every shell |
| `ttb update [--check]` | [the newest version](update.md) |
| `ttb setup` | on [Windows](windows.md#install): Start menu and `PATH` |
| `ttb version`, `ttb help` | |
