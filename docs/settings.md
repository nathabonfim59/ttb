# Settings

*Settings…* (Ctrl-, in the window, Ctrl-B `s` in a terminal) changes most of these. They are kept in
`~/.config/ttb59/config.json`; every key is optional, and edits apply
at once.

| Key | Default | |
|---|---|---|
| `theme_preset` | `"dark"` | a built-in theme, or the name of your own |
| `font_family`, `font_size` | automatic, `15` | the window's font |
| `cursor_style` | `"block"` | or `bar`, `underline` |
| `cursor_blink` | `true` | unless the program in the pane says otherwise |
| `line_height` | the font's own | times the font size, 0.5 to 4 |
| `window_opacity` | `1` | 0.2 to 1 |
| `bell` | `"visual"` | or `none`, `audible`, `both` |
| `dim_inactive_panes` | `false` | |
| `sidebar_auto_grouping` | `true` | off: tabs that are in no pinned group make one flat list |
| `sidebar_agents_switch` | `true` | the Terminal / Agents switch under the sidebar |
| `sidebar_collapsed`, `sidebar_columns` | `false`, `26` | |
| `new_tab_position` | `"after-current"` | or `end` |
| `diff_view` | `"split"` | or `unified` |
| `document_layout`, `document_ratio` | `"dock"`, `0.5` | files beside the terminal, or `fill` |
| `confirm_close` | `"when-busy"` | or `never`, `always` |
| `copy_on_select` | `false` | |
| `mouse_scroll_multiplier` | `1` | |
| `prompt_editor` | `true` | suggestions and colors at the prompt |
| `tab_completion`, `history_search` | `true` | the menus on Tab and Ctrl-R |
| `link_url` | `true` | Ctrl-click opens links |
| `ssh_loopback_forward` | `true` | forward ports of remote workspaces |
| `scrollback_limit` | `10000` | lines, for new panes |
| `notify_on_command_finish` | `"unfocused"` | or `never`, `always` |
| `notify_threshold_secs` | `10` | shorter commands stay quiet |
| `restore_agent_sessions` | `true` | resume agents after a restart |
| `keybinding_preset` | `"default"` | `tmux` makes Ctrl-B a prefix in the window |
| `keybindings` | | see below |
| `agent_launch` | | the command that starts an agent, like `{"claude": "claude --model opus"}` |

An action's keys in the window are a list; an empty one switches them off:

```json
{ "keybindings": { "NewTab": ["ctrl-shift-y"], "ToggleFullscreen": [] } }
```

## Your own theme

Put a file like this in `~/.config/ttb59/themes/mine.yaml` and pick it with *Change Theme…*:

```yaml
name: "Mine"
background: "#101418"
foreground: "#d8dee9"
accent: "#88c0d0"
cursor: "#88c0d0"
normal: ["#2e3440", "#bf616a", "#a3be8c", "#ebcb8b", "#81a1c1", "#b48ead", "#88c0d0", "#e5e9f0"]
bright: ["#4c566a", "#d08770", "#b5d19c", "#f0d99b", "#93b3d3", "#c6a0bf", "#9ad2e2", "#eceff4"]
```

## Variables

| | |
|---|---|
| `TTB59_CONFIG_DIR` | another folder for the settings |
| `TTB59_SOCKET` | another server; its saved state goes beside the socket |
| `TTB59_STATE` | another folder for layout and saved screens |
