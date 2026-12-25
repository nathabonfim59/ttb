# 设置
{: #settings}

“设置…”（窗口中按 Ctrl-,，终端中按 Ctrl-B `s`）可以更改其中大部分。在窗口里，设置分成多页，列在左侧：单击或按 Tab 和 Shift-Tab 切换页面，直接输入则搜索所有页面。相关的设置放在同一张卡片上。只有两三个选项时，单击想要的那个，或按 Enter 切换到下一个；选项更多时，按 Enter 打开列表，按 Esc 返回。设置保存在 `~/.config/ttb/config.json` 中；每个键都可以省略，修改立即生效。

圆点标出你更改过的设置。“只显示已更改的”隐藏其余设置，在某一行按 Ctrl-E 可重置它。输入文字可以按作用或按键名查找设置，也能找到键盘快捷键。“字体”列出这台机器上适合终端的字体；“其他名称…”可以填写任意字体。

![设置：左侧是各个页面，当前是“外观”页，有主题、语言和字体。](../assets/manual/settings-light.webp "按 Ctrl-, 打开设置。")

![设置中输入了 font：列出所有与字体有关的内容，包括键盘快捷键。](../assets/manual/settings-typed-light.webp "输入文字会搜索所有页面。")

| 键 | 默认值 | |
|---|---|---|
| `theme_preset` | `"dark"` | 内置主题，或你自己的主题的名称 |
| `font_family`、`font_size` | 自动、`15` | 窗口的字体；Ctrl-+ 和 Ctrl-\- 更改字号，直到按 Ctrl-0 或关闭窗口 |
| `cursor_style` | `"block"` | 或 `bar`、`underline` |
| `gui_language` | `"en"` | 还有 `zh-CN`、`ja-JP`、`ru-RU` 和 `pt-BR`；一些较长的消息和命令行仍是英文 |
| `theme_follow_system` | `false` | 用于窗口；使用 `theme_preset_light` 和 `theme_preset_dark` |
| `show_tray_icon` | `true` | 智能体需要你时会提示的图标，最后一个窗口关闭后仍然保留 |
| `ansi_colors` | | 覆盖主题中的个别颜色：`{"color1": "#ff5555"}`，从 `color0` 到 `color15` |
| `prompt_cursor_style` | `"follow"` | shell 提示符处的光标：`block`、`bar`、`underline`，或与别处相同 |
| `shell` | 你的登录 shell | `{"program": "fish", "args": ["-l"]}`；有 `args` 时完全按所写的启动，不带 shell 集成 |
| `working_directory` | `{"strategy": "inherit"}` | 新标签页从哪里开始：`inherit`、`home`，或带 `path` 的 `custom` |
| `env` | `{}` | 每个窗格的额外环境变量 |
| `focus_follows_mouse` | `false` | 用于窗口 |
| `mouse_reporting` | `true` | 关闭后，窗格里的程序收不到单击和滚轮 |
| `mouse_hide_while_typing` | `true` | 用于窗口 |
| `mouse_zoom_modifier` | `"none"` | 配合滚轮更改字号的键：`ctrl`、`alt` 或 `platform`（Ctrl） |
| `smart_select` | `true` | 双击选中整个网址、路径，或一对括号、引号之间的内容 |
| `word_separators` | 括号、引号、空格、制表符，以及 `,` `:` `\|` `│` | `smart_select` 关闭时，单词在哪里结束 |
| `clipboard_trim_trailing_spaces` | `false` | 复制时生效 |
| `theme_legible_palette` | `true` | 调整会与背景混在一起的亮色 |
| `startup_mode` | `"normal"` | 或 `maximized`、`fullscreen` |
| `remember_window_size` | `true` | |
| `ssh_warn_on_close` | `false` | 关闭处于 `ssh` 中的窗格前询问 |
| `agent_commands` | `{}` | 你自己给智能体起的名称：`{"cc": "claude"}` |
| `cursor_blink` | `true` | 除非窗格里的程序另有要求 |
| `font_ligatures` | `false` | 把 `->` 或 `!=` 画成一个符号，需要字体支持 |
| `font_thicken` | `false` | 加粗笔画，对浅色文字最明显 |
| `font_features` | | 用四个字母表示的 OpenType 特性，如 `{"zero": 1, "ss01": true}`；写了任何一项都会开启连字，除非把 `calt`、`liga` 和 `clig` 设为 `0` |
| `ui_style` | `"graphical"` | 窗口如何显示终端周围的内容：`graphical` 用界面字体绘制，`cells` 则像在终端里一样 |
| `terminal_frame` | `true` | 用于窗口：终端和文件位于一块圆角区域上；关闭后，它们一直延伸到旁边的内容 |
| `ui_font_family`、`ui_font_size` | 系统的界面字体，比终端略小 | 终端周围所有内容的字体；字号从 12 到 24。打开的文件仍用 `font_family`。行、按钮和间距随字号变大 |
| `font_family_bold`、`font_family_italic` | 该字体族自带的 | |
| `font_fallbacks` | `[]` | 第一个字体缺少某个字符时依次尝试的字体；之后再用任何含有该字符的已安装字体。表情符号是彩色的，使用系统的表情符号字体（如 Noto Color Emoji）或这里指定的字体 |
| `line_height` | 字体自带的 | 字号的倍数，0.5 到 4 |
| `window_opacity` | | 0.2 到 1；未设置时由主题决定 |
| `bell` | `"visual"` | 或 `none`、`audible`、`both` |
| `dim_inactive_panes` | `false` | |
| `sidebar_auto_grouping` | `true` | 关闭后，不在固定分组中的标签页排成一个不分组的列表 |
| `sidebar_agents_switch` | `true` | 侧边栏下方的“终端”/“智能体”切换 |
| `tab_bar_position` | `"left"` | `top` 把标签页放在顶部一行，不显示侧边栏 |
| `sidebar_collapsed`、`sidebar_columns` | `false`、`26` | |
| `right_panel_width`、`right_panel_visible`、`right_panel_tab` | `44`、`false`、`"info"` | 面板上次离开时的状态；页面是 `info`、`files`、`search`、`changes` 或 `github` |
| `new_tab_position` | `"after-current"` | 或 `end` |
| `diff_view` | `"split"` | 或 `unified` |
| `document_layout`、`document_ratio` | `"dock"`、`0.5` | 文件在终端旁边，或用 `fill` 铺满；所占宽度的比例，0.2 到 0.8 |
| `files_show_hidden` | `false` | 在“文件”和“搜索”中包含名称以点开头的文件 |
| `scm_tree_view` | `false` | 把更改的文件放在各自的文件夹下 |
| `scm_graph_expanded` | `false` | 更改下方的历史 |
| `copy_join_wrapped` | `false` | 从 Claude Code 复制时，把它在边缘处折断的行接起来 |
| `custom_shells` | `[]` | 在“全局搜索”中增加 shell：`[{"name": "Nix", "command": "nix develop"}]`；`/etc/shells` 中的已经在列 |
| `hidden_agent_sessions` | `[]` | 从列表中移除的会话的 ID |
| `restore_session` | `true` | 服务器启动时恢复标签页 |
| `editor_lsp` | `true` | 为编辑器中的文件启动已安装的语言服务器 |
| `editor_neovim` | `false` | 用本机安装的 Neovim（0.10 或更高版本）编辑文件，带有它的模式和你的配置；见 [Neovim](using.md#neovim) |
| `editor_zoom` | `100` | 用于窗口：编辑器文字的大小，以终端字号的百分比表示，50 到 300 |
| `editor_git_gutter` | `true` | 标记与 git 中不同的行 |
| `install_cli_on_path` | `true` | 窗格里的程序可以直接用名称找到 `ttb`；它排在 `PATH` 末尾，所以你自己安装的优先 |
| `editor_soft_wrap` | `false` | 编辑器中长行换行；Alt-Z 切换 |
| `editor_markdown_preview` | `false` | 以渲染方式打开 Markdown |
| `confirm_close` | `"when-busy"` | 或 `never`、`always` |
| `copy_on_select` | `false` | |
| `window_backdrop` | `"auto"` | 在 Windows 和 macOS 上，不完全不透明的窗口透出什么：`off` 只透出背后的内容；其他情况下，macOS 会将其模糊，Windows 则有 `mica`、`mica-alt`、`acrylic` 和 `blur` |
| `macos_option_as_alt` | `false` | 在 Mac 上，Option 对程序来说是 Alt，而不是用来输入符号 |
| `program_clipboard` | `false` | 允许这台机器上的程序把文本（OSC 52）和图片（OSC 5522）写入剪贴板；其他机器见[那一节](remote.md#copying-from-there) |
| `mouse_scroll_multiplier` | `1` | |
| `smooth_scroll` | `true` | 用于窗口：滚轮每次转动都平滑过渡 |
| `prompt_editor` | `true` | 提示符处的建议与着色 |
| `per_pane_history` | `false` | bash、zsh 和 fish：每个新窗格以你的历史记录的副本开始，关闭时把新增的内容写回去 |
| `tab_completion`、`history_search` | `true` | Tab 和 Ctrl-R 的菜单 |
| `link_url` | `true` | 按住 Ctrl 单击打开链接 |
| `link_file_open` | `"internal"` | 按住 Ctrl 单击时用什么打开文件：`internal`、`system` 或 `command` |
| `link_file_command` | | 用于 `command`，如 `code --goto {path}:{line}:{column}`；链接里没有行号时，需要行号的部分会省略 |
| `verify_host_keys` | `true` | 关闭后，`ssh` 接受机器出示的任何密钥 |
| `ssh_loopback_forward` | `true` | 转发远程工作区的端口 |
| `scrollback_limit` | `10000` | 行数，用于新窗格 |
| `notify_on_command_finish` | `"unfocused"` | 或 `never`、`always` |
| `notify_threshold_secs` | `10` | 更短的命令不提醒 |
| `open_in_inbox` | `false` | 启动时打开智能体收件箱 |
| `restore_agent_sessions` | `true` | 重启后恢复智能体 |
| `keybinding_preset` | `"default"` | `tmux` 让 Ctrl-B 成为窗口中的前缀键 |
| `prefix` | `"ctrl-b"` | 前缀键，Ctrl 加一个字母；在终端里也有效 |
| `tab_group_shortcuts` | `false` | Alt-1 到 9 在当前分组内计数，Alt-Shift-1 到 9 转到某个分组；按住 Alt 时显示编号 |
| `tab_group_activation` | `"recent"` | 转到分组时显示的标签页：上次使用的，或 `first` 表示第一个 |
| `keybindings` | | 见下文 |
| `agent_launch` | | 启动智能体的命令，如 `{"claude": "claude --model opus"}`。窗格菜单中的**将当前启动参数设为默认**会采用正在那里运行的智能体的参数 |

一个操作在窗口中的按键是一个列表，它会替换默认按键；空列表则停用按键。如果写的是文本而不是列表，就在默认按键之外再增加。需要依次按下的键用空格隔开：

```json
{ "keybindings": { "NewTab": ["ctrl-shift-y"], "ScmSync": "ctrl-g s", "ToggleFullscreen": [] } }
```

## 你自己的主题
{: #your-own-theme}

把这样的文件放到 `~/.config/ttb/themes/mine.yaml`，再用“更换主题…”选择它：

![主题列表：Dark、Light、Harbor、Dracula、Nord、Gruvbox Dark 等。](../assets/manual/themes-light.webp "“更换主题…”列出内置主题，你自己的也在其中。")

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

以下是可选的：

```yaml
background: { top: "#0d1117", bottom: "#161b22" }   # 或 left 和 right
selection: "#264f78"
opacity: 0.95
background_image:
  path: "~/Pictures/wall.jpg"
  opacity: 0.25
```

“编辑主题颜色…”逐个更改主题的颜色并写入文件。内置主题会先复制一份。该文件夹里的 `.itermcolors` 文件也是主题。无法使用的文件列在主题列表末尾，并注明原因。渐变、图片和选区颜色只在窗口中显示，在终端里不显示。

## 环境变量
{: #variables}

| | |
|---|---|
| `TTB_CONFIG_DIR` | 另一个设置文件夹 |
| `TTB_SOCKET` | 另一个服务器；它保存的状态放在套接字旁边 |
| `TTB_UPDATE_URL` | 另一个版本来源，结构与 GitHub 的 API 相同 |
| `TTB_STATE` | 另一个存放布局和已保存屏幕内容的文件夹 |
