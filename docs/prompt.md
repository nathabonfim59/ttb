# At the prompt

ttb helps with the line you type at the shell. It adds this to your shell when it starts it, and your own configuration
stays as it is.

## Edit the line

A click places the caret in the line you type. Select part of the line and type to replace it, or delete it with
Backspace or cut it with Ctrl-X. Ctrl-Z takes back the last change. This works in bash, zsh and fish, where ttb also
suggests the rest of the line instead of fish. If a prompt takes most of the row, what you type starts on the next one.

Shift-Enter or Alt-Enter starts another line instead of running the first (Alt-Enter in a terminal), and Enter runs them
all.

## Suggestions

In bash, zsh and PowerShell, a gray suggestion from your history follows what you type: Right takes it.

With something typed, Up or Ctrl-P goes through the commands that begin like it, and Down comes back to what you typed.
On an empty line they do what your shell does.

![A shell where git s is typed and the rest, tatus -s, stands behind it in gray.](assets/manual/suggest-light.webp "“git s” is typed, the rest is a suggestion. Right takes it.")

Commands that you ran in this folder come first, and those that failed are left out.

## Completion

Tab opens a menu of completions with descriptions under the word, and Ctrl-R searches the history.

![A list of git's commands that begin with ch, each with a description.](assets/manual/complete-light.webp "Tab after “git ch”.")

In the menu Tab and the arrows go from one to the next, Enter or a click takes the marked one, and typing narrows it;
while none is marked, Enter runs the line.

When there are more than it shows, *Search* on its lower edge, or Ctrl-F, opens them all in a large box that finds any
part of a name.

Tab also knows the values many flags take, and looks up names where the shell is: branches, `make` targets, `npm`
scripts, `cargo` packages, containers, units and `ssh` hosts.

## Search the history

Ctrl-R shows when a command last ran and, with `✗`, how it failed. What you ran often, lately or in this folder comes
first. Enter puts a command on the prompt; Alt-Enter, or Ctrl-Enter in the window, runs it. The history is your shell's
own file; when and how a command ended is kept beside it by ttb, which knows it only for commands run in ttb.

![The commands of the history, newest first. The first one ended with 2.](assets/manual/history-light.webp "Ctrl-R. “make lint” failed with exit code 2 just now.")

`per_pane_history` in the [settings](all-settings.md#terminal) gives each pane a history of its own, which goes back
into the shared one when the pane closes.

## If it isn't there

- *Suggestions and colors at the prompt*, *Completion menu on Tab* and *History search on Ctrl-R* in the settings,
  *Terminal*, switch each part on and off.
- The Info page of the panel says **Shell integration didn't start** when a start file of your shell replaces the shell
  or its prompt. Then ttb doesn't know where the line begins. Look for an `exec` of another shell there.
- With `args` in the `shell` setting, the shell starts exactly as written, without any of this.
- Over `ssh` it works too when ttb started the connection: see [the shell there](remote.md#the-shell-there).
