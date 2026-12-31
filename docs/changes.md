# Changes and history

Ctrl-Shift-G, or Ctrl-B `g`, shows what git says about the repository of the pane, in groups: conflicts, changed files
and new files. Above them is the message of the next commit.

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

*Toggle Unified and Split Diff* switches between two columns and one. Two need room for 100 characters; with less, there
is one until there is room again. A click on the `+5 −1` of a tab in the sidebar opens the same diff.

## Many files

`/` shows only files with some text in their path, and `t` puts the files under their folders, where the box of a
folder, or `s` on it, stages all of it.

## History

*History* below the changed files shows the last commits of this branch, and stays open or closed as you left it. What
is still to pull and to push comes first, with hollow dots. A click on a commit, or Enter, shows its files below it, and
a click on one of those shows what the commit changed in it. `o` shows all changes of a commit at once. In the window,
resting the pointer on a commit shows its whole message, who made it and how much it changed.

`h` on this page, or *Commit History* in Search Everywhere, shows the commits of all branches on a page of their own.
Beside the list, or below it where there is less room, stands what is known of the commit you are on: who made it and
when, its whole message, and its files. A click on a file opens its changes, and closing them leads back to the list.

| Key | |
|---|---|
| Up, Down, PageUp, PageDown, Home, End | go through the commits; older ones are read as you come near the end |
| Enter, double click | the changes of the commit |
| Tab, Right | to its files, where Enter opens one; Left or Esc goes back |
| `/` | search |
| `a` | all branches, or only this one |
| `b` | show or fold the merged branches |
| `m`, right click | the commit's menu: check it out, branch from it, cherry-pick, revert, reset the branch to it, copy its SHA |
| `y` | copy its SHA |
| Esc | clear the search, then close |

A hard reset asks first, as it loses changes that aren't committed.

A search looks through the messages of all commits, not only of those in the list, or finds a commit by its SHA. With a
word in front it looks elsewhere: `author:ada`, `file:cart` for commits that changed a file with that in its path, and
`code:total(` for commits that added or removed that text. Several words narrow it down, and quotes keep words together.

Branches whose pull request was squashed into the main branch are folded, although git itself doesn't count them as
merged: ttb compares what a branch changed with the commits on the main branch. The page says how many there are, and a
switch shows them; the details then say which commit has their changes. A branch that was changed while it was merged
stays in the list.

In a project with very many commits git can take seconds for a list, and the page says *Loading…* meanwhile. `git
commit-graph write --reachable`, once, makes that quick; it changes nothing about the commits.

*File History* in the menu of a file, in *Files*, in the changes, in a commit or at the top of an open file, shows only
the commits that changed that file, also from before it was renamed. Enter shows what a commit did to it, `o` all that
the commit changed.

## When something is in the way

- *not in a git repository*: the folder of the pane isn't in one. `cd` into it, and the page follows.
- A push that asks for a password fails, since nobody could answer it there. Push once in the shell, or set up a key or
  a credential helper for git.
- `git` has to be installed on the machine where the shell is.
