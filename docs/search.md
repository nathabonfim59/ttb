# Find anything

ttb has one search for what you can do and where you can go, and others for text: in the scrollback, in files, and in
your history of commands.

| Look for | Press | In a terminal |
|---|---|---|
| an action, a tab, an agent's session, a machine | Ctrl-Shift-P | Ctrl-B Space |
| text in the scrollback of a pane | Ctrl-Shift-F | Ctrl-B `/` |
| text in the files of the project | *Right Panel: Search* | Ctrl-B `f` |
| a file by its name | Ctrl-Shift-E, then `/` | Ctrl-B `e`, then `/` |
| a command you ran before | Ctrl-R [at the prompt](prompt.md#search-the-history) | Ctrl-R |
| a setting | Ctrl-, and type | Ctrl-B `s` and type |

## Search Everywhere

Type any part of the words, in any order: *pane cl* finds *Close Pane*. Up and Down choose, Enter takes the marked row,
Esc closes it. Tab goes to the next page on top, which narrows the list to one kind:

- **Actions:** everything the program can do, with its keys.
- **Terminals:** the tabs of all workspaces, the workspaces, and rows that start an agent or another shell in a new tab.
- **Sessions:** what you talked about with coding agents before. Enter
  [goes on with one](agents.md#go-on-with-a-session).
- **Hosts:** saved machines and those of `~/.ssh/config`. `me@host` typed in full connects to a machine that isn't in
  the list.

![Search Everywhere with the word pane typed: actions, terminals and past agent sessions.](assets/manual/search-light.webp "Search Everywhere with “pane” typed. The pages on top narrow it to one kind.")

What you use most comes first in Search Everywhere. Ctrl-E on a workspace there offers to rename, stop or delete it, or
to open it in another window; on a past agent session, to fork it, copy its id, or take it out of the list.

Actions are found by their English names too, whatever language the interface has.

## In the scrollback

Ctrl-Shift-F opens a line to type in. Matches are marked as you type, beginning with the newest.

- Enter or Up goes to an older one, Down to a newer one. In the window F3 and Shift-F3 do that too.
- Tab tells capital letters from small ones, or stops doing so.
- `/err(or)?/`, between slashes, is a regular expression.
- Esc closes it.

It looks through what the pane still has. If something isn't found that was there, it scrolled out: raise
`scrollback_limit` for the next time.

## In files

Here the panel looks through the files.

Searches as you type, in the repositories of every pane, this one's first.

- Alt-C matches case, Alt-W whole words and Alt-R takes a regular expression, as does text between slashes, like
  `/fn \w+/`.
- A wrong expression is told below the field, in words. The same three switches are in the field of *Find in this File*.
- Down goes to the results, and Enter on a file folds it.
- Hidden files are searched when Files shows them.
- At most 2,000 matches are shown, and 100 for each file.

## Typing in fields

In every field, Ctrl and the arrows move by words, with Shift they select, Ctrl-Backspace and Ctrl-Delete take a word
away, Ctrl-A selects everything, Ctrl-C, Ctrl-X and Ctrl-V copy, cut and paste, Ctrl-Z takes back and Ctrl-Y does it
again.
