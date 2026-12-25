# Settings

*Settings…* (Ctrl-, in the window, Ctrl-B `s` in a terminal) changes most of these. In the window they are on pages at
the left: a click or Tab and Shift-Tab goes to another, and typing searches all of them. Settings that belong together
stand on a card. Where there are two or three choices, press the one you want, or Enter for the next; where there are
more, Enter opens a list of them and Esc goes back. They are kept in
`~/.config/ttb/config.json`; every key is optional, and edits apply
at once.

A dot marks what you changed. *Show Only What Was Changed* hides the rest, and Ctrl-E on a row resets it. Typing finds
settings by what they do or by their key, and keyboard shortcuts as well. *Font* lists the fonts of this machine that
suit a terminal; *Another Name…* takes any other.

![The settings: pages at the left, and the page Appearance with theme, language and font.](assets/manual/settings-light.webp "Ctrl-, opens the settings.")

![The settings with the word font typed: all that has to do with fonts, keyboard shortcuts too.](assets/manual/settings-typed-light.webp "Typing searches all pages.")

| Key | Default | |
|---|---|---|
| `theme_preset` | `"dark"` | a built-in theme, or the name of your own |
| `font_family`, `font_size` | automatic, `15` | the window's font; Ctrl-+ and Ctrl-\- change the size until Ctrl-0 or the window closes |
| `cursor_style` | `"block"` | or `bar`, `underline` |
| `gui_language` | `"en"` | also `zh-CN`, `ja-JP`, `ru-RU` and `pt-BR`; some longer messages and the command line stay English |
| `theme_follow_system` | `false` | in the window; uses `theme_preset_light` and `theme_preset_dark` |
| `show_tray_icon` | `true` | an icon that says when an agent needs you, also after the last window was closed |
| `ansi_colors` | | single colors over those of the theme: `{"color1": "#ff5555"}`, from `color0` to `color15` |
| `prompt_cursor_style` | `"follow"` | the cursor at the shell prompt: `block`, `bar`, `underline`, or as elsewhere |
| `shell` | your login shell | `{"program": "fish", "args": ["-l"]}`; with `args` it starts exactly as written, without the shell integration |
| `working_directory` | `{"strategy": "inherit"}` | where a new tab starts: `inherit`, `home`, or `custom` with a `path` |
| `env` | `{}` | extra environment for every pane |
| `focus_follows_mouse` | `false` | in the window |
| `mouse_reporting` | `true` | off: programs in a pane get neither clicks nor the wheel |
| `mouse_hide_while_typing` | `true` | in the window |
| `mouse_zoom_modifier` | `"none"` | the key that makes the wheel change the font size: `ctrl`, `alt`, or `platform` (Ctrl) |
| `smart_select` | `true` | a double click takes a whole address, path, or what is between two brackets or quotes |
| `word_separators` | brackets, quotes, space, tab, and `,` `:` `\|` `│` | where a word ends with `smart_select` off |
| `clipboard_trim_trailing_spaces` | `false` | on copy |
| `theme_legible_palette` | `true` | moves bright colors that would vanish in the background |
| `startup_mode` | `"normal"` | or `maximized`, `fullscreen` |
| `remember_window_size` | `true` | |
| `ssh_warn_on_close` | `false` | ask before closing a pane that is in `ssh` |
| `agent_commands` | `{}` | your own names for agents: `{"cc": "claude"}` |
| `cursor_blink` | `true` | unless the program in the pane says otherwise |
| `font_ligatures` | `false` | draw `->` or `!=` as one sign, with a font that has them |
| `font_thicken` | `false` | heavier strokes, for light text most of all |
| `font_features` | | OpenType features by their four letters, like `{"zero": 1, "ss01": true}`; naming any turns ligatures on, unless `calt`, `liga` and `clig` are named as `0` |
| `ui_style` | `"graphical"` | how the window shows what is around the terminals: `graphical` paints it with letters of the interface font, or `cells`, as in a terminal |
| `terminal_frame` | `true` | in the window: terminals and files lie on a sheet with round corners; off, they reach to what is beside them |
| `ui_font_family`, `ui_font_size` | your system's interface font, a little smaller than the terminals | the font of everything around the terminals; the size from 12 to 24. Open files keep `font_family`. Rows, buttons and gaps grow with the size |
| `font_family_bold`, `font_family_italic` | the family's own | |
| `font_fallbacks` | `[]` | fonts to try, in order, for characters the first one lacks; after them any installed font that has the character. Emoji are in color with the font your system uses for them, like Noto Color Emoji, or one named here |
| `line_height` | the font's own | times the font size, 0.5 to 4 |
| `window_opacity` | | 0.2 to 1; the theme decides when it is not set |
| `bell` | `"visual"` | or `none`, `audible`, `both` |
| `dim_inactive_panes` | `false` | |
| `sidebar_auto_grouping` | `true` | off: tabs that are in no pinned group make one flat list |
| `sidebar_agents_switch` | `true` | the Terminal / Agents switch under the sidebar |
| `tab_bar_position` | `"left"` | `top` puts the tabs in a strip on top, without the sidebar |
| `sidebar_collapsed`, `sidebar_columns` | `false`, `26` | |
| `right_panel_width`, `right_panel_visible`, `right_panel_tab` | `44`, `false`, `"info"` | the panel as it was left; the page is `info`, `files`, `search`, `changes` or `github` |
| `new_tab_position` | `"after-current"` | or `end` |
| `diff_view` | `"split"` | or `unified` |
| `document_layout`, `document_ratio` | `"dock"`, `0.5` | files beside the terminal, or `fill`; the share of the width, 0.2 to 0.8 |
| `files_show_hidden` | `false` | files whose names start with a dot, in Files and Search |
| `scm_tree_view` | `false` | changed files under their folders |
| `scm_graph_expanded` | `false` | the history below the changes |
| `copy_join_wrapped` | `false` | copying from Claude Code puts lines together that it broke at the edge |
| `custom_shells` | `[]` | more shells for Search Everywhere: `[{"name": "Nix", "command": "nix develop"}]`; those in `/etc/shells` are there already |
| `hidden_agent_sessions` | `[]` | ids of sessions taken out of the list |
| `restore_session` | `true` | bring tabs back when the server starts |
| `editor_lsp` | `true` | start installed language servers for files in the editor |
| `editor_neovim` | `false` | edit files with the Neovim installed here, 0.10 or newer, with its modes and your configuration; see [Neovim](using.md#neovim) |
| `editor_zoom` | `100` | size of the editor's text in percent of the terminal's, 50 to 300, in the window |
| `editor_git_gutter` | `true` | mark lines that differ from git |
| `install_cli_on_path` | `true` | programs in a pane find `ttb` by name; it goes last in `PATH`, so one you installed comes first |
| `editor_soft_wrap` | `false` | wrap long lines in the editor; Alt-Z switches it |
| `editor_markdown_preview` | `false` | open Markdown rendered |
| `confirm_close` | `"when-busy"` | or `never`, `always` |
| `copy_on_select` | `false` | copies when the button is let go; a program that has the mouse, such as Claude Code in full screen, copies for itself, and Shift marks past it |
| `window_backdrop` | `"auto"` | What shows through a window that isn't opaque, on Windows and macOS: `off` for just what is behind it; otherwise macOS blurs that, and Windows has `mica`, `mica-alt`, `acrylic` and `blur` |
| `macos_option_as_alt` | `false` | Option is Alt for programs on a Mac, instead of typing signs |
| `program_clipboard` | `true` | programs on this machine may put text (OSC 52) and pictures (OSC 5522) on the clipboard; for another machine see [there](remote.md#copying-from-there) |
| `mouse_scroll_multiplier` | `1` | |
| `smooth_scroll` | `true` | in the window: a turn of the wheel goes over a few moments |
| `prompt_editor` | `true` | suggestions and colors at the prompt |
| `per_pane_history` | `false` | bash, zsh and fish: each new pane begins with a copy of your history, and what is new in it goes back when the pane closes |
| `tab_completion`, `history_search` | `true` | the menus on Tab and Ctrl-R |
| `link_url` | `true` | Ctrl-click opens links |
| `link_file_open` | `"internal"` | what Ctrl-click opens a file with: `internal`, `system` or `command` |
| `link_file_command` | | for `command`, like `code --goto {path}:{line}:{column}`; what needs a line the link didn't have is left out |
| `verify_host_keys` | `true` | off: `ssh` accepts any key a machine shows |
| `ssh_loopback_forward` | `true` | forward ports of remote workspaces |
| `scrollback_limit` | `10000` | lines, for new panes |
| `notify_on_command_finish` | `"unfocused"` | or `never`, `always` |
| `notify_threshold_secs` | `10` | shorter commands stay quiet |
| `open_in_inbox` | `false` | start with the agent inbox |
| `restore_agent_sessions` | `true` | resume agents after a restart |
| `keybinding_preset` | `"default"` | `tmux` makes Ctrl-B a prefix in the window |
| `prefix` | `"ctrl-b"` | the prefix, Ctrl and a letter; in a terminal too |
| `tab_group_shortcuts` | `false` | Alt-1 to 9 count within the group in front, Alt-Shift-1 to 9 go to a group; the numbers show while Alt is held |
| `tab_group_activation` | `"recent"` | the tab a group shows then: the one used last, or `first` |
| `keybindings` | | see below |
| `agent_launch` | | the command that starts an agent, like `{"claude": "claude --model opus"}`. **Set Current Launch Args as Default** in a pane's menu takes it from the agent that runs there |

An action's keys in the window are a list, which replaces the usual ones; an empty one switches them off. A text
instead of a list adds keys to the usual ones. Keys to press one after the other have a space between them:

```json
{ "keybindings": { "NewTab": ["ctrl-shift-y"], "ScmSync": "ctrl-g s", "ToggleFullscreen": [] } }
```

## Your own theme

Put a file like this in `~/.config/ttb/themes/mine.yaml` and pick it with *Change Theme…*:

![The list of themes: Dark, Light, Harbor, Dracula, Nord, Gruvbox Dark and more.](assets/manual/themes-light.webp "Change Theme… lists the built-in ones, and yours with them.")

```yaml
name: "Mine"
background: "#101418"
foreground: "#d8dee9"
accent: "#88c0d0"
cursor: "#88c0d0"
ansi:
  normal: ["#2e3440", "#bf616a", "#a3be8c", "#ebcb8b", "#81a1c1", "#b48ead", "#88c0d0", "#e5e9f0"]
  bright: ["#4c566a", "#d08770", "#b5d19c", "#f0d99b", "#93b3d3", "#c6a0bf", "#9ad2e2", "#eceff4"]
```

These are optional:

```yaml
background: { top: "#0d1117", bottom: "#161b22" }   # or left and right
selection: "#264f78"
opacity: 0.95
background_image:
  path: "~/Pictures/wall.jpg"
  opacity: 0.25
```

*Edit Theme Colors…* changes a theme color by color and writes the file. It copies a built-in theme first.
An `.itermcolors` file in the folder is a theme too. Files that can't be used are at the end of the theme list, with
the reason. Gradients, pictures and the selection color show in the window, not in a terminal.

## Variables

| | |
|---|---|
| `TTB_CONFIG_DIR` | another folder for the settings |
| `TTB_SOCKET` | another server; its saved state goes beside the socket |
| `TTB_UPDATE_URL` | another place for releases, laid out like GitHub's API |
| `TTB_STATE` | another folder for layout and saved screens |
