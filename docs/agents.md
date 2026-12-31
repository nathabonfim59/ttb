# Agents

A coding agent such as Claude Code or Codex runs in a pane like any other program. ttb recognizes it, shows how it is
doing, tells you when it needs you, and brings its session back after a restart.

## Start one

Type its name at a prompt, as always. Or:

- **New Agent Tab**, Ctrl-Alt-Shift-A, starts the one you used last in a new tab.
- *Agent: claude* and the like in Search Everywhere start a certain one. Those that are installed are listed.
- **New Worktree Tab…** starts one in [a checkout of its own](worktrees.md).

To start it with options every time, set `agent_launch`, or run it once with them and choose *Set Current Launch Args as
Default* on a right click in its pane.

## See how they are doing

`ttb agents` lists running agents, and the sidebar marks the ones that work, wait for you or are done. The window also
has a tray icon that turns amber when an agent waits. Its menu lists the agents, and a click shows one. On GNOME the
tray needs the AppIndicator extension.

An agent is *working*, *waiting* for an answer from you, *done* with its turn, or *idle*. **Agents** at the bottom of
the sidebar lists only the agents, and Ctrl-Shift-U goes to the next one that needs you. [Inbox and board](inbox.md) is
for more than a few.

A notification comes when an agent waits or is done while the window isn't in front. *Notify when a command or agent
finishes* in the settings, *Notifications*, makes that always or never.

Without [hooks](hooks.md) this is read from the screen, which is a guess. For Claude Code and most others, installing
them takes one command.

## Writing a longer message

Ctrl-Shift-I, or Ctrl-B `M`, opens a box to write to the agent in front. Enter sends it; Ctrl-J, Alt-Enter or
Shift-Enter begins a new line. `@` names a file of the project and `/` at the start a command: the agent's own, and
those in the project's and your folders for commands and skills. Files dropped on the window come in as their paths, and
pasted pictures as the path of a PNG. Undo, words and selecting work as in the editor. Esc puts the box away and keeps
the text for that pane. When the agent asks something, the box does that by itself, so your keys reach the question.

![The box for a message to claude, with a file of the project offered below the text.](assets/manual/message-light.webp "After an @ it offers files of the project.")

*Send Selection to Agent*, also on a right click, pastes what you marked in any pane of the tab to the agent of that
tab. *Send Git Diff for Review* pastes the changes of the repository. *Give to Agent* on a right click in Files types the
path of a file or folder there, not what is in it.

## Pictures and files

In the window, pasting a picture into an agent's pane saves it to a temporary folder and gives the agent its path.
Bitmaps and TIFFs, which is what copied screens often are, become PNGs. Files dropped on a pane give their paths too.
When the pane is in ssh or its workspace is on another machine, all of it is copied to that machine first, folders and large files too, and so are files whose
paths you paste. They go to a new folder in `~/.cache/ttb/pasted` there that only you can read; ttb removes those that
are older than a week when it copies again.

## Pictures an agent shows

Claude Code shows small versions of the pictures it reads and gets, in its full-screen view, and a click makes them
larger. It does so only in terminals it knows by name, so ttb answers with a name it knows and its own after that. This
needs Claude Code 2.1.353 or newer; one that was already running has to be started again. In a terminal instead of the
window, ttb draws pictures as colored blocks.

![An agent in a terminal has read checkout.png and shows the picture below that line, then goes on with its answer.](assets/manual/agent-picture-light.webp "The picture stands where the agent read it.")

Over a network this is off: one picture takes many times what text does, and is sent again when its size changes.
*Pictures from other machines* on the *Remote machines* page of the settings turns it on, for programs behind `ssh` and
in [workspaces on another machine](remote-workspaces.md#workspaces-over-there). The agent asks once, when it starts, so start it
again after changing this. One that was started on the machine itself keeps its pictures when you look at it from
elsewhere.

In `tmux`, Claude Code needs `allow-passthrough` and `focus-events` to be on. To have no pictures at all, set
`CLAUDE_CODE_IMAGE_THUMBNAILS=0`.

## Go on with a session

Search Everywhere lists past sessions with their agent, age, branch and folder, and Enter goes on with one. It reads
what these agents keep themselves: Claude Code, Codex, Gemini, Qwen, Qoder, CodeBuddy, Droid, Copilot, Kimi, Pi, Oh My
Pi, Cursor (those of the folder you are in) and OpenCode.

Reading was tried with files that the real Pi and OpenCode wrote; Gemini, Copilot and Kimi follow descriptions of their
files, and the rest is partly from memory: one that has its sessions in another form shows none.

For every other agent with hooks, sessions show once it reported them to ttb. Agents that reported a session go on with
it after a restart of the server or the computer.

After a restart of the server, an agent that said which session it is starts again by itself; *Resume agents after a
restart* switches that off.

If a session is missing from the list, its agent keeps them in a form that ttb doesn't read, or its folder is gone.

## Fork a session

A fork is a second agent that knows all the first one knows and goes its own way from there. That is good for a question
on the side, or to try another solution, while the first conversation stays as it is.

Right-click the agent's tab and choose **Fork Agent Session**. The fork opens in a new tab after that one.

![The menu of the tab Currency column, whose agent waits for an answer, with Fork Agent Session picked.](assets/manual/fork-menu-light.webp "The menu of a tab with an agent in it.")

- A right click in the agent's pane offers the same, and *Fork Agent Session to the Right* or *Below* to have both in
  view. Search Everywhere has *to the Left* and *Above* too.
- To fork a past session, press Ctrl-E on it in [Search Everywhere](search.md) and choose *Fork*.

![Two agents side by side with the same beginning. The left one waits for an answer, the right one was asked something else.](assets/manual/fork-light.webp "Forked to the right: the first agent still waits, the second one answers a question on the side.")

While the agent is in the middle of a turn, ttb asks first, as the fork has only what came before that turn. Both agents
work in the same folder; for changes that shouldn't meet, give one [a checkout of its own](worktrees.md).

Forking needs [hooks](hooks.md), by which the agent says which session it is, and an agent that can do it: Claude Code, Codex, Grok, OpenCode, Pi, Oh My Pi, Qoder or
Trae. With others ttb says that it can't.
