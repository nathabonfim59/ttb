# 设置
{: #settings}

“设置…”（窗口中按 Ctrl-,，终端中按 Ctrl-B `s`）可以更改其中大部分。在窗口里，设置分成多页，列在左侧：单击或按 Tab 和 Shift-Tab 切换页面，直接输入则搜索所有页面。

![设置：左侧是各个页面，当前是“外观”页，有主题、语言和字体。](../assets/manual/settings-light.webp "按 Ctrl-, 打开设置。")

相关的设置放在同一张卡片上。只有两三个选项时，单击想要的那个，或按 Enter 切换到下一个；选项更多时，按 Enter 打开列表，按 Esc 返回。

圆点标出你更改过的设置。“只显示已更改的”隐藏其余设置，在某一行按 Ctrl-E 可重置它。输入文字可以按作用或按键名查找设置，也能找到键盘快捷键。“字体”列出这台机器上适合终端的字体；“其他名称…”可以填写任意字体。

![设置中输入了 font：列出所有与字体有关的内容，包括键盘快捷键。](../assets/manual/settings-typed-light.webp "输入文字会搜索所有页面。")

## 各个页面
{: #the-pages}

| 页面 | 内容 |
|---|---|
| 外观 | [主题](themes.md)、字体、语言、窗口的外观 |
| 终端 | 光标、提示符、复制、鼠标、链接 |
| 标签页和窗格 | 标签页的位置、关闭时的询问、侧边栏和面板 |
| 智能体 | 收件箱、重启后继续、[钩子](hooks.md) |
| 编辑器 | 文件如何打开、语言服务器、[Neovim](neovim.md)、差异 |
| 通知 | 响铃、何时通知你、托盘图标 |
| 远程机器 | [已保存的机器](remote.md#save-a-machine)及其[端口](ports.md#ports-of-a-machine)，以及对所有连接生效的设置 |
| 快捷键 | [按键](keys.md) |
| 更新 | [时间和方式](update.md) |
| 模块 | 并非人人都用的功能：[GitHub](github.md)、[工作树](worktrees.md#the-page-of-all-worktrees)、[Tailscale](phone.md#with-tailscale) 和[语言服务器](editor.md#language-servers) |
| Tailscale | 模块打开时才有：手机和[你的其他机器](remote.md#machines-in-your-tailscale-network) |
| 语言服务器 | 模块打开时才有：每种语言的[服务器](editor.md#language-servers) |

## 模块
{: #modules}

并非人人都需要的部分可以整体打开或关闭：

- **GitHub** 默认打开。关闭后，它的页面从面板中消失，也不再加载议题和拉取请求。
- **工作树**默认关闭。打开后，面板中会多出一[页](worktrees.md#the-page-of-all-worktrees)，显示每个工作树的情况、历史和清理。
- **Tailscale** 默认关闭。打开后，它在设置中有自己的一页，用于[手机](phone.md#with-tailscale)和[你的其他机器](remote.md#machines-in-your-tailscale-network)。在此之前，ttb 不会检查是否有 Tailscale。
- **语言服务器**默认关闭。打开后，编辑器借助你已安装的[程序](editor.md#language-servers)显示错误、提供名称并转到定义，设置中也会有它们自己的一页。

## 文件
{: #the-file}

设置保存在 `~/.config/ttb/config.json` 中；每个键都可以省略，修改立即生效。

它是 JSON，只需写下与默认不同的部分：

```json
{
  "theme_preset": "nord",
  "font_family": "JetBrains Mono",
  "font_size": 14,
  "confirm_close": "always"
}
```

在 Windows 上是 `%APPDATA%\ttb\config.json`。[全部设置](all-settings.md)列出了各个键。把文件复制到另一台电脑，那里就有同样的设置；[保存的机器](remote.md)在旁边的 `servers.json` 里，不含密码。

## 设置不起作用时
{: #when-a-setting-does-nothing}

- 文件中的错误，例如漏了逗号，会在状态行里说明。改好之前，沿用原来的设置，并把文件的副本保存为 `config.json.corrupt`。
- 不允许的值按默认值处理，超出范围的数字取最接近的允许值。
- `shell`、`env` 和 `scrollback_limit` 只对新窗格有效。已经打开的保持不变。
- 有些只适用于窗口：终端有自己的字体、不透明度和光标。
