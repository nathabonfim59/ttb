# Coding agents and scripts

Everything ttb59 does is a command, so that your agents can do it for you. One of them can open panes, start servers and
builds in them, give tasks to other agents, wait until those are done or have a question, read their screens and answer.
You see all of it happen in the window, and can type into any of the panes yourself.

```sh
ttb59 skill install      # teaches your agent the commands
```

Then ask for it in your own words: "Have Codex fix the login redirect in its own worktree, and tell me when it's done."
What the agent runs for that:

```sh
ttb59 worktree new fix-login --agent codex --task "Fix the login redirect" --json
ttb59 wait %7 --until waiting,done --timeout 1800   # it has a question, or is done
ttb59 capture %7 --tail 30                          # what is on its screen
ttb59 send %7 'Back to where they came from' --enter
```

## The commands

Every command takes `--json`. Inside a pane, `$TTB59_PANE` and `$TTB59_WS` are the defaults.

```sh
ttb59 run -- make lint                 # a terminal of its own; exits with the command's code
ttb59 exec %3 -- npm test              # at the prompt of an open pane, prints only its output
ttb59 send %3 'yes' --enter            # types into a pane
ttb59 wait %3 --until done --timeout 600
ttb59 capture %3 --tail 40
ttb59 scope                            # the workspace, group, tab and pane this runs in
ttb59 events                           # everything that happens, a JSON object per line
```

## Status

`ttb59 agents` lists running agents, and the sidebar marks the ones that work, wait for you or are done.
The window also has a tray icon that turns amber when an agent waits. Its menu lists the agents, and a click shows one.
On GNOME the tray needs the AppIndicator extension.

Without any setup, the status comes from what an agent shows: its spinner, its "esc to interrupt" line, and the
menus it asks with. A progress bar that it reports (OSC 9;4) counts as work. That is a good guess, not more. For exact status, let them report it:

```sh
ttb59 hooks install          # Claude Code
ttb59 hooks install codex    # another one
ttb59 hooks install all      # every one it finds
ttb59 hooks remove all
ttb59 hooks ls               # installed, outdated or missing
```

*Agent Hooks…* in the settings does the same. In a window onto another machine, and with `ttb59 -m HOST hooks`, it is
about the agents there. *Outdated* means that this version of ttb59 writes other hooks than those in the file.

| Agents | |
| --- | --- |
| Claude Code, Codex, Gemini, Qwen, Droid, Cursor, Copilot, Kimi, Vibe, Grok, Goose, Qoder, Qoder CN, CodeBuddy, Auggie, Crush, Antigravity, Pi, Oh My Pi, OpenCode 1, TraeCode, Empryo, Muse, jcode, Prime Agent up to 0.9 | have hooks |
| Aider, Amp, Hermes, Prime Agent from 0.10 | status from the screen |

The hooks of Claude Code, Codex, Gemini, Qwen, Copilot, Kimi, Vibe, Goose, CodeBuddy, Crush, Pi, OpenCode, jcode, Empryo,
Muse and Prime Agent 0.9 were tried with the real programs, and so was going on with their sessions; the others need an
account and are written from their documentation. OpenCode installs a package of its own the first time it has a plugin, so its next start is slow.
Search Everywhere lists past sessions with their agent, age, branch and folder, and Enter goes on with one. It reads
what these agents keep themselves: Claude Code, Codex, Gemini, Qwen, Qoder, CodeBuddy, Droid, Copilot, Kimi, Pi, Oh My Pi,
Cursor (those of the folder you are in) and OpenCode. Reading was tried with files that the real Pi and OpenCode wrote;
Gemini, Copilot and Kimi follow descriptions of their files, and the rest is partly from memory: one that has its sessions
in another form shows none. For every other agent with hooks, sessions show once it reported them to ttb59.
Agents that reported a session go on with it after a restart of the server or the computer.

This adds entries to the agent's own settings file and leaves what is already there. Pi, Oh My Pi and OpenCode get a
small extension file instead. Codex and TraeCode ask you to
trust new hooks before they run them.

- **jcode** gets a line for each event in the `[hooks]` table of its `config.toml`, beside the commands you have there.
  It runs the hooks of all its sessions from one server that doesn't say which terminal they are in. ttb59 finds the pane
  by its session and folder. When two new ones in the same folder can't be told apart, their status is read from the screen.
