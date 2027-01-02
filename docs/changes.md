# Changes

Ctrl-Shift-G, or Ctrl-B `g`, shows what git says about the repository of the pane, in groups: conflicts, changed files
and new files. Above them is the message of the next commit. The commits are on [a page of their own](history.md).

![The Changes page: the message, the button and the changed files with their boxes.](assets/manual/changes-light.webp "The Changes page. M is changed, ? is new to git.")

## From a change to a commit

1. Click a file, or go to it and press Enter, to see what changed in it. With a diff open, the arrows show that of the
   next file.
2. Tick the files that belong to the commit, with a click on their box or `s`. The box of a folder or a heading stands
   for all files below it, and `a` stages everything.
3. `c` or a click goes to the message. Enter makes a new line, and Escape goes back to the files.
4. Ctrl-Enter (Cmd-Enter on macOS) or the button commits what is ticked. In a terminal it is Ctrl-S.
5. `p` pushes.

A box with a dash means that only a part of the file is staged: some of its changes, or it was changed again after it was
staged. A click stages the rest, and another one takes all of it back.

The button says how many files go into the commit. When it can't be pressed, resting the pointer on it says why. Nothing
is staged that you didn't tick. The arrow beside it, or `C`, has the other ways: *Commit and Push…*, *Commit and Sync…*,
*Commit All…* and *Commit (Amend)…*, which brings back the last message to be changed.

Each repository keeps its own message while ttb runs, also when you go elsewhere or the commit fails. It goes away only
when git has made the commit. What git or a hook said is below the button; a click on it, or `w`, shows all of it.

The same, and *Stash All*, *Pull*, *Switch Branch…* and *Create Branch…* are in Search
Everywhere. If git refuses something, its own words are in the status line.

With panes in several repositories, the first row switches between them. A click on the branch beside the title changes
the branch.

`x` discards a change after you press *Discard*.

`m` or a right click offers more: for a file in conflict, to take your side or theirs; for a group, to commit, stash or
discard all of it.

A branch nobody else has can be published, and a merge, rebase, cherry-pick or revert that stopped can go on or be
aborted.

## Read a diff

*Open All Changes*, on a group's menu and in Search Everywhere, shows everything in one diff, new files too. Files with
over 400 changed lines are folded, and at most 300 files are shown.

Each file has a header with its name, its folder and how many lines came and went. Below it are the line numbers of both
sides, `+` or `-`, and the code. The words that changed in a line stand out. Lines that didn't change are folded to three
around each change: a click or Enter on *5 unchanged lines* opens them. What you copy is the code, without numbers and
signs.

| Key | |
|---|---|
| `n`, `p` | next and previous change, as F7 and Shift-F7 |
| `s` | stages the change at the cursor, or takes that back; on a header, the whole file |
| `x` | discards it, after you press *Discard* |
| Enter | opens the file at that line, or what is folded |
| Space, `z` | folds or unfolds the file at the cursor, or all files |
| Tab | goes to the other column |

The change at the cursor or under the pointer has buttons for the same. The diff of a commit or a pull request can only
be read. An open diff keeps up with the files.

A click on the `+5 −1` of a tab in the sidebar opens the same diff.

### Side by side, with ribbons, or in one column

Ctrl-O, or *Change Diff View* in Search Everywhere, goes from one look to the next:

- **Side by side** has the old and the new text in two columns with the same rows. Where one side has more lines, the other
  has a gap.
- **Ribbons** leaves both sides as they are, without gaps. Ribbons between them show what became of what: green is new, red
  is gone, blue was changed. Where a side has nothing for it, a line shows the place.
- **One column** has the old lines above the new ones.

![A diff with ribbons: new lines at the right, lines that are gone at the left, and changed ones on both sides, each joined to its place on the other side.](assets/manual/ribbons-light.webp "Ribbons. The new function at the right goes between lines 7 and 8 at the left.")

With ribbons both sides scroll together. One stands still while the other passes lines that it doesn't have. `n` and `p`
bring a change to the same height on both sides, and go to the old text for lines that are gone. In a terminal the ribbons
are drawn with characters:

![The same diff in a terminal, with ribbons in small steps.](assets/manual/ribbons-terminal-light.webp "The same in a terminal.")

Two columns, with ribbons or without, need room for 100 characters; with less, there is one until there is room again. What
a diff opens with is *Diffs* in the settings, or `diff_view`.

## Many files

`/` shows only files with some text in their path, and `t` puts the files under their folders, where the box of a
folder, or `s` on it, stages all of it.

## When something is in the way

- *not in a git repository*: the folder of the pane isn't in one. `cd` into it, and the page follows.
- A push that asks for a password fails, since nobody could answer it there. Push once in the shell, or set up a key or
  a credential helper for git.
- `git` has to be installed on the machine where the shell is.
