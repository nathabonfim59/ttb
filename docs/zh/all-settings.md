# 全部设置
{: #all-settings}

`config.json` 的各个键，按[设置](settings.md)中的页面排列。每行其余部分说明还可以设成什么。

## 外观
{: #appearance}

| 键 | 默认值 | |
|---|---|---|
| `theme_preset` | `"dark"` | 内置主题，或你自己的主题的名称 |
| `theme_follow_system` | `false` | 用于窗口；使用 `theme_preset_light` 和 `theme_preset_dark` |
| `full_colors` | `true` | 16 色之外的 240 色也取自主题，运行 ttb 的其他终端使用 24 位色；`false` 则用通常的颜色，终端中为 256 色 |
| `terminal_colors` | | 按名称为运行 ttb 的终端设置：`{"Apple_Terminal": "limited"}` 或 `"full"`；由“此终端中的颜色…”设置 |
| `theme_legible_palette` | `true` | 让与背景过于接近的程序文字更清晰 |
| `ansi_colors` | | 覆盖主题中的个别颜色：`{"color1": "#ff5555"}`，从 `color0` 到 `color15` |
| `font_family`、`font_size` | 自动、`15` | 窗口的字体；Ctrl-+ 和 Ctrl-\- 更改字号，直到按 Ctrl-0 或关闭窗口 |
| `font_family_bold`、`font_family_italic` | 该字体族自带的 | |
| `font_fallbacks` | `[]` | 第一个字体缺少某个字符时依次尝试的字体；之后再用任何含有该字符的已安装字体。表情符号是彩色的，使用系统的表情符号字体（如 Noto Color Emoji）或这里指定的字体 |
| `line_height` | 字体自带的 | 字号的倍数，0.5 到 4 |
| `font_ligatures` | `false` | 把 `->` 或 `!=` 画成一个符号，需要字体支持 |
| `font_thicken` | `false` | 加粗笔画，对浅色文字最明显 |
| `font_features` | | 用四个字母表示的 OpenType 特性，如 `{"zero": 1, "ss01": true}`；写了任何一项都会开启连字，除非把 `calt`、`liga` 和 `clig` 设为 `0` |
| `gui_language` | `"en"` | 还有 `zh-CN`、`ja-JP`、`ru-RU` 和 `pt-BR`；一些较长的消息和命令行仍是英文 |
| `ui_style` | `"graphical"` | 窗口如何显示终端周围的内容：`graphical` 用界面字体绘制，`cells` 则像在终端里一样 |
| `terminal_frame` | `true` | 用于窗口：终端和文件位于一块圆角区域上；关闭后，它们一直延伸到旁边的内容 |
| `ui_font_family`、`ui_font_size` | 系统的界面字体，比终端略小 | 终端周围所有内容的字体；字号从 12 到 24。打开的文件仍用 `font_family`。行、按钮和间距随字号变大 |
| `startup_mode` | `"normal"` | 或 `maximized`、`fullscreen` |
| `remember_window_size` | `true` | |
| `window_opacity` | | 0.2 到 1；未设置时由主题决定 |
| `window_backdrop` | `"auto"` | 在 Windows 和 macOS 上，不完全不透明的窗口透出什么：`off` 只透出背后的内容；其他情况下，macOS 会将其模糊，Windows 则有 `mica`、`mica-alt`、`acrylic` 和 `blur` |

## 终端
{: #terminal}

| 键 | 默认值 | |
|---|---|---|
| `cursor_style` | `"block"` | 或 `bar`、`underline` |
| `prompt_cursor_style` | `"follow"` | shell 提示符处的光标：`block`、`bar`、`underline`，或与别处相同 |
| `cursor_blink` | `true` | 除非窗格里的程序另有要求 |
| `prompt_editor` | `true` | 提示符处的建议与着色 |
| `tab_completion`、`history_search` | `true` | Tab 和 Ctrl-R 的菜单 |
| `per_pane_history` | `false` | bash、zsh 和 fish：每个新窗格以你的历史记录的副本开始，关闭时把新增的内容写回去 |
| `copy_on_select` | `false` | |
| `smart_select` | `true` | 双击选中整个网址、路径，或一对括号、引号之间的内容 |
| `word_separators` | 括号、引号、空格、制表符，以及 `,` `:` `\|` `│` | `smart_select` 关闭时，单词在哪里结束 |
| `copy_join_wrapped` | `false` | 从 Claude Code 复制时，把它在边缘处折断的行接起来 |
| `clipboard_trim_trailing_spaces` | `false` | 复制时生效 |
| `program_clipboard` | `true` | 允许这台机器上的程序把文本（OSC 52）和图片（OSC 5522）写入剪贴板；其他机器见[那一节](remote-files.md#copying-from-there) |
| `smooth_scroll` | `true` | 用于窗口：滚轮每次转动都平滑过渡 |
| `mouse_scroll_multiplier` | `1` | |
| `mouse_reporting` | `true` | 关闭后，窗格里的程序收不到单击和滚轮 |
| `mouse_hide_while_typing` | `true` | 用于窗口 |
| `mouse_zoom_modifier` | `"none"` | 配合滚轮更改字号的键：`ctrl`、`alt` 或 `platform`（Ctrl） |
| `link_url` | `true` | 按住 Ctrl 单击打开链接 |
| `link_file_open` | `"internal"` | 按住 Ctrl 单击时用什么打开文件：`internal`、`system` 或 `command` |
| `link_file_command` | | 用于 `command`，如 `code --goto {path}:{line}:{column}`；链接里没有行号时，需要行号的部分会省略 |
| `scrollback_limit` | `10000` | 行数，用于新窗格 |
| `install_cli_on_path` | `true` | 窗格里的程序可以直接用名称找到 `ttb`；它排在 `PATH` 末尾，所以你自己安装的优先 |
| `macos_option_as_alt` | `false` | 在 Mac 上，Option 对程序来说是 Alt，而不是用来输入符号 |

新窗格中启动什么，只能在文件里设置：

| 键 | 默认值 | |
|---|---|---|
| `shell` | 你的登录 shell | `{"program": "fish", "args": ["-l"]}`；有 `args` 时完全按所写的启动，不带 shell 集成 |
| `working_directory` | `{"strategy": "inherit"}` | 新标签页从哪里开始：`inherit`、`home`，或带 `path` 的 `custom` |
| `env` | `{}` | 每个窗格的额外环境变量 |
| `custom_shells` | `[]` | 在“全局搜索”中增加 shell：`[{"name": "Nix", "command": "nix develop"}]`；`/etc/shells` 中的已经在列 |

## 标签页和窗格
{: #tabs-and-panes}

| 键 | 默认值 | |
|---|---|---|
| `tab_bar_position` | `"left"` | `top` 把标签页放在顶部一行，不显示侧边栏 |
| `new_tab_position` | `"after-current"` | 或 `end` |
| `new_tab_group_folder` | `true` | 从分组中的标签页打开的新标签页，从该分组最后一个标签页的文件夹开始，不受 `working_directory` 影响 |
| `sidebar_auto_grouping` | `true` | 关闭后，不在固定分组中的标签页排成一个不分组的列表 |
| `tab_group_activation` | `"recent"` | 转到分组时显示的标签页：上次使用的，或 `first` 表示第一个 |
| `restore_session` | `true` | 服务器启动时恢复标签页 |
| `restore_programs` | `true` | 重新启动会说明如何恢复的程序（[Program Resume Protocol](overview.md#programs-that-come-back)）；对 root 仅当文件中写明 `true` 时生效 |
| `confirm_close` | `"when-busy"` | 或 `never`、`always` |
| `dim_inactive_panes` | `false` | |
| `focus_follows_mouse` | `false` | 用于窗口 |
| `sidebar_collapsed`、`sidebar_columns` | `false`、`26` | |
| `right_panel_width`、`right_panel_visible`、`right_panel_tab` | `44`、`false`、`"info"` | 面板上次离开时的状态；页面是 `info`、`files`、`search`、`changes` 或 `github` |
| `files_show_hidden` | `false` | 在“文件”和“搜索”中包含名称以点开头的文件 |
| `files_follow_open` | `true` | “文件”页展开最前面的文件的上层文件夹并显示它 |
| `files_drag_downloads` | `false` | 一开始拖动另一台机器上的文件就下载，以便其他程序接收 |
| `files_join_folders` | `true` | 只含一个文件夹的文件夹合并为一行，例如 `src/checkout` |
| `files_sticky_folders` | `true` | 滚动“文件”时，第一行所在的文件夹留在顶部，最多五个 |

## 智能体
{: #agents}

| 键 | 默认值 | |
|---|---|---|
| `sidebar_agents_switch` | `true` | 侧边栏下方的“终端”/“智能体”切换 |
| `sidebar_group_colors` | `true` | 固定分组的 `◆` 的颜色；关闭时颜色仍会保留 |
| `sidebar_group_mark` | `"square"` | 或 `bar`、`fill`、`underline`：固定分组的颜色在其名称行上的显示方式。在没有真彩色的终端里，`fill` 显示为方形 |
| `open_in_inbox` | `false` | 启动时打开智能体收件箱 |
| `restore_agent_sessions` | `true` | 重启后恢复智能体 |
| `agent_launch` | | 启动智能体的命令，如 `{"claude": "claude --model opus"}`。窗格菜单中的**将当前启动参数设为默认**会采用正在那里运行的智能体的参数 |
| `agent_commands` | `{}` | 你自己给智能体起的名称：`{"cc": "claude"}` |
| `hidden_agent_sessions` | `[]` | 从列表中移除的会话的 ID |

## 编辑器
{: #editor}

| 键 | 默认值 | |
|---|---|---|
| `document_layout`、`document_ratio` | `"dock"`、`0.5` | 文件在终端旁边，或用 `fill` 铺满；所占宽度的比例，0.2 到 0.8 |
| `editor_zoom` | `100` | 用于窗口：编辑器文字的大小，以终端字号的百分比表示，50 到 300 |
| `editor_soft_wrap` | `false` | 编辑器中长行换行；Alt-Z 切换 |
| `editor_markdown_preview` | `false` | 以渲染方式打开 Markdown |
| `editor_previews` | `true` | 在文件树或搜索中单击只预览文件：下一个会取代它，直到双击、修改或“保持打开” |
| `editor_git_gutter` | `true` | 标记与 git 中不同的行 |
| `editor_sticky_names` | `true` | 第一行所在的函数和类留在文件顶部，最多三个 |
| `editor_neovim` | `false` | 用本机安装的 Neovim（0.10 或更高版本）编辑文件，带有它的模式和你的配置；见 [Neovim](neovim.md) |
| `diff_view` | `"split"` | 或 `ribbons`、`unified` |
| `scm_tree_view` | `false` | 把更改的文件放在各自的文件夹下 |
| `scm_graph_expanded` | `false` | 更改下方的历史 |

## 通知
{: #notifications}

| 键 | 默认值 | |
|---|---|---|
| `bell` | `"visual"` | 或 `none`、`audible`、`both` |
| `notify_on_command_finish` | `"unfocused"` | 或 `never`、`always` |
| `notify_threshold_secs` | `10` | 更短的命令不提醒 |
| `show_tray_icon` | `true` | 智能体需要你时会提示的图标，最后一个窗口关闭后仍然保留 |

## 远程机器
{: #remote-machines}

| 键 | 默认值 | |
|---|---|---|
| `verify_host_keys` | `true` | 关闭后，`ssh` 接受机器出示的任何密钥 |
| `ssh_warn_on_close` | `false` | 关闭处于 `ssh` 中的窗格前询问 |
| `ssh_loopback_forward` | `true` | 转发远程工作区的端口 |
| `remote_images` | `false` | `ssh` 另一端和远程工作区里的程序也可以[显示图片](agents.md#pictures-an-agent-shows)；从程序下次启动起生效 |

## 快捷键
{: #shortcuts}

| 键 | 默认值 | |
|---|---|---|
| `keybinding_preset` | `"default"` | `tmux` 让 Ctrl-B 成为窗口中的前缀键 |
| `prefix` | `"ctrl-b"` | 前缀键，Ctrl 加一个字母；在终端里也有效 |
| `tab_group_shortcuts` | `false` | Alt-1 到 9 在当前分组内计数，Alt-Shift-1 到 9 转到某个分组；按住 Alt 时显示编号 |
| `keybindings` | | 见[按键](keys.md#in-the-file) |

## 更新
{: #updates}

| 设置 | |
|---|---|
| `check_for_updates` | 设为 `false` 则从不自动检查 |
| `auto_download_updates` | 设为 `false` 则只通知你，适合按流量计费的网络 |
| `update_channel` | `stable`，或 `nightly`：有最新代码的构建时就使用它。这些构建没有经过正式版那样的测试 |
| `http_proxy` | 如 `http://127.0.0.1:7890` 或 `socks5://127.0.0.1:1080`，用于更新和 GitHub 页。未设置时，先采用 macOS 或 Windows 中设置的代理，再看 `HTTPS_PROXY` 和 `ALL_PROXY`。窗格里的程序使用它们自己的环境变量 |

## 模块
{: #modules}

| 键 | 默认值 | |
|---|---|---|
| `module_github` | `true` | 面板中的 [GitHub](github.md) 标签 |
| `module_worktrees` | `false` | 面板中的[工作树](worktrees.md#the-page-of-all-worktrees)页面 |
| `worktrees_hint` | | `false` 表示不再提示这个模块；选择“暂不”时，ttb 会在这里记下仓库当时有多少工作树 |
| `module_tailscale` | `false` | Tailscale 网络中的[手机](phone.md#with-tailscale)和[机器](remote.md#machines-in-your-tailscale-network) |
| `module_lsp` | `false` | 用于编辑器中文件的[语言服务器](editor.md#language-servers)。没有这个键时，旧名称 `editor_lsp` 有效 |

## 语言服务器
{: #language-servers}

`language_servers` 为每种与默认不同的语言写一项，名称为 `rust`, `typescript`, `python`, `go`, `cpp`, `blood`：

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

| 键 | 默认值 | |
|---|---|---|
| `server` | `""` | 有多个时用哪一个；不写则用第一个已安装的 |
| `version` | `"installed"` | `PATH` 中的版本，或 `2026-12-21` 这样的指定版本，在[设置页面](editor.md#language-servers)中安装 |
| `command` | `""` | 代替默认命令的命令和参数；不经过 Shell |
| `settings` | `{}` | 在服务器启动时和它请求时发送给它 |
| `on` | `true` | `false` 表示这种语言不用服务器 |

其他名称是你自己的服务器。它需要 `command` 和 `files`（文件扩展名），并优先于 ttb 已知的服务器。

## 环境变量
{: #variables}

| | |
|---|---|
| `TTB_CONFIG_DIR` | 另一个设置文件夹 |
| `TTB_SOCKET` | 另一个服务器；它保存的状态放在套接字旁边 |
| `TTB_UPDATE_URL` | 另一个版本来源，结构与 GitHub 的 API 相同 |
| `TTB_STATE` | 另一个存放布局和已保存屏幕内容的文件夹 |
