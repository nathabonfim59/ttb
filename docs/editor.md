# The editor

The editor is small and always there: enough to fix a line without leaving the window. If you would rather have your
own, ttb can show [your Neovim](neovim.md) in its place.

![A TypeScript file in the editor, with its name and buttons to save, find and replace on top.](assets/manual/editor-light.webp "A file in the editor, with a mark at each changed line.")

## The basics

A file opens in a small editor: Ctrl-S saves, Ctrl-Z and Ctrl-Y undo and redo, Ctrl-F finds, Alt-Z wraps long lines.
Shift with the arrows, a drag or a double click selects, with Ctrl by words, and Ctrl-A everything; Ctrl-C copies,
Ctrl-X cuts and typing replaces it. Hold the last of two or three clicks and drag, and it goes on by words or lines.

When another program changes the file it is read again; if you had typed something, you are told, and saving asks first.

If you press Escape with something unsaved, ttb says so and stays; Escape again throws it away. Everything below is also
in Search Everywhere by name, and the most used of it on a right click.

## Get around

The status bar says which function or type you are in, and the line and column, where a click asks for another. Go to File takes `name:12` and `name:12:5` too. Ctrl-G to a line or
`line:column`, Ctrl-T to a function, type or heading by name (found by how lines look, not by a language server; the
place shows while you choose), Ctrl-] to the matching bracket. F3 and Shift-F3 find the next and the previous.

In the window, Ctrl-+, Ctrl-\- and Ctrl-0 change the text of the editor alone while the cursor is in it, and Ctrl with
the wheel the one below the pointer, from 50 to 300 %. It is kept as `editor_zoom`.

## Change text

Ctrl-R replaces the next, all, or what is in the selection. Ctrl-/ comments lines, Alt-Up and Alt-Down move them,
Alt-Shift-Down doubles them, Ctrl-K deletes them, Tab and Shift-Tab indent them. Joining, sorting, upper and lower case
and removing spaces at line ends are in Search Everywhere.

Ctrl-D selects the word, then the same again with each press; Ctrl-Alt-Up and Ctrl-Alt-Down add a cursor above or below.
Typing, deleting and pasting happen at all of them. Escape leaves one.

## See what you changed

A mark beside the number is green for new lines, blue for changed ones and red where lines are gone, compared with what
is staged in git. F7 and Shift-F7 go from one to the next. A click on a mark shows what was there and can put it back.

The functions and classes that the first line is in stay at the top, at most three; a click on one goes there.
*Functions and classes stay at the top of a file* in the settings turns that off.

The bar at the right edge shows where in the file you are, and marks: what Find found in the middle, changes on its left,
problems on its right. In a terminal they are signs instead: `━` is found, `▎` new or changed, `▔` gone, `!` and `✗` a
problem. A click goes to the mark or the place there. Ctrl-F with nothing in it takes the marks of a search away.

## Two files side by side

Ctrl-\ shows the same file twice, side by side; open another file and each half has its own. F6, Shift-F6 or a click goes to the
other half, the wheel scrolls the one below the pointer, Escape closes the half you are in and leaves its file open.

## Language servers

They are a [module](settings.md#modules) that is off: some need a lot of memory. Turn on *Language servers* in the
settings, under *Modules*. Colours, search, Ctrl-T and the marks of changes don't need them.

When the one for a language is installed, it then starts with the first file of that language and ends a minute after the
last is closed. What is wrong is underlined, counted in the status bar, where a click lists it, and said beside the count on its line; *Problems* (F8
in the editor) lists it for all open files. Names are offered while you type and with Ctrl-Space: Up and Down choose,
Tab or Enter takes one, Escape puts them away. A call shows its arguments. F12 or a Ctrl-click goes to where something
is defined, Shift-F12 lists where it is used, F1 says what it is, F2 renames it in the whole project, Ctrl-. (or Alt-.)
offers remedies, Shift-Alt-F lays out the file. Alt-Left goes back to where you were and Alt-Right forward again. *Go to
Name in the Project…* is in Search Everywhere. This is for files of this computer. ttb looks for
these servers:

| Files | Server |
|---|---|
| Rust | `rust-analyzer` |
| TypeScript, JavaScript | `typescript-language-server`, or `tsc` from TypeScript 7 on |
| Python | `pyright-langserver`, or `pylsp` |
| Go | `gopls` |
| C, C++ | `clangd` |
| Blood | `blood` |

While the module is on, the settings have a page *Language servers*. It says for each language which server it has, whether
that runs and how much memory it takes with all it started, and has a switch. Pick a language to choose another server,
a command of your own or settings, which are sent to the server as they are, and to restart it, stop it or read its
log. *Add a Server…* is for a language that isn't in the list: a name, the file endings and the command. All of it is in
the [file of the settings](all-settings.md#language-servers) too. A command is only taken from there, never from the files
of a project.

*Version* is the server in your `PATH`, or an exact one that stays until you change it. ttb fetches one only when you
press *Install*, and asks for newer ones only when you press *Look for the Newest*. `rust-analyzer` and `clangd` come
from their makers' releases on GitHub, `pyright` and `typescript-language-server` with `npm`, and `gopls` with `go`, which
have to be installed for that. They are kept in `~/.local/state/ttb/language-servers`; *Remove* deletes one that isn't used.

If nothing happens, look at the status bar: *No language server for …* means the program isn't in the
`PATH` that ttb was started with. Install it, then open the file again. *Problems* counts only what is wrong in open
files.

## Encoding and line ends

UTF-8 with or without BOM, UTF-16, GB18030 (with it GBK and GB2312) and Windows-1252 are read and written back as they
were, and so are line ends; *Encoding…* and *Line Ends* change them. An `.editorconfig` sets the indent, spaces at line
ends and the last line end. *Save As…* (Alt-S) asks before it writes over a file.

## Hand it to an agent

A right click has the most used of these, *Show in Files*, and *Give to Agent*, which types `@file#L3-9` for the agent
in the tab.