- **Muse** clears the environment of its hooks, so they look for their pane in that of Muse itself.
- **Empryo** is told by `EMPRYO_HOOK_ENV` to pass on ttb59's variables. It also runs the hooks of Claude Code, Codex and
  Copilot; what they report counts as Empryo's.
- **Prime Agent** documents extensions for 0.9. I found nothing about them in 0.10, which was written anew.

## Writing a longer message

Ctrl-Shift-I, or Ctrl-B `M`, opens a box to write to the agent in front. Enter sends it; Ctrl-J, Alt-Enter or
Shift-Enter begins a new line. `@` names a file of the project and `/` at the start a command: the agent's own, and
those in the project's and your folders for commands and skills. Files dropped on the window come in as their paths, and pasted
pictures as the path of a PNG.
Undo, words and selecting work as in the editor. Esc puts the box away and keeps the text for that pane. When the agent
asks something, the box does that by itself, so your keys reach the question.

![The box for a message to claude, with a file of the project offered below the text.](assets/manual/message-light.webp "After an @ it offers files of the project.")

## Pictures and files

In the window, pasting a picture into an agent's pane saves it to a temporary folder and gives the agent its path.
Bitmaps and TIFFs, which is what copied screens often are, become PNGs. Files dropped on a pane give their paths too.
When the pane is in ssh, all of it is copied to that machine first, folders and large files too, and so are files whose
paths you paste. They go to a new folder in `~/.cache/ttb59/pasted` there that only you can read; ttb59 removes those that
are older than a week when it copies again.

## The inbox and the board

Ctrl-Shift-Y, or Ctrl-B `A`, shows the agents of the workspace instead of its tabs, with the live terminal of the one
picked. Those that wait for you come first, the longest wait on top, then finished turns you have not seen.
**Other agents** has the rest. Ctrl-Alt-Shift-Y, or Ctrl-B `B`, shows the same agents as a board with the columns
Waiting, Working, Done, Idle and Exited.

![The inbox: Currency column waits for a permission, Webhook retries is done. The question of the first is at the right.](assets/manual/inbox-light.webp "The inbox: one agent asks for a permission, one is done.")

![The board with the columns Waiting, Working, Done, Idle and Exited.](assets/manual/board-light.webp "The same agents on the board.")

| Key | Does |
| --- | --- |
| Up, Down, `j`, `k` | another agent |
| Left, Right, `h`, `l` | another column of the board |
| Enter | type in its terminal; on the board, open it in the inbox |
| Esc | back to the list; from the list, back to the tabs |
| `[`, `]` | another project: the groups of the sidebar |
| `/` | search titles, agents, projects and questions |
| `m`, or Ctrl-Alt-Shift-U | you dealt with this one; it comes back when something new happens |
| `o` | show or fold the other agents |
| `b` | the board and back |

An agent with hooks that waits for a permission shows what it asks for: the command, the file or the question.
`ttb59 agents --json` has it as `prompt`.

In a terminal of the inbox, Esc goes back to the list, so it does not reach the agent.
Ctrl-Shift-U goes to the next agent that needs you. In the inbox it also marks the one you leave as dealt with.
The right end of the status line says who needs you, or how many do; a click there opens the inbox. `open_in_inbox` in the
settings starts with it.

## The skill

`ttb59 skill install` teaches agents these commands. `ttb59 skill show` prints what they read; `ttb59 skill show commands`
lists every command with its JSON, `ttb59 skill show tasks` is about handing over work.

## A checkout per task

```sh
ttb59 worktree new fix-login --agent claude --task "Fix the login redirect"
ttb59 worktree ls
ttb59 worktree rm fix-login --close-panes
```

In the window, **New Worktree Tab…** does the same with a dialog. **New Agent Tab** (Ctrl-Alt-Shift-A) starts the agent
you used last, and **Fork Agent Session to the Right** and its siblings put a fork beside the pane.

Worktrees are made in `.ttb59/worktrees` of the repository. Ignored files named in `.worktreeinclude`
are copied along, and an executable `.ttb59/setup` runs first, with `TTB59_ROOT_PATH`,
`TTB59_WORKTREE_PATH`, `TTB59_WORKTREE_NAME` and `TTB59_PORT` set.
