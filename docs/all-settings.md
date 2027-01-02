# All settings

The keys of `config.json`, on the pages where [the settings](settings.md) have them. The rest of a row says what else it
can be.

## Appearance

| Key | Default | |
|---|---|---|
| `theme_preset` | `"dark"` | a built-in theme, or the name of your own |
| `theme_follow_system` | `false` | in the window; uses `theme_preset_light` and `theme_preset_dark` |
| `full_colors` | `true` | the 240 colors beyond the sixteen come from the theme too, and other terminals that ttb runs in get 24-bit color; `false` for the usual ones, and 256 there |
| `terminal_colors` | | for terminals that ttb runs in, by their name: `{"Apple_Terminal": "limited"}` or `"full"`; *Colors in This Terminal…* sets it |
| `theme_legible_palette` | `true` | makes text of programs clearer where it is too close to what is behind it |
| `ansi_colors` | | single colors over those of the theme: `{"color1": "#ff5555"}`, from `color0` to `color15` |
| `font_family`, `font_size` | automatic, `15` | the window's font; Ctrl-+ and Ctrl-\- change the size until Ctrl-0 or the window closes |
| `font_family_bold`, `font_family_italic` | the family's own | |
| `font_fallbacks` | `[]` | fonts to try, in order, for characters the first one lacks; after them any installed font that has the character. Emoji are in color with the font your system uses for them, like Noto Color Emoji, or one named here |
| `line_height` | the font's own | times the font size, 0.5 to 4 |
| `font_ligatures` | `false` | draw `->` or `!=` as one sign, with a font that has them |
| `font_thicken` | `false` | heavier strokes, for light text most of all |
| `font_features` | | OpenType features by their four letters, like `{"zero": 1, "ss01": true}`; naming any turns ligatures on, unless `calt`, `liga` and `clig` are named as `0` |
| `gui_language` | `"en"` | also `zh-CN`, `ja-JP`, `ru-RU` and `pt-BR`; some longer messages and the command line stay English |
| `ui_style` | `"graphical"` | how the window shows what is around the terminals: `graphical` paints it with letters of the interface font, or `cells`, as in a terminal |
| `terminal_frame` | `true` | in the window: terminals and files lie on a sheet with round corners; off, they reach to what is beside them |
| `ui_font_family`, `ui_font_size` | your system's interface font, a little smaller than the terminals | the font of everything around the terminals; the size from 12 to 24. Open files keep `font_family`. Rows, buttons and gaps grow with the size |
| `startup_mode` | `"normal"` | or `maximized`, `fullscreen` |
| `remember_window_size` | `true` | |
| `window_opacity` | | 0.2 to 1; the theme decides when it is not set |
| `window_backdrop` | `"auto"` | What shows through a window that isn't opaque, on Windows and macOS: `off` for just what is behind it; otherwise macOS blurs that, and Windows has `mica`, `mica-alt`, `acrylic` and `blur` |

## Terminal

