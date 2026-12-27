# GitHub

*Right Panel: GitHub*, or Ctrl-B `G`, lists the issues and pull requests of the repository without a browser.

![The GitHub page with a list of open issues and their labels.](assets/manual/github-light.webp "The issues of the repository, newest activity first.")

Not using GitHub? Turn it off under [Modules](settings.md#modules) in the settings, and its page is gone.

## Find your way

Issues and pull requests of the repository, newest activity first, 50 at a time with *Load More*.

- `i` and `p` switch between them, `o` between open and closed, `f` or the sign on the right shows both filters, `l` shows only one label, `u` picks the remote (a fork
  starts with `upstream`), `d` shows a pull request's whole diff, `b` opens the row in the browser and `r` reads again.
- `/` or the field on top searches them: the titles, and with *Look in* the texts and comments too.
- A right click, or `m`, has what can be done with a row: open it in the browser, copy its link, comment, or send it to
  an agent.

## Read one

Enter opens a row as a page with its comments; `n` goes to the next one, and *Comment*, *Agent* and *More* are at its
top right. A pull request then lists its files below it, and Enter on one opens its patch.

![The page of an issue with its description and two comments.](assets/manual/issue-light.webp "The page of an issue. Comment, Agent and More are at its top right.")

Pull requests that build on each other stand together, joined by a line, and that of the branch checked out here is on
top as well.

Below each open one is how it is doing: `✓5` checks passed, `✗1/5` failed, `●3/5` passed and the rest still going,
whether it is approved or changes are wanted, and conflicts.

This is read every 20 seconds and takes a login. The page has every check, who reviewed it and whether it can be merged.

## Comment, or give it to an agent

`c` writes a comment, which needs a login that may do so; Ctrl-S sends it, and one that is put away is kept while ttb is
open.

`a` sends it to the agent in front, or lets you choose one; you see the message before it goes. For a pull request the
agent can be asked to check it out as well, and `w` starts work on an issue in a worktree of its own.

The agent has to run in a pane of the workspace. If you see *no agent runs in this workspace*, start one first, or press
`w`.

## Sign in

The login is `GH_TOKEN`, `GITHUB_TOKEN` or that of the GitHub CLI; public repositories work without one, 60 requests an
hour. ttb asks from your computer, also for a far workspace, and only while the page is open.

The simplest way is the [GitHub CLI](https://cli.github.com). Run this once in a shell:

```sh
gh auth login
```

With several accounts in the GitHub CLI, one that can see the repository is found and kept for its owner.

## What it can't do

It needs `curl`. GitHub Enterprise isn't supported.

What couldn't be loaded says why, with *Retry* below it.
