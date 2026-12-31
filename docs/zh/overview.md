# 概览
{: #overview}

ttb 是一个终端，其中的 shell 运行在自己的服务器里。窗口、终端或手机浏览器只是显示它们。关掉其中任何一个，shell 都会继续运行；再打开，就回到离开时的地方。

本手册分六部分。第一次使用？先[安装](install.md)，再照着[第一步](first-steps.md)做：十分钟即可。

## 各部分如何配合
{: #how-it-fits-together}

- **服务器**在后台运行，拥有每一个 shell。需要时 ttb 会自动启动它。
- **工作区**是一组标签页，例如每个项目一个，或者全部放在一个里。一个窗口显示一个工作区。
- **标签页**有一个或多个**窗格**，左右并排或上下排列。每个窗格是一个 shell。
- **窗口**（`ttb window`）和**终端**（`ttb`）显示同一个工作区。窗口有自己的快捷键，终端里则是 Ctrl-B 再加一个键。
- 右侧的**面板**显示窗格所在仓库的文件、更改和 GitHub 页面。

![窗口：侧边栏里是两个仓库的标签页，右侧是一个 shell。](../assets/manual/tabs-light.webp "标签页排在各自的仓库下。圆点和字母表示智能体，状态行右端显示谁需要你。")

## 什么会留下来
{: #what-outlives-what}

| 情况 | 你的程序 | 标签页、拆分、文件夹 |
|---|---|---|
| 你关闭窗口或终端 | 继续运行 | 保留 |
| 与另一台机器的连接断开 | 在那边继续运行 | 保留 |
| ttb 在 Linux 和 macOS 上更新自己 | 继续运行 | 保留 |
| 服务器结束，电脑崩溃或重启 | 结束 | 恢复，连同屏幕上的内容 |

在最后一种情况下，每个窗格会在原来的文件夹里得到一个新的 shell；ttb 知道会话的编程智能体会接着原来的会话继续。屏幕上的内容最多恢复 2,000 行，每五秒记录一次。

### 会回来的程序
{: #programs-that-come-back}

程序可以通过 [Program Resume Protocol](https://www.superlogical.com/rex/docs/build/program-resume)（OSC 7577）告诉 ttb 如何重新启动它。重启之后，或它的标签页被唤醒时，ttb 会在窗格的第一个提示符处输入 `ttb resume`。这会显示命令并变成该程序，在它原来的文件夹中运行，并作为 shell 的一个作业。如果窗格是直接用程序打开的，例如 `ttb split --v -- nvim`，程序会取代 shell，因此退出程序时窗格会像以前一样关闭；PowerShell 和命令提示符无法这样让位，会留在那里。你自己退出的程序不会回来，上次未能启动的也不会。

只有在这台电脑的窗格中运行的程序才能这样做：它们用环境中的密钥（`OSC7577_TOKEN`）来证明。你输出的文件，或通过 `ssh` 连接的机器都不行。但在窗格中以你的身份运行的任何程序都可以指定任意命令。“重启后恢复程序”可以关闭这一切；关闭后，新窗格不再得到密钥。以 root 运行时什么都不会回来，除非[设置文件](settings.md)中写有 `"restore_programs": true`。

## 在哪里找什么
{: #where-to-find-what}

- **开始：**[安装](install.md)、[在 macOS 上](macos.md)、[在 Windows 上](windows.md)和[第一步](first-steps.md)。
- **窗口：**[标签页和窗格](tabs.md)、[侧边栏](sidebar.md)、如何[查找任何内容](search.md)、[提示符](prompt.md)，以及[复制和链接](copy.md)。
- **文件和代码：**[面板](panel.md)、[文件](files.md)、[编辑器](editor.md)或你自己的 [Neovim](neovim.md)、git 中的[更改](changes.md)和[历史](history.md)，以及 [GitHub](github.md)。
- **智能体：**[运行它们](agents.md)、[看谁需要你](inbox.md)、获得[准确的状态](hooks.md)、给每项任务[一个工作树](worktrees.md)，让智能体和脚本[操作 ttb](scripts.md)。
- **其他机器：**[连接](remote.md)、[复制文件](remote-files.md)、[转发端口](ports.md)、把 [shell 留在那边](remote-workspaces.md)，以及[在手机上](phone.md)使用。
- **参考：**[按键](keys.md)、[设置](settings.md)及[全部设置的列表](all-settings.md)、[主题](themes.md)、[命令](commands.md)、[更新](update.md)，以及[出问题时怎么办](problems.md)。
