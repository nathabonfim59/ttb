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

**Fork Agent Session** opens a second agent that knows all the first one knows, in a new tab. *Fork Agent Session to the
Right* and its siblings put it beside the pane. That is good for a question on the side. It needs hooks, and an agent
that can fork; ttb says so when it can't.

If a session is missing from the list, its agent keeps them in a form that ttb doesn't read, or its folder is gone.
