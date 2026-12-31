# The panel

The panel at the right shows what belongs to the pane in front: its processes, the files around it, and its repository.

| Page | Opens with | In a terminal |
|---|---|---|
| Info | *Right Panel: Info* | Ctrl-B `i` |
| [Files](files.md) | Ctrl-Shift-E | Ctrl-B `e` |
| [Search](search.md#in-files) | *Right Panel: Search* | Ctrl-B `f` |
| [Changes](changes.md) | Ctrl-Shift-G | Ctrl-B `g` |
| [Worktrees](worktrees.md#the-page-of-all-worktrees), while its module is on | *Right Panel: Worktrees* | |
| [GitHub](github.md) | *Right Panel: GitHub* | Ctrl-B `G` |

The same key again closes it. Ctrl-Shift-J only shows or hides the panel, on the page it had.

## Move around

In the window a strip of signs at the right edge has one for each page. The one shown is lit: a click on it hides the panel, a
click on another changes the page. *Changes* says how many files changed. Resting on a sign says its name and keys. Hidden,
the panel takes the strip with it, and the small sign at the end of the status bar brings both back.

Beside the name of the page stand the project or branch and what can be done there: for *Files* a new file, a new folder,
folding all folders and showing hidden files. In a terminal the pages are a row of words.

Tab moves between its pages, Enter opens a row, Escape goes back to the shell.

Up and Down choose a row, `r` reads most pages again, and a right click or `m` has what can be done with a row. Letters
such as `s` for *stage* only mean something while the panel has the keys. Escape gives them back to the shell and leaves
the panel open.

Drag its edge to change its width. When you see *the window is too narrow for the panel*, make the window wider or hide
the sidebar with Ctrl-Shift-B. Whether it is open, its page and its width are kept.

## Info

The shell, folder, branch, changes, processes and ports of the pane, with the processor and memory each process takes.

Enter copies a branch or host, opens the changes, or offers what can be done with the folder.

![The Info page with the pane, shell, folder, branch, changes, processes and ports.](assets/manual/info-light.webp "The Info page of a pane.")

- The process marked with `*` is the one in front, which gets your keys. The processor's share is that since the last
  look, of one core.
- When an agent runs there, its status is in the list. In a workspace on another machine, *Distance* is how long a
  message there and back takes.
- Ports that a program listens on are at the end. Enter opens one in the browser.

*Add a Port…* below the ports (or `+`) opens a form: one port is enough. In a pane on this machine it asks which saved
machine it is for. A right click on a port, or `m`, has a menu, which can save it to the machine.

[Ports](ports.md) has more on that.