| Key | Default | |
|---|---|---|
| `cursor_style` | `"block"` | or `bar`, `underline` |
| `prompt_cursor_style` | `"follow"` | the cursor at the shell prompt: `block`, `bar`, `underline`, or as elsewhere |
| `cursor_blink` | `true` | unless the program in the pane says otherwise |
| `prompt_editor` | `true` | suggestions and colors at the prompt |
| `tab_completion`, `history_search` | `true` | the menus on Tab and Ctrl-R |
| `per_pane_history` | `false` | bash, zsh and fish: each new pane begins with a copy of your history, and what is new in it goes back when the pane closes |
| `copy_on_select` | `false` | copies when the button is let go; a program that has the mouse, such as Claude Code in full screen, copies for itself, and Shift marks past it |
| `smart_select` | `true` | a double click takes a whole address, path, or what is between two brackets or quotes |
| `word_separators` | brackets, quotes, space, tab, and `,` `:` `\|` `│` | where a word ends with `smart_select` off |
| `copy_join_wrapped` | `false` | copying from Claude Code puts lines together that it broke at the edge |
| `clipboard_trim_trailing_spaces` | `false` | on copy |
| `program_clipboard` | `true` | programs on this machine may put text (OSC 52) and pictures (OSC 5522) on the clipboard; for another machine see [there](remote-files.md#copying-from-there) |
| `smooth_scroll` | `true` | in the window: a turn of the wheel goes over a few moments |
| `mouse_scroll_multiplier` | `1` | |
| `mouse_reporting` | `true` | off: programs in a pane get neither clicks nor the wheel |
| `mouse_hide_while_typing` | `true` | in the window |
| `mouse_zoom_modifier` | `"none"` | the key that makes the wheel change the font size: `ctrl`, `alt`, or `platform` (Ctrl) |
| `link_url` | `true` | Ctrl-click opens links |
| `link_file_open` | `"internal"` | what Ctrl-click opens a file with: `internal`, `system` or `command` |
| `link_file_command` | | for `command`, like `code --goto {path}:{line}:{column}`; what needs a line the link didn't have is left out |
| `scrollback_limit` | `10000` | lines, for new panes |
| `install_cli_on_path` | `true` | programs in a pane find `ttb` by name; it goes last in `PATH`, so one you installed comes first |
| `macos_option_as_alt` | `false` | Option is Alt for programs on a Mac, instead of typing signs |

What starts in a new pane is only in the file:

| Key | Default | |
|---|---|---|
| `shell` | your login shell | `{"program": "fish", "args": ["-l"]}`; with `args` it starts exactly as written, without the shell integration |
| `working_directory` | `{"strategy": "inherit"}` | where a new tab starts: `inherit`, `home`, or `custom` with a `path` |
| `env` | `{}` | extra environment for every pane |
| `custom_shells` | `[]` | more shells for Search Everywhere: `[{"name": "Nix", "command": "nix develop"}]`; those in `/etc/shells` are there already |

## Tabs and panes

| Key | Default | |
|---|---|---|
| `tab_bar_position` | `"left"` | `top` puts the tabs in a strip on top, without the sidebar |
| `new_tab_position` | `"after-current"` | or `end` |
| `new_tab_group_folder` | `true` | a tab opened from one in a group starts in the folder of the last tab of that group, whatever `working_directory` says |
| `sidebar_auto_grouping` | `true` | off: tabs that are in no pinned group make one flat list |
| `tab_group_activation` | `"recent"` | the tab a group shows then: the one used last, or `first` |
| `restore_session` | `true` | bring tabs back when the server starts |
| `restore_programs` | `true` | start programs again that say how, by the [Program Resume Protocol](overview.md#programs-that-come-back); for root only when this is set to `true` in the file |
| `confirm_close` | `"when-busy"` | or `never`, `always` |
| `dim_inactive_panes` | `false` | |
| `focus_follows_mouse` | `false` | in the window |
| `sidebar_collapsed`, `sidebar_columns` | `false`, `26` | |
| `right_panel_width`, `right_panel_visible`, `right_panel_tab` | `44`, `false`, `"info"` | the panel as it was left; the page is `info`, `files`, `search`, `changes` or `github` |
| `files_show_hidden` | `false` | files whose names start with a dot, in Files and Search |
| `files_follow_open` | `true` | Files opens the folders above the file in front and shows it |
| `files_drag_downloads` | `false` | files of another machine are downloaded as soon as they are dragged, so that other programs can take them |
| `files_join_folders` | `true` | folders that hold only one folder share a row, such as `src/checkout` |
| `files_sticky_folders` | `true` | folders that the first row is in stay at the top of *Files* while it scrolls, at most five |

## Agents

| Key | Default | |
|---|---|---|
| `sidebar_agents_switch` | `true` | the Terminal / Agents switch under the sidebar |
| `sidebar_group_colors` | `true` | the color of the `◆` of pinned groups; the colors are kept while it is off |
| `sidebar_group_mark` | `"square"` | or `bar`, `fill`, `underline`: how the color of a pinned group shows on the row with its name. In a terminal without true colors `fill` is the square |
| `open_in_inbox` | `false` | start with the agent inbox |
| `restore_agent_sessions` | `true` | resume agents after a restart |
| `agent_launch` | | the command that starts an agent, like `{"claude": "claude --model opus"}`. **Set Current Launch Args as Default** in a pane's menu takes it from the agent that runs there |
| `agent_commands` | `{}` | your own names for agents: `{"cc": "claude"}` |
| `hidden_agent_sessions` | `[]` | ids of sessions taken out of the list |

## Editor

| Key | Default | |
|---|---|---|
| `document_layout`, `document_ratio` | `"dock"`, `0.5` | files beside the terminal, or `fill`; the share of the width, 0.2 to 0.8 |
| `editor_zoom` | `100` | size of the editor's text in percent of the terminal's, 50 to 300, in the window |
| `editor_soft_wrap` | `false` | wrap long lines in the editor; Alt-Z switches it |
| `editor_markdown_preview` | `false` | open Markdown rendered |
| `editor_previews` | `true` | one click in the tree or a search only previews a file: the next one takes its place, until two clicks, a change or *Keep Open* keep it |
| `editor_git_gutter` | `true` | mark lines that differ from git |
| `editor_sticky_names` | `true` | functions and classes that the first line is in stay at the top of a file, at most three |
| `editor_neovim` | `false` | edit files with the Neovim installed here, 0.10 or newer, with its modes and your configuration; see [Neovim](neovim.md) |
| `diff_view` | `"split"` | or `ribbons`, `unified` |
| `scm_tree_view` | `false` | changed files under their folders |
| `scm_graph_expanded` | `false` | the history below the changes |

## Notifications

| Key | Default | |
|---|---|---|
| `bell` | `"visual"` | or `none`, `audible`, `both` |
| `notify_on_command_finish` | `"unfocused"` | or `never`, `always` |
| `notify_threshold_secs` | `10` | shorter commands stay quiet |
| `show_tray_icon` | `true` | an icon that says when an agent needs you, also after the last window was closed |

## Remote machines

| Key | Default | |
|---|---|---|
| `verify_host_keys` | `true` | off: `ssh` accepts any key a machine shows |
| `ssh_warn_on_close` | `false` | ask before closing a pane that is in `ssh` |
| `ssh_loopback_forward` | `true` | forward ports of remote workspaces |
| `remote_images` | `false` | programs behind `ssh` and in remote workspaces may [show pictures](agents.md#pictures-an-agent-shows) too; this counts from the next start of the program |

## Shortcuts

| Key | Default | |
|---|---|---|
| `keybinding_preset` | `"default"` | `tmux` makes Ctrl-B a prefix in the window |
| `prefix` | `"ctrl-b"` | the prefix, Ctrl and a letter; in a terminal too |
| `tab_group_shortcuts` | `false` | Alt-1 to 9 count within the group in front, Alt-Shift-1 to 9 go to a group; the numbers show while Alt is held |
| `keybindings` | | see [Keys](keys.md#in-the-file) |

## Updates

| Setting | |
|---|---|
| `check_for_updates` | `false` never looks by itself |
| `auto_download_updates` | `false` only tells you, for metered connections |
| `update_channel` | `stable`, or `nightly` for builds of the latest code when there are any. They are not tested like a release |
| `http_proxy` | like `http://127.0.0.1:7890` or `socks5://127.0.0.1:1080`, for updates and the GitHub page. Without it the proxy that macOS or Windows is set to is taken, then `HTTPS_PROXY` and `ALL_PROXY`. Programs in the panes go by their own environment |

## Modules

| Key | Default | |
|---|---|---|
| `module_github` | `true` | the [GitHub](github.md) tab in the panel |
| `module_worktrees` | `false` | the [Worktrees](worktrees.md#the-page-of-all-worktrees) page in the panel |
| `worktrees_hint` | | `false` never offers that module; ttb writes here how many worktrees a repository had at *Not Now* |
| `module_tailscale` | `false` | [phones](phone.md#with-tailscale) and [machines](remote.md#machines-in-your-tailscale-network) in your Tailscale network |
| `module_lsp` | `false` | [language servers](editor.md#language-servers) for files in the editor. Its old name, `editor_lsp`, counts while this one isn't there |

## Language servers

`language_servers` has an entry for each language that isn't as usual, under `rust`, `typescript`, `python`, `go`, `cpp`, `blood`:

```json
{
  "module_lsp": true,
  "language_servers": {
    "rust": { "settings": { "cargo": { "features": "all" } } },
    "python": { "server": "pylsp" },
    "go": { "on": false },
    "zig": { "command": "zls", "files": ["zig", "zon"] }
  }
}
```

| Key | Default | |
|---|---|---|
| `server` | `""` | which one, where there are several; without it the first that is installed |
| `version` | `"installed"` | the one in your `PATH`, or an exact version like `2026-12-21`, which [the page](editor.md#language-servers) installs |
| `command` | `""` | a command with its arguments instead of the usual one; no shell reads it |
| `settings` | `{}` | sent to the server when it starts and when it asks for them |
| `on` | `true` | `false` leaves this language without a server |

Any other name is a server of your own. It needs `command` and `files`, the endings of its files, and is asked before
those that ttb knows.

## Variables

| | |
|---|---|
| `TTB_CONFIG_DIR` | another folder for the settings |
| `TTB_SOCKET` | another server; its saved state goes beside the socket |
| `TTB_UPDATE_URL` | another place for releases, laid out like GitHub's API |
| `TTB_STATE` | another folder for layout and saved screens |
