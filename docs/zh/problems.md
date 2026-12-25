# 出问题时
{: #when-it-doesnt-work}

先运行这个；它会告诉你服务器是否在运行、是什么版本、设置在哪里，以及哪些智能体有钩子：

```sh
ttb doctor
```

## 打不开
{: #it-doesnt-open}

| 显示 | |
|---|---|
| *there is no display for a window here* | 你在纯控制台或 `ssh` 里。`ttb` 在终端里显示工作区 |
| *already inside a ttb pane* | 你已经在一个窗格里。`ttb window` 打开另一个窗口 |
| *no server is running* | `ttb server start`，或直接 `ttb` |
| *no TrueType monospace font found* | 安装一个，或用 `TTB_FONT` 指定一个文件 |
| *must be a directory only you can open* | 套接字所在文件夹的权限不对：对它运行 `chmod 700` |

## 看起来不对
{: #something-looks-wrong}

- **更新之后：**服务器可能还是旧版本。选择“重启服务器…”；在 Linux 和 macOS 上，你的程序会继续运行。
- **设置不见了：**见[设置不起作用时](settings.md#when-a-setting-does-nothing)。
- **终端大小不对，或不接受按键：**工作区[正在别处使用](remote-workspaces.md#one-workspace-two-computers)。“收回”把它带回这里。
- **GNOME 上没有托盘图标：**它需要 AppIndicator 扩展。

## 按主题查找
{: #look-by-subject}

- [没有建议和补全](prompt.md#if-it-isnt-there)
- [按键没有反应](keys.md#a-key-does-nothing)
- [智能体的状态不对](hooks.md#check-that-it-works)
- [机器连接不上](remote.md#when-it-doesnt-connect)
- [转发的端口打不开](ports.md#when-the-page-doesnt-open)
- [git 拒绝操作](changes.md#when-something-is-in-the-way)
- [更新失败](update.md#when-it-doesnt-update)
- [手机连不进来](phone.md#when-it-doesnt-work)

## 日志
{: #the-log}

`ttb server logs` 显示服务器日志的末尾和日志的位置，如果发生过崩溃也会显示；旁边还有三份更早的日志。

在服务器启动前设置 `TTB_LOG=debug`，会按名称记录每个请求；`TTB_LOG=off` 则什么都不记录。日志里绝不会有你输入的内容和程序的输出，但会有文件夹路径：转给别人之前请先看一遍。

## 报告问题
{: #report-it}

“全局搜索”中的“报告问题”打开[问题列表](https://github.com/nathabonfim59/ttb/issues)。请写明你做了什么、发生了什么，并附上 `ttb version` 和 `ttb doctor` 的输出。“关于 ttb”可以复制版本号。

想在不使用自己设置的情况下试试，请在 ttb 之外的终端里，用一个空的设置文件夹启动。已有的 shell 会继续运行：

```sh
TTB_CONFIG_DIR=$(mktemp -d) TTB_SOCKET=$(mktemp -d)/s ttb
```
