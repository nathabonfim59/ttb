# Files over SSH

The Files page of the panel works on another machine too, over your own `ssh`. Nothing has to be installed there.

## Files

In a pane that is in `ssh`, the Files page of the panel (Ctrl-Shift-E, or Ctrl-B `e`) shows the other machine. Enter
opens a folder, or a file up to 4 MB in the editor; Ctrl-S saves it back.

| Key | |
|---|---|
| `d` / `u` | download to `~/Downloads` / upload |
| `t` | transfers: how far each is, and Enter to cancel one |
| `m`, `o`, `x` | rename, change permissions, delete after you press *Delete* |
| `n`, `N` | new file, new folder |
| `y`, `Y` | copy the path, or `host:path` |
| `g`, `~` | the folder the shell is in, the home folder |
| `.`, `r` | hidden files, read again |
| `,` or a right click | all of this as a menu |

Tab completes files and folders there, when the shell says which folder it is in.

Transfers go on in the background, also when you close the window. An upload gets its name only once it is complete, and
a download never replaces a file.

If a transfer fails, the list of transfers says why. *this pane's connection can't be shared* means that Files can't
sign in by itself there: use a key or an agent, or open the machine from Search Everywhere.

In a remote workspace, where Files shows the other machine anyway, `d` downloads a file or folder and `Y` copies
`host:path`.

Tabs opened from Search Everywhere share their connection, so a password is asked once. For an `ssh` you typed yourself,
Files needs a key or an agent. Deleting a folder deletes everything in it, except what its links lead to.

## Drop and paste

Files dropped or pasted into a pane that is in `ssh` are copied to that machine, and their paths are typed there.
So are files dropped on a pane of a remote workspace. A row dragged from Files to the terminal types its path.
[Agents](agents.md#pictures-and-files) says where they go.

## Copying from there

When a program on another machine wants to put text (OSC 52, OSC 5522) or a PNG, JPEG, GIF or WebP picture (OSC 5522) of
up to 16 MiB on the clipboard here, a notice in the lower right corner says which machine it is and what it would copy.
*Allow in This Tab* copies it, and what comes from there later, until the window closes. The arrow beside it has more:

- *Allow Once* copies only this.
- *Always Allow on This Machine* is kept, also for a machine that wasn't saved, which it then is.
- *Don't Ask Again in This Tab* refuses without asking.

![A notice in the lower right corner: devbox wants to copy to your clipboard, with the first line of the text and the buttons Allow in This Tab, an arrow and Not Now.](assets/manual/asking-light.webp "A program on devbox wants to copy two lines.")

The notice takes no keys and goes away after 20 seconds. In a terminal without a mouse, *Answer a Request to Copy…* in
Search Everywhere opens the same choices. To take an answer back, set *Its Programs May Copy Here* where you edit the
machine, or use the command:

```sh
ttb machine clipboard devbox off
```

Without your answer nothing is copied, because anything that prints to the terminal could then replace what you copied.
The program hears `DONE`, `EPERM` when it isn't allowed yet, also while the notice asks, `EINVAL` when the data isn't
what it says, and `ENOSYS` when nobody shows the pane, or for a picture in a terminal instead of a window.
[copier.py](https://github.com/nathabonfim59/ttb/blob/main/scripts/copier.py) is a small program that does this. What is
on the clipboard here can't be read from there.
