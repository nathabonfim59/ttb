# First steps

This page goes from a fresh install to a workspace you can leave and come back to. The keys are those of the window on
Linux and Windows. On a Mac, take Cmd for Ctrl-Shift, or look at [its table](macos.md#keys).

## 1. Open it

Go to a project and open the window:

```sh
cd ~/code/shop
ttb window
```

The first time, this makes a workspace named `main` with a shell in that folder. Without a desktop, or if you like your
terminal, `ttb` alone shows the same in the terminal you are in. There, every shortcut is **Ctrl-B**, let go, and then a
key.

## 2. Tabs and splits

| | In the window | In a terminal |
|---|---|---|
| New tab | Ctrl-Shift-T | Ctrl-B `c` |
| Split to the right, or below | Ctrl-Shift-D, Ctrl-Alt-Shift-D | Ctrl-B `%`, `"` |
| Go to the pane beside this one | Alt and an arrow | Ctrl-B and an arrow |
| Let one pane fill the tab, and back | Ctrl-Shift-Enter | Ctrl-B `z` |
| Close the pane | Ctrl-Shift-W | Ctrl-B `x` |

Start something that keeps running in one of them, such as `npm run dev` or `top`. If you close a pane where a program
still runs, ttb names the program and asks first.

## 3. Close it and come back

Press Ctrl-Shift-Q (Ctrl-B `d` in a terminal). The window is gone, your program isn't:

```sh
ttb ls            # the workspaces, with their tabs and panes
ttb window        # back where you were
```

Closing the window by its frame does the same, but leaves an icon in the tray, if your desktop has one. To really end
everything, use *Quit and Stop Server…* in Search Everywhere or `ttb server stop`.

## 4. Find anything

Ctrl-Shift-P (Ctrl-B and Space) opens **Search Everywhere**. Type a part of what you want: an action such as *split*, a
tab, an agent's session, or a machine. Each action shows its keys, so this is also the way to learn them.
[More about searching](search.md).

## 5. Look at the files

Ctrl-Shift-E opens [the panel](panel.md) with the files of the project, Ctrl-Shift-G with what changed in git. Enter
opens a file in the editor, Ctrl-S saves it, and Escape goes back to the shell.

## 6. Make it yours

Ctrl-, opens the [settings](settings.md). Theme, font and language are on the first page, and a change shows at once.

## Where to go next

- You work with Claude Code, Codex or another agent: [Agents](agents.md), then [status and hooks](hooks.md).
- You work on servers: [Connect with SSH](remote.md), then [workspaces over there](remote-workspaces.md).
- You know tmux: [Keys](keys.md) has the table, and *Keys* set to `tmux` makes Ctrl-B work in the window too.
- Something is odd: [When it doesn't work](problems.md).
