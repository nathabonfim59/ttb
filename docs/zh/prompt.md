# 在提示符处
{: #at-the-prompt}

ttb 帮助你编辑在 shell 里输入的那一行。它在启动 shell 时加上这些功能，你自己的配置保持原样。

## 编辑这一行
{: #edit-the-line}

单击可把光标放到正在输入的行中的某处。选中该行的一部分后，可以输入来替换，用 Backspace 删除，或用 Ctrl-X 剪切。Ctrl-Z 撤销上一次修改。这在 bash、zsh 和 fish 中有效；在 fish 中，这一行其余部分的建议也由 ttb 代替 fish 给出。如果提示符占去了大半行，你输入的内容会从下一行开始。

Shift-Enter 或 Alt-Enter 另起一行，而不是运行第一行（在终端里用 Alt-Enter）；Enter 运行所有行。

## 建议
{: #suggestions}

在 bash、zsh 和 PowerShell 中，输入内容之后会跟着一条来自历史记录的灰色建议：按右方向键采用。

输入了一些内容后，向上键或 Ctrl-P 依次显示以此开头的命令，向下键回到你输入的内容。在空行上，它们的作用与你的 shell 中相同。

![shell 中输入了 git s，其余部分 tatus -s 以灰色显示在后面。](../assets/manual/suggest-light.webp "已输入“git s”，其余是建议。按右方向键采用。")

你在这个文件夹里运行过的命令排在前面，失败的命令不会出现。

## 补全
{: #completion}

Tab 在单词下方打开带说明的补全菜单，Ctrl-R 搜索历史。

![以 ch 开头的 git 命令列表，每条都有说明。](../assets/manual/complete-light.webp "输入“git ch”后按 Tab。")

在菜单中，Tab 和方向键逐项移动，Enter 或单击采用标出的一项，继续输入可缩小范围；没有标出任何一项时，Enter 运行该行。

条目多得放不下时，菜单下边缘的*搜索*或 Ctrl-F 会在大框中打开全部条目，输入名称的任何一部分都能找到。

Tab 还知道许多选项可取的值，并会在 shell 所在之处查找名称：分支、`make` 目标、`npm` 脚本、`cargo` 包、容器、单元和 `ssh` 主机。

## 搜索历史
{: #search-the-history}

Ctrl-R 显示命令上次运行的时间，失败时用 `✗` 标出退出码。经常运行、最近运行或在这个文件夹里运行过的命令排在前面。Enter 把命令放到提示符处；Alt-Enter 或窗口中的 Ctrl-Enter 直接运行它。历史记录就是 shell 自己的文件；命令的运行时间和结果由 ttb 另外保存在旁边，并且只有在 ttb 中运行过的命令才有。

![历史记录中的命令，最新的在前。第一条的退出码是 2。](../assets/manual/history-light.webp "Ctrl-R。“make lint”刚刚失败，退出码为 2。")

[设置](all-settings.md#terminal)中的 `per_pane_history` 让每个窗格有自己的历史，窗格关闭时再并回共享的历史。

## 如果没有出现
{: #if-it-isnt-there}

- 设置“终端”页中的“提示符处的建议与着色”“Tab 键补全菜单”和“Ctrl-R 搜索历史”分别开关各个部分。
- 如果 shell 的启动文件换掉了 shell 或它的提示符，面板的“信息”页会显示 **Shell 集成未启动**。这时 ttb 不知道一行从哪里开始。请在启动文件里找找有没有用 `exec` 启动另一个 shell。
- `shell` 设置中带有 `args` 时，shell 完全按所写的方式启动，没有这些功能。
- 由 ttb 发起连接时，通过 `ssh` 也有效：见[那边的 shell](remote.md#the-shell-there)。
