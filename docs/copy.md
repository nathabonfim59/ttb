# Copy, paste and links

## Copy and paste

Ctrl-Shift-C copies and Ctrl-Shift-V pastes. Ctrl-V pastes too, except in programs that take the whole screen, which get
the key; `{"keybindings": {"AlternatePaste": ""}}` gives it to the shell as well.

In a terminal, its own keys paste, and *Copy* on a right click or in Search Everywhere copies. ttb hands the text to the
terminal with OSC 52, which some terminals only take when their settings allow it.

- Drag to select. A double click takes a word, and with it a whole address, path, or what is between brackets or quotes.
  Hold the last click and drag, and it goes on by words, or by lines after three clicks.
- When a program such as `htop` has the mouse, hold Shift to select anyway.
- Pulling past the edge of the pane scrolls it.
- *Copy on select* in the settings copies as soon as you let go of the button.

With `copy_join_wrapped`, copying from Claude Code puts paragraphs together that it broke at the edge of the pane, and
Ctrl-Alt-C copies them as shown.

## Copies made by programs

A program on this computer may put text and pictures on the clipboard, as in other terminals. *Programs may copy* in the
settings turns that off. A program on another machine [has to be allowed first](remote-files.md#copying-from-there).

## See what an agent made

A coding agent ends with a path: the screenshot it took, the report or the page it wrote. Hold Ctrl and click that path,
and the file opens beside the terminal: a picture as a picture, code in the editor, a folder in *Files*. Ctrl-O renders
[Markdown and diagrams](files.md#markdown-and-diagrams).

![An agent has written the path of a screenshot in its terminal at the left. The picture is open beside it, with Download in its title.](assets/manual/made-wide-light.webp "Ctrl-click on the path, and the screenshot is there. Download is in its title.")

It works the same in `ssh` and in a [remote workspace](remote-workspaces.md): the file comes from the machine that the
agent runs on. *Download* in the title puts it into `~/Downloads` of this computer, and never replaces a file there. A
right click on a picture has *Copy the Picture* too.

## Addresses and paths

In the window, a path or address that leads somewhere gets faint dots below it when the pointer rests on it. Hold Ctrl
to see it underlined, and click to open it. A path that a program broke over several lines opens too, if the joined path
exists. `file:12:5` opens at that line and column. In `S=/tmp/a.txt; go` the path opens.
A folder opens in *Files*, also when it is outside the workspace.

A path is counted from the folder of the pane and from the top of its repository. Agents often work elsewhere, so one
with a folder in it that is in neither is looked for: in the folders above, then inside the folder and the repository,
then in the folders beside the repository. Where it was found is remembered for the pane. In WSL, `/mnt/c/…` and `C:\…`
are taken for the same place.

A right click on a path or address has *Open*, *Open with Default App*, *Show in File Manager* and *Copy Path*, or *Open
Link* and *Copy Link*.

*Ctrl-click opens files with* in the settings, *Terminal*, chooses between the editor of ttb, the system's program, and
a command of yours, such as `code --goto {path}:{line}:{column}`.

If a path doesn't open, no file by that name was found from the folders above. Go to the folder with `cd`, or have the
program print the whole path.

Underlines are drawn as programs ask for them: double, curly, dotted or dashed, and in a color of their own.
