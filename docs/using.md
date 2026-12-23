# Using ttb59

`ttb59` opens the workspace in this terminal, `ttb59 window` in a window of its own. A server in the
background owns the shells: closing either leaves them running.

A **workspace** has **tabs**, a tab has one or more **panes**, and each pane is a shell.

## Keys

In a terminal, press **Ctrl-B**, let go, then the key. The window has shortcuts of its own; set *Keys* to
`tmux` in the settings to use Ctrl-B there too.

| | After Ctrl-B | In the window |
|---|---|---|
| Search Everywhere: every action, tab and host | `Space` | Ctrl-Shift-P |
| New tab, close pane | `c`, `x` | Ctrl-Shift-T, Ctrl-Shift-W |
| Reopen a closed tab | `T` | Alt-Shift-T |
| Next, previous tab | `n`, `p` | Ctrl-PageDown, Ctrl-PageUp |
| Tab 1 to 9 | `1` … `9` | |
| Split right, down | `%`, `"` | Ctrl-Shift-D, Ctrl-Alt-Shift-D |
| Next, previous pane | `o`, `;` | Ctrl-Shift-], Ctrl-Shift-[ |
| Zoom a pane | `z` | Ctrl-Shift-Enter |
| Resize a pane | `H` `J` `K` `L` | |
| Switch workspace | `w` | Ctrl-Shift-O |
| Find in the scrollback | `/` | Ctrl-Shift-F |
| Panel: files, changes | `e`, `g` | Ctrl-Shift-E, Ctrl-Shift-G |
| Panel: info, search, GitHub | `i`, `f`, `G` | |
| Next agent that needs you | `a` | Ctrl-Shift-U |
| Settings | `s` | Ctrl-, |
| Leave, shells keep running | `d` | Ctrl-Shift-Q |

*Keyboard Shortcuts…* in Search Everywhere lists all of them and changes those of the window.

## At the prompt

In bash and zsh, a gray suggestion from your history follows what you type: Right takes it. Tab offers
completions with descriptions and Ctrl-R searches the history. Each can be switched off in the settings.

## The panel

Tab moves between its pages, Enter opens a row, Escape goes back to the shell.

- **Files:** `.` shows hidden files. A file opens in a small editor: Ctrl-S saves, Ctrl-Z and Ctrl-Y undo and
  redo, Ctrl-F finds, Ctrl-O renders markdown.
  Ctrl-O on any other file shows its bytes, as files that aren't text always are. Type over the digits, or
  press Tab to type over the text beside them. There, Ctrl-F takes text, `x1f 8b` for bytes and `@1f0` for an
  offset.
- **Search:** type and press Enter. Text between slashes, like `/fn \w+/`, is a regular expression.
- **Changes:** `s` stages or unstages, `a` stages everything, `c` commits, `p` pushes, `h` shows the history.
  `x` discards a change after you type yes.
- **GitHub:** issues and pull requests of the repository, through your `gh` login.

When the pane is in `ssh`, Files shows [the other machine](remote.md#files).
