# Commit history

Ctrl-Shift-G, then `h`, or *Commit History* in Search Everywhere, shows the commits of all branches on a page of their
own. Every branch is an unbroken line, and the main branch keeps the first one. It works the same in a terminal.

![The history page: the lines of four branches with a commit in every row, and the author, message and files of one of them beside the list.](assets/manual/commits-light.webp "All branches of a project. The commit that is picked has its details at the right.")

## Below the changes

*History* below the changed files on the [Changes page](changes.md) shows the last commits of this branch, and stays
open or closed as you left it. What is still to pull and to push comes first, with hollow dots. A click on a commit, or
Enter, shows its files below it, and a click on one of those shows what the commit changed in it. `o` shows all changes
of a commit at once. In the window, resting the pointer on a commit shows its whole message, who made it and how much it
changed.

## The page of all commits

Beside the list, or below it where there is less room, stands what is known of the commit you are on: who made it and
when, its whole message, and its files. A click on a file opens its changes, and closing them leads back to the list.
Branches and tags have their names in small frames.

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

In a project with very many commits git can take seconds for a list, and the page says *Loading…* meanwhile.
`git commit-graph write --reachable`, once, makes that quick; it changes nothing about the commits.

## Search the commits

A search looks through the messages of all commits, not only of those in the list, or finds a commit by its SHA. With a
word in front it looks elsewhere:

| Search | Finds commits |
|---|---|
| `author:ada` | by somebody with that in their name |
| `file:cart` | that changed a file with that in its path |
| `code:total(` | that added or removed that text |

Several words narrow it down, and quotes keep words together.

## Merged branches

Branches whose pull request was squashed into the main branch are folded, although git itself doesn't count them as
merged: ttb compares what a branch changed with the commits on the main branch. The page says how many there are, and a
switch shows them; the details then say which commit has their changes. A branch that was changed while it was merged
stays in the list.

## The history of a file

*File History* in the menu of a file, in *Files*, in the changes, in a commit or at the top of an open file, shows only
the commits that changed that file, also from before it was renamed. Enter shows what a commit did to it, `o` all that
the commit changed.
