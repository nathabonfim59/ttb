# Status and hooks

Without any setup, the status comes from what an agent shows: its spinner, its "esc to interrupt" line, and the menus it
asks with. A progress bar that it reports (OSC 9;4) counts as work. That is a good guess, not more. For exact status,
let them report it:

```sh
ttb hooks install          # Claude Code
ttb hooks install codex    # another one
ttb hooks install all      # every one it finds
ttb hooks remove all
ttb hooks ls               # installed, outdated or missing
```

*Agent Hooks…* in the settings does the same. In a window onto another machine, and with `ttb -m HOST hooks`, it is
about the agents there. *Outdated* means that this version of ttb writes other hooks than those in the file.

This adds entries to the agent's own settings file and leaves what is already there. Pi, Oh My Pi and OpenCode get a
small extension file instead. Codex and TraeCode ask you to trust new hooks before they run them.

An agent that runs already may not see them: start it again.

## Check that it works

```sh
ttb hooks ls       # installed, outdated or missing, for each agent
ttb agents         # what each running agent is doing now
```

`ttb agents` names the agents whose hooks are missing. If the status doesn't change although they are installed:

- The agent has to run in a pane of ttb. Elsewhere the hooks do nothing.
- *is not plain JSON, so I left it alone*: the agent's settings have comments or a mistake. ttb doesn't touch such a
  file. Repair it, or add the hook by hand.
- `outdated`: run `ttb hooks install` with the agent's name again.

## Which agents

| Agents | |
| --- | --- |
| Claude Code, Codex, Gemini, Qwen, Droid, Cursor, Copilot, Kimi, Vibe, Grok, Goose, Qoder, Qoder CN, CodeBuddy, Auggie, Crush, Antigravity, Pi, Oh My Pi, OpenCode 1, TraeCode, Empryo, Muse, jcode, Prime Agent up to 0.9 | have hooks |
| Aider, Amp, Hermes, Prime Agent from 0.10 | status from the screen |

The hooks of Claude Code, Codex, Gemini, Qwen, Copilot, Kimi, Vibe, Goose, CodeBuddy, Crush, Pi, OpenCode, jcode,
Empryo, Muse and Prime Agent 0.9 were tried with the real programs, and so was going on with their sessions; the others
need an account and are written from their documentation. OpenCode installs a package of its own the first time it has a
plugin, so its next start is slow.

## Agents with peculiarities

- **jcode** gets a line for each event in the `[hooks]` table of its `config.toml`, beside the commands you have there.
  It runs the hooks of all its sessions from one server that doesn't say which terminal they are in. ttb finds the pane
  by its session and folder. When two new ones in the same folder can't be told apart, their status is read from the
  screen.
- **Muse** clears the environment of its hooks, so they look for their pane in that of Muse itself.
- **Empryo** is told by `EMPRYO_HOOK_ENV` to pass on ttb's variables. It also runs the hooks of Claude Code, Codex and
  Copilot; what they report counts as Empryo's.
- **Prime Agent** documents extensions for 0.9. There is nothing about them in the documentation of 0.10, which was
  written anew.

## Notifications of your own

Any program can send a notice by printing it. This is shown like that of an agent:

```sh
printf '\033]777;notify;Backup;It is done\007'
```
