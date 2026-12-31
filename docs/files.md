# Files

Ctrl-Shift-E, or Ctrl-B `e`, shows the files of the repository, or of the folder when it isn't in one.

When the pane is in `ssh`, Files shows [the other machine](remote-files.md).

## Find and open

- Enter opens a file, or folds a folder open and shut.
- `.` shows hidden files, `/` goes to a file by name. Names have the color of what git says, with its letter on the right;
  a dot marks a folder with changes in it.
- `m` or a right click offers new files and folders, renaming, deleting and copying the path.
- Ctrl-C copies the file or folder that is picked, Ctrl-X cuts it and Ctrl-V pastes it, with Cmd on a Mac; the menu has
  them too, and *Duplicate*. On a folder it is pasted into it, on a file beside that. Where the name is taken a copy
  becomes `name copy.md`, then `name copy 2.md`. In a remote workspace all of it happens on that machine. Escape forgets what was cut. After Ctrl-C the path can be pasted into a
  terminal.
- *Go to File* lists names first, each with its folder, and those used lately at the top. Enter opens one and Alt-Enter
  opens it beside the file in front; `name:12` goes to a line.
- A new name is typed in its row. Below it stands why a name can't be used, Escape leaves everything as it was, and
  nothing that is there is ever replaced.
- Folders that hold only one folder share a row, such as `src/checkout`; what you do there is done to the last of them.
- The tree shows where the file in front is, unless you work in the tree.
- The folders that the first row is in stay at the top while the list scrolls. A click on one goes to it.

The last three can be turned off in the settings, under *Sidebar and panel*.

Each tab has its own open files, which come back after a restart, and fills or docks them by itself (*Document: Fill
Window or Dock*).

A tab keeps the files you open; their names are at the top, `●` marks unsaved ones. Click one, or use Alt-PageUp and
Alt-PageDown. Escape closes the one in front; the `×` of a tab or the middle mouse button closes any. One
with unsaved changes asks first.

One click in the tree or a result of a search only previews a file: its name is slanted, and the next one takes its
place. Two clicks, a change, or *Keep Open* on a right click keep it, and so does Enter in the tree. `editor_previews`
turns this off. Drag a name to put it elsewhere in the row; Escape stops that. The arrow at the end of the row (`▾` in a
terminal) lists all open files.

**Download** puts the file into `~/Downloads` of this computer, also from another machine. A right click on a name has
*Show in Files*, which opens the tree with the file picked, whatever project it is in, *Copy Path* and more.

The letters are those of `git status`: `M` is changed, `A` is staged as new, `?` is new to git, `!` is in conflict.

## Beside the terminal, or instead of it

A file opens beside the terminals. Ctrl-Shift-Enter in it, or *Document: Fill Window or Dock*, lets it fill the room and
docks it again. Ctrl-Shift-. goes between the file and the shell. *Document: Third Width*, *Half Width* and *Two-Thirds
Width* set its share, or drag its edge.

*Open files* in the settings, *Editor*, chooses how the next one opens.

## Drop and drag

Drop files from another program on a terminal to type their paths, or on a folder of the Files tab to copy them there; a
name that is taken asks first. A folder dropped on the sidebar becomes a pinned group. In the window, a file or folder
of the Files tab can be dragged out to another program. In a far workspace files dropped on a folder
are copied to that machine, up to 12 MB.

Dragging a file of another machine doesn't download it; right click and *Download* does. With `files_drag_downloads`,
*Drag remote files to other programs* in the settings, each one up to 12 MB is fetched as soon as it is dragged, and
other programs can take it.

Drag a file or folder from the Files tab onto a folder there to copy it. An edge goes around the folder that would get
it, with all it shows; without one, letting go does nothing.

Drag a file or folder from the Files tab to a terminal to type its path there. The path is the one on the machine the
file is on, and nothing is copied. If the terminal is in `ssh` and Files shows the workspace's own files, the file is
copied to that machine first.

Files dropped on a terminal of a far workspace are copied to its machine first, whatever their size.
[Agents](agents.md#pictures-and-files) says where they go.

## Markdown and diagrams

Ctrl-O renders Markdown and Mermaid files, and goes back.

Mermaid diagrams inside Markdown are drawn: flowcharts, sequences, states, classes, entities, pies, Gantt charts, mind
maps and timelines. Other kinds stay code.

`d` or a double click shows a diagram by itself: `+`, `-` or Ctrl and the wheel change its size in the window, the
arrows, the wheel or a drag move it, `0` or a double click fits it, and Escape goes back.

A picture on a line of its own is shown there too; in issues and pull requests only when GitHub hosts it, so nobody else
learns that you read them.

## Pictures

Pictures (PNG, JPEG, GIF, WebP, BMP, ICO, SVG) open as pictures, whatever they are called, in a terminal as colored
blocks. Ctrl and the wheel, or `+` and `-`, look closer; the wheel, a drag or the arrows move around. `0` fits the
picture and `1` shows it at its own size, as do the words in the title and a double click.

*Save to Downloads* and *Copy the Picture* (in the window) are in the right-click menu.

## Any file as bytes

Ctrl-O on any other file shows its bytes, as files that aren't text always are. Type over the digits, or press Tab to
type over the text beside them.

There, Ctrl-F takes text, `x1f 8b` for bytes and `@1f0` for an offset. The last row says what the bytes at the cursor
are as numbers.

Files of up to 4 GiB open this way, a part at a time, and saving writes only the bytes you changed; on another machine
reached with ssh alone the limit is 16 MB.
