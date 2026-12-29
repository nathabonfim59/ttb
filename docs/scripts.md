# Let agents run ttb

Everything ttb does is a command, so that your agents can do it for you. One of them can open panes, start servers and
builds in them, give tasks to other agents, wait until those are done or have a question, read their screens and answer.
You see all of it happen in the window, and can type into any of the panes yourself.

```sh
ttb skill install      # teaches your agent the commands
```

Then ask for it in your own words: "Have Codex fix the login redirect in its own worktree, and tell me when it's done."
What the agent runs for that:

```sh
ttb worktree new fix-login --agent codex --task "Fix the login redirect" --json
ttb wait %7 --until waiting,done --timeout 1800   # it has a question, or is done
ttb capture %7 --tail 30                          # what is on its screen
ttb send %7 'Back to where they came from' --enter
```

## The skill

`ttb skill install` teaches agents these commands. `ttb skill show` prints what they read; `ttb skill show commands`
lists every command with its JSON, `ttb skill show tasks` is about handing over work.

It goes to `~/.claude/skills`, or with `--agent agents` to `~/.agents/skills`, where other agents look. `--dir` takes
any other folder. After an update of ttb, install it again.

## The commands

Every command takes `--json`. Inside a pane, `$TTB_PANE` and `$TTB_WS` are the defaults.

```sh
ttb run -- make lint                 # a terminal of its own; exits with the command's code
ttb exec %3 -- npm test              # at the prompt of an open pane, prints only its output
ttb send %3 'yes' --enter            # types into a pane
ttb wait %3 --until done --timeout 600
ttb capture %3 --tail 40
ttb scope                            # the workspace, group, tab and pane this runs in
ttb events                           # everything that happens, a JSON object per line
```

[Commands](commands.md) has all of them.

## Choose once

A script or agent that works in one place doesn't have to name it each time:

```sh
ttb new ~/src/api --name api --use
ttb exec -- make test
ttb use api
ttb use none
```

The choice belongs to the program that runs the commands and ends with it. An agent keeps it although each of its
commands gets a new shell, and two agents have their own. A pane, `--ws` or `-m` in a command goes first. `--use` also
works with `split` and `tab new`, and `ttb use WS -m MACHINE` chooses the machine along.

For one shell only, `eval "$(ttb use api --export)"` sets variables instead.

## Run, exec or send

- `run` starts a command in a terminal of its own and waits for it. Use it for a build or a test. With `--keep` the
  terminal stays as a tab, with a shell in it.
- `exec` runs a line in a shell that is open, in its folder and with its variables, and gives back only the output. The
  shell has to be bash, zsh or fish at its prompt. When it isn't, `exec` says that the pane is busy.
- `send` types, whatever is running there. Use it for agents, a REPL, or a shell on another machine, and `capture` to
  see what came of it.

## Wait for something

| `--until` | |
|---|---|
| `waiting`, `working`, `done`, `idle` | the status of the agent there |
| `free` | the command has ended and the prompt is back |
| `exit` | the pane is gone |

Several stand together with commas. Without `--until` it is `waiting,done,exit`. `--changed` ignores the state it is in
now, for use right after `send`. The exit code is 0 when it happened, 124 when `--timeout` ran out, and 1 when the pane
ended first.

A dev server in a pane of its own, for a script:

```sh
P=$(ttb split --v)                 # prints the new pane, such as %8
ttb send "$P" 'npm run dev' --enter
ttb capture "$P" --tail 20
ttb pane close "$P"
```
