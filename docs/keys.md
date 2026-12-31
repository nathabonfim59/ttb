# Keys

In a terminal, press **Ctrl-B**, let go, then the key. The window has shortcuts of its own; set *Keys* to `tmux` in the
settings to use Ctrl-B there too.

| | After Ctrl-B | In the window |
|---|---|---|
| Search Everywhere: every action, tab and host | `Space` | Ctrl-Shift-P |
| New tab, close pane | `c`, `x` | Ctrl-Shift-T, Ctrl-Shift-W |
| Reopen a closed tab | `T` | Alt-Shift-T |
| Next, previous tab | `n`, `p` | Ctrl-PageDown, Ctrl-PageUp |
| Recent tabs; in the window hold Ctrl to walk the list | | Ctrl-Tab, Ctrl-Shift-Tab |
| [Tab 1 to 9](tabs.md#go-to-a-tab-by-its-number) | `1` … `9` | Alt-1 … Alt-9 |
| Split right, down | `%`, `"` | Ctrl-Shift-D, Ctrl-Alt-Shift-D |
| Next, previous pane | `o`, `;` | Ctrl-Shift-], Ctrl-Shift-[ |
| Zoom a pane | `z` | Ctrl-Shift-Enter |
| Resize a pane | `H` `J` `K` `L`, or Ctrl and an arrow | |
| Switch workspace, also to [another machine](remote-workspaces.md#workspaces-over-there); Alt-1 to Alt-9 take one by its number | `w` | Ctrl-Shift-O |
| In that list: open the workspace picked in a new window | | Ctrl-Enter |
| Find in the scrollback | `/` | Ctrl-Shift-F |
| Panel: files, changes | `e`, `g` | Ctrl-Shift-E, Ctrl-Shift-G |
| Panel: info, search, GitHub | `i`, `f`, `G` | |
| Next agent that needs you | `a` | Ctrl-Shift-U |
| Agent inbox, agent board | `A`, `B` | Ctrl-Shift-Y, Ctrl-Alt-Shift-Y |
| [Write a longer message](agents.md#writing-a-longer-message) to the agent | `M` | Ctrl-Shift-I |
| Settings | `s` | Ctrl-, |
| Leave, shells keep running | `d` | Ctrl-Shift-Q |

A bare prefix reaches the program after a second in the window, and so does one with a key that means nothing here.

These are there too:

| | After Ctrl-B | In the window |
|---|---|---|
| Pane beside this one | an arrow | Alt and an arrow |
| Swap with the next, previous pane | `}`, `{` | |
| Move the split to a tab of its own | `!` | |
| Rename the tab, the workspace | `,`, `$` | |
| New workspace | | Ctrl-Shift-N |
| Show or hide the sidebar, the panel | `b`, none | Ctrl-Shift-B, Ctrl-Shift-J |
| Go between the open file and the terminal | `E` | Ctrl-Shift-. |
| Next, previous part of the window | F6, Shift-F6 | F6, Shift-F6 |
| Open files, problems | | Ctrl-Shift-A, Ctrl-Shift-M |
| Scroll back, forward | `[`, `]` | Shift-PageUp, Shift-PageDown |
| Clear the scrollback | | Ctrl-Shift-K |
| Connect an `ssh` tab again | | Ctrl-Shift-R |
| New agent tab | | Ctrl-Alt-Shift-A |
| Full screen | | F11 |
| Font size | | Ctrl-+, Ctrl-\-, Ctrl-0 |

F6 goes from the sidebar to the terminal, the open file, each of its halves, and the panel, past what is closed,
and a ring shows where the keys are. In the sidebar Up and Down pick a row, Enter opens it, Left and Right fold a group
and Escape goes back. A program that runs in a terminal gets F6 itself, as does Neovim; there, Ctrl-B F6 in a terminal
client, or another key for *Go to the Next Part*, does it. At a prompt that ttb doesn't know, F6 is the shell's too.

A row without a key can have one: see below. On a Mac the keys are [others](macos.md#keys).

## Change them

*Keyboard Shortcuts…* in Search Everywhere lists all of them and changes those of the window: Enter on one, then press
the new keys, up to four in a row. Esc keeps the old ones, Backspace takes them away. If something else has the keys, it
asks first. Ctrl-E on a row has the default again, and *Restore All Defaults…* is at the end of the list. An agent can
have one too, *Agent: claude* there or `"LaunchAgent:claude"` in `keybindings`.

![The list of actions, each with its keys or a dash.](assets/manual/keys-light.webp "Keyboard Shortcuts…: Enter on a row, then the new keys.")

The settings page *Shortcuts* has *Keys*, which is `tmux` for Ctrl-B in the window, and the prefix itself, such as
`ctrl-a`.

## In the file

An action's keys in the window are a list, which replaces the usual ones; an empty one switches them off. A text instead
of a list adds keys to the usual ones. Keys to press one after the other have a space between them:

```json
{ "keybindings": { "NewTab": ["ctrl-shift-y"], "ScmSync": "ctrl-g s", "ToggleFullscreen": [] } }
```

To learn the name of an action, change its keys once in *Keyboard Shortcuts…* and look into the file.

## Keys inside a page

- [The panel](panel.md#move-around), [changes](changes.md) and [GitHub](github.md) take single letters.
- [The editor](editor.md) has its own, and [Neovim](neovim.md) keeps its.
- [The inbox](inbox.md#keys) has a table.
- [Files on another machine](remote-files.md#files) and [ports](ports.md) too.

## A key does nothing

- The program in front may take it. A full-screen program gets Ctrl-V, for example.
- The desktop may take it before ttb hears of it. Look in its keyboard settings.
- In a terminal, only Ctrl-B and a key are sure to arrive; the shortcuts of the window belong to the window.
