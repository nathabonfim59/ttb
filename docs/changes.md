# Changes and history

Ctrl-Shift-G, or Ctrl-B `g`, shows what git says about the repository of the pane, in groups: conflicts, staged,
changed, and new files.

![The Changes page: one staged file, two changed ones and one that git does not know.](assets/manual/changes-light.webp "The Changes page. M is changed, ? is new to git.")

## From a change to a commit

1. Go to a file. Enter shows what changed in it.
2. `s` stages it, and `s` on a staged file takes that back. `a` stages everything.
3. `c` asks for a message and commits what is staged.
4. `p` pushes.

*Commit and Push…*, *Commit (Amend)…*, *Stash All*, *Pull*, *Switch Branch…* and *Create Branch…* are in Search
Everywhere. If git refuses something, its own words are in the status line.

With panes in several repositories, the first row switches between them.

`x` discards a change after you type yes.

`m` or a right click offers more: for a file in conflict, to take your side or theirs; for a group, to commit, stash or
discard all of it.

A branch nobody else has can be published, and a merge, rebase, cherry-pick or revert that stopped can go on or be
aborted.

## Read a diff

*Open All Changes*, on a group's menu and in Search Everywhere, shows everything in one diff, new files too. Files with
over 400 changed lines are folded, and at most 300 files are shown.

Enter on a line of a diff opens the file there, or unfolds it. Space folds and unfolds the file at the cursor, `z` all
of them. An open diff keeps up with the files.

*Toggle Unified and Split Diff* switches between two columns and one. A click on the `+5 −1` of a tab in the sidebar
opens the same diff.

## Many files

`/` shows only files with some text in their path, and `t` puts the files under their folders, where `s` on a folder
stages all of it.

## History

`h` on this page, or *Commit History* in Search Everywhere, shows the commits.

Enter shows a commit, `a` switches between all branches and this one, `/` filters by message. `m` offers a commit's
menu: check it out, branch from it, cherry-pick, revert, reset the branch to it, or copy its SHA. A hard reset asks
first, as it loses changes that aren't committed.

## When something is in the way

- *not in a git repository*: the folder of the pane isn't in one. `cd` into it, and the page follows.
- A push that asks for a password fails, since nobody could answer it there. Push once in the shell, or set up a key or
  a credential helper for git.
- `git` has to be installed on the machine where the shell is.
