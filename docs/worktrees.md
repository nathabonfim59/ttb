# Worktrees

Two agents in one folder write over each other's work. With a git worktree, each task has its own folder and branch, and
its own tab. The repository stays one.

## In the window

**New Worktree Tab…** gives a task its own checkout and branch. The dialog suggests a free name, the branch to start
from and the program to open it with, and an agent can get its first task there. Tab goes to the next field, Left and
Right choose, Enter makes it.

![A form with the fields worktree name, new branch, base branch, open with, first task and setup command.](assets/manual/worktree-light.webp "New Worktree Tab…, with the name it suggests.")

- *Base Branch* is the main branch of the remote, or the one you are on when there is no remote.
- *New Branch* can stay empty: the branch then has the name of the worktree.
- *Open With* has the shell and the agents you have beside each other, those you start often first. Where there is no
  room for all, *More…* or Space opens a list of them.
- *First Task* works with Claude Code, Codex and Gemini. Other agents start without one.

A tab shows git at work; then the new tab opens and the task begins.

## The page of all worktrees

The module *Worktrees* is off at first: turn it on in *Settings*, *Modules*. When a repository has five worktrees or more,
ttb offers it once at the lower right. *Not Now* asks again when there are twice as many.

It adds a page to the [panel](panel.md), which says what goes on in every checkout of the repository, whoever made it.

![The page Worktrees, with groups for those in use, those that are finished and those that were removed.](assets/manual/worktrees-light.webp "In use, finished and removed.")

- **In use** are those with an open tab, with something that isn't committed, or with commits that the main branch doesn't
  have. Letters say which agents are in there, with a small number when there are several of a kind. Those that wait for
  you come first.
- **Finished** are those whose work is in the main branch, also when it was squashed, or that never had a commit. Nobody
  is in there and nothing would be lost. The sign of the page has their number.
- **Removed** are those of which ttb kept a copy. *Restore* brings one back in its folder, on its branch, with what wasn't
  committed.

| Key | |
|---|---|
| Enter, or a double click | the history of the worktree |
| Space, or a click | opens the row in place: its tabs, branch, pull request, changes and size |
| `g` | goes to its tab, or lists them when there are several |
| `d` | all it changed since it left the main branch |
| `n` | a new worktree tab |
| `x` | removes it |
| `c` | *Clean Up…* |
| `/` | only those with this in their name |
| `m`, or a right click | everything that can be done with it |

Several tabs can be in one worktree. An open row lists them, and a click goes to one. When two agents work there at once,
it says so, as they can write over each other.

*Bring Its Changes Here* in the menu puts the changes of a worktree into the main checkout without committing them. If they
don't fit, nothing is changed.

### Clean up

*Clean Up…* ticks those that are finished and says why and how large each is. The others are below them, with what would be
lost. *Undo* brings back what was just removed.

![The box Clean Up Worktrees, with the finished ones ticked.](assets/manual/worktrees-clean-light.webp "What goes, and what would be lost.")

Local branches that were merged go too, unless you untick that. Branches on GitHub are never touched, and nothing is removed
without being asked. Files that git ignores, such as `.env`, can't be brought back, so ttb asks first where there are any.
Folders that a build makes again, such as `node_modules`, don't count.

### In the history and the changes

![The history of one worktree, from what isn't committed down to where it began.](assets/manual/worktrees-history-light.webp "The history of one worktree.")

The [history](history.md) of one worktree has what isn't committed on top, then its commits, and where it left the main
branch and came back to it. The page of all commits has the names of the worktrees, and *Clean Up* where a finished one was
merged. *Changes* says when other worktrees have changes, and the menu of branches leads to the worktree that has one.

## On the command line

```sh
ttb worktree new fix-login --agent claude --task "Fix the login redirect"
ttb worktree ls
ttb worktree rm fix-login --close-panes
ttb worktree clean --dry-run
ttb worktree restore fix-login
```

`ls` says of each whether it is `merged`, has `changed` files, is `ahead` with commits, or is `empty`. `clean` removes those
that are finished; `--dry-run` only says which. One with ignored files stays, unless you add `--force`. On Windows a
worktree that another program has open stays too. This works without the module.

`--branch`, `--from` and `--setup` are the other fields of the dialog. `--no-setup` leaves out the script below.

## Get a checkout ready

A repository can bring a script that readies a new checkout, `.ttb/setup`. It runs only after you agreed to it, and
again after it changed. Without one, the dialog suggests a command that fits the lock file.

Worktrees are made in `.ttb/worktrees` of the repository. Ignored files named in `.worktreeinclude` are copied along,
and an executable `.ttb/setup` runs first, with `TTB_ROOT_PATH`, `TTB_WORKTREE_PATH`, `TTB_WORKTREE_NAME` and `TTB_PORT`
set.

`TTB_PORT` is the first of ten numbers that belong to this checkout, so that several dev servers can run at once:

```sh
#!/bin/sh
cp "$TTB_ROOT_PATH/.env" .env
echo "PORT=$TTB_PORT" >> .env
npm ci
```

## When the task is done

Commit in the worktree, then merge its branch as any other.

Closing the last tab in such a checkout offers to remove it. What wasn't committed is kept under `refs/ttb/trash/NAME`.

`ttb worktree rm` does the same, also for a worktree that ttb didn't make. It refuses when something isn't committed, unless you add `--force`, and keeps the
branch unless it was merged.

To look at what was kept, or to bring it back:

```sh
git show --stat refs/ttb/trash/fix-login
ttb worktree restore fix-login
```
