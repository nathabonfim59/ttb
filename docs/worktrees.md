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

## On the command line

```sh
ttb worktree new fix-login --agent claude --task "Fix the login redirect"
ttb worktree ls
ttb worktree rm fix-login --close-panes
```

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

`ttb worktree rm` does the same. It refuses when something isn't committed, unless you add `--force`, and keeps the
branch unless it was merged.

To look at what was kept, or to bring it back:

```sh
git show --stat refs/ttb/trash/fix-login
git branch fix-login-again refs/ttb/trash/fix-login
```
