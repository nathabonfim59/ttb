# 按键
{: #keys}

在终端里，按 **Ctrl-B**，松开，再按后面的键。窗口有自己的快捷键；在设置中把“按键方案”设为 `tmux`，窗口里也可以使用 Ctrl-B。

| | Ctrl-B 之后 | 在窗口中 |
|---|---|---|
| 全局搜索：所有操作、标签页和主机 | `Space` | Ctrl-Shift-P |
| 新建标签页、关闭窗格 | `c`、`x` | Ctrl-Shift-T、Ctrl-Shift-W |
| 重新打开关闭的标签页 | `T` | Alt-Shift-T |
| 下一个、上一个标签页 | `n`、`p` | Ctrl-PageDown、Ctrl-PageUp |
| 最近的标签页；在窗口中按住 Ctrl 可在列表中移动 | | Ctrl-Tab、Ctrl-Shift-Tab |
| [标签页 1 到 9](tabs.md#go-to-a-tab-by-its-number) | `1` … `9` | Alt-1 … Alt-9 |
| 向右、向下拆分 | `%`、`"` | Ctrl-Shift-D、Ctrl-Alt-Shift-D |
| 下一个、上一个窗格 | `o`、`;` | Ctrl-Shift-]、Ctrl-Shift-[ |
| 放大窗格 | `z` | Ctrl-Shift-Enter |
| 调整窗格大小 | `H` `J` `K` `L`，或 Ctrl 加方向键 | |
| 切换工作区，也可切换到[另一台机器](remote-workspaces.md#workspaces-over-there)；Alt-1 到 Alt-9 按编号选择 | `w` | Ctrl-Shift-O |
| 在该列表中：在新窗口打开所选工作区 | | Ctrl-Enter |
| 在回滚内容中查找 | `/` | Ctrl-Shift-F |
| 面板：文件、更改 | `e`、`g` | Ctrl-Shift-E、Ctrl-Shift-G |
| 面板：信息、搜索、GitHub | `i`、`f`、`G` | |
| 下一个需要你的智能体 | `a` | Ctrl-Shift-U |
| 智能体收件箱、智能体看板 | `A`、`B` | Ctrl-Shift-Y、Ctrl-Alt-Shift-Y |
| 给智能体[写较长的消息](agents.md#writing-a-longer-message) | `M` | Ctrl-Shift-I |
| 设置 | `s` | Ctrl-, |
| 离开，shell 继续运行 | `d` | Ctrl-Shift-Q |

在窗口中，单独按下的前缀键一秒后会传给程序；前缀键加上一个在这里没有含义的键，也会传给程序。

还有这些：

| | Ctrl-B 之后 | 在窗口中 |
|---|---|---|
| 旁边的窗格 | 方向键 | Alt 加方向键 |
| 与下一个、上一个窗格交换 | `}`、`{` | |
| 将拆分移到单独的标签页 | `!` | |
| 重命名标签页、工作区 | `,`、`$` | |
| 新建工作区 | | Ctrl-Shift-N |
| 显示或隐藏侧边栏、面板 | `b`、无 | Ctrl-Shift-B、Ctrl-Shift-J |
| 在打开的文件和终端之间切换 | `E` | Ctrl-Shift-. |
| 窗口的下一个、上一个区域 | F6、Shift-F6 | F6、Shift-F6 |
| 打开的文件、问题 | | Ctrl-Shift-A、Ctrl-Shift-M |
| 向上、向下滚动 | `[`、`]` | Shift-PageUp、Shift-PageDown |
| 清除回滚内容 | | Ctrl-Shift-K |
| 重新连接 `ssh` 标签页 | | Ctrl-Shift-R |
| 新建智能体标签页 | | Ctrl-Alt-Shift-A |
| 全屏 | | F11 |
| 字号 | | Ctrl-+、Ctrl-\-、Ctrl-0 |

F6 依次转到侧边栏、终端、打开的文件（分成两半时逐个转到）和面板，跳过已关闭的部分，并用一个框显示键盘所在的位置。在侧边栏中，上下键选择一行，Enter 打开，左右键折叠或展开分组，Esc 返回。终端中运行的程序会自己收到 F6，Neovim 也是；这时可在终端客户端中按 Ctrl-B F6，或为“转到下一个区域”设置另一个按键。在 ttb 无法识别的提示符下，F6 也归 shell。

没有按键的行也可以设一个：见下文。Mac 上的按键[有所不同](macos.md#keys)。

## 更改按键
{: #change-them}

“全局搜索”中的“键盘快捷键…”列出所有快捷键，并可更改窗口的快捷键：在某一行按 Enter，然后按下新的按键，最多连续四次。Esc 保留原来的按键，Backspace 将其删除。如果按键已用于别处，会先询问。在某一行按 Ctrl-E 恢复默认值，“恢复所有默认值…”在列表末尾。智能体也可以有快捷键：使用那里的“智能体：claude”，或 `keybindings` 中的 `"LaunchAgent:claude"`。

![操作列表，每项都有按键或一条短横线。](../assets/manual/keys-light.webp "键盘快捷键…：在某一行按 Enter，再按下新的按键。")

设置的“快捷键”页有“按键方案”，设为 `tmux` 后 Ctrl-B 在窗口中也有效；还有前缀键本身，例如 `ctrl-a`。

## 在文件中
{: #in-the-file}

一个操作在窗口中的按键是一个列表，它会替换默认按键；空列表则停用按键。如果写的是文本而不是列表，就在默认按键之外再增加。需要依次按下的键用空格隔开：

```json
{ "keybindings": { "NewTab": ["ctrl-shift-y"], "ScmSync": "ctrl-g s", "ToggleFullscreen": [] } }
```

想知道某个操作的名称，在“键盘快捷键…”里改一次它的按键，再看看文件即可。

## 页面里的按键
{: #keys-inside-a-page}

- [面板](panel.md#move-around)、[更改](changes.md)和 [GitHub](github.md) 使用单个字母。
- [编辑器](editor.md)有自己的按键，[Neovim](neovim.md) 保留它的按键。
- [收件箱](inbox.md#keys)有一张表。
- [另一台机器上的文件](remote-files.md#files)和[端口](ports.md)也有。

## 按键没有反应
{: #a-key-does-nothing}

- 可能被前台程序接收了。例如，全屏程序会得到 Ctrl-V。
- 可能在 ttb 收到之前就被桌面拿走了。请查看桌面的键盘设置。
- 在终端里，只有 Ctrl-B 加一个键一定能到达；窗口的快捷键属于窗口。
