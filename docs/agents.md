# Coding agents and scripts

Every command takes `--json`. Inside a pane, `$TTB59_PANE` and `$TTB59_WS` are the defaults.

```sh
ttb59 run -- make lint                 # a terminal of its own; exits with the command's code
ttb59 exec %3 -- npm test              # at the prompt of an open pane, prints only its output
ttb59 send %3 'yes' --enter            # types into a pane
ttb59 wait %3 --until done --timeout 600
ttb59 capture %3 --tail 40
ttb59 events                           # everything that happens, a JSON object per line
```

## Status

`ttb59 agents` lists running agents, and the sidebar marks the ones that work, wait for you or are done.
The window also has a tray icon that turns amber when an agent waits. Its menu lists the agents, and a click shows one.
On GNOME the tray needs the AppIndicator extension.
For exact status, let them report it:

```sh
ttb59 hooks install          # Claude Code
ttb59 hooks install all      # every one it finds: also Codex, Gemini, Qwen, Droid, Cursor, Copilot, Kimi, Vibe
ttb59 hooks remove all
```

This adds entries to the agent's own settings file and leaves what is already there. Codex asks you to
trust new hooks before it runs them.

## The skill

`ttb59 skill install` teaches agents these commands. `ttb59 skill show` prints what they read.

## A checkout per task

```sh
ttb59 worktree new fix-login --agent claude --task "Fix the login redirect"
ttb59 worktree ls
ttb59 worktree rm fix-login --close-panes
```

Worktrees are made in `.ttb59/worktrees` of the repository. Ignored files named in `.worktreeinclude`
are copied along, and an executable `.ttb59/setup` runs first, with `TTB59_ROOT_PATH`,
`TTB59_WORKTREE_PATH`, `TTB59_WORKTREE_NAME` and `TTB59_PORT` set.
