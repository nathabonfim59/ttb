# 命令
{: #commands}

单独的 `ttb` 在当前终端中打开工作区。`ttb help` 输出这份列表的简短版。

- **名称：**窗格是 `%4`，标签页是 `@7`，工作区是它的编号或名称。在窗格里省略时，指你所在的窗格。
- **用于脚本：**`--json` 输出一个对象，`-q` 什么也不输出。`ttb skill show commands` 说明每个对象的内容。
- **在别处：**`-m MACHINE` 在[另一台机器](remote-workspaces.md)上运行任何命令，`--config-dir DIR` 使用另一套设置。
- **退出码：**0 是完成，1 是失败，2 是命令无法理解，124 是时间用尽。`run` 和 `exec` 传回所运行命令的退出码。

## 打开和显示
{: #open-and-show}

| 命令 | |
|---|---|
| `ttb PATH...` | 在窗口中为每个文件夹开一个标签页；没有窗口时打开一个 |
| `ttb attach [WS]` | 在当前终端中显示工作区 |
| `ttb window [WS]` | 在窗口中显示工作区 |
| `ttb ls` | 各工作区以及谁在显示它们 |
| `ttb new [PATH] [--name NAME] [--open]` | 新建带有一个 shell 的工作区 |
| `ttb scope` | 命令所在的工作区、分组、标签页和窗格 |
| `ttb use [WS 或 %PANE]` | [选定](scripts.md#choose-once)之后命令的对象；`none` 取消 |

## 运行和读取
{: #run-and-read}

| 命令 | |
|---|---|
| `ttb run [--keep] [--cwd DIR] -- CMD...` | 在单独的终端里运行命令 |
| `ttb exec [%PANE] [--timeout SECS] -- LINE` | 在已打开的提示符处运行一行 |
| `ttb send [%PANE] TEXT [--enter] [--key KEY]` | 输入文字或按键，例如 `C-c`、`Escape` 或 `F5` |
| `ttb send [%PANE] --stdin`、`--from-file PATH` | 输入来自管道或文件的内容 |
| `ttb capture [%PANE] [--tail N] [--scrollback] [--ansi]` | 屏幕上的内容 |
| `ttb wait [%PANE] [--until STATE,...] [--changed] [--timeout SECS]` | [等待](scripts.md#wait-for-something) |
| `ttb procs [%PANE]` | 其中的进程和它们监听的端口 |
| `ttb events` | 发生的事情，每行一个 JSON 对象 |

## 安排
{: #arrange}

| 命令 | |
|---|---|
| `ttb split [%PANE] --v` 或 `--h` | 在下方或右侧新建窗格；`--ratio 0.3` 设定它占的比例 |
| `ttb ws tree`、`new`、`rename`、`stop`、`rm`、`detach` | 工作区；`stop` 让它休眠，`rm` 结束其中的 shell |
| `ttb tab ls`、`new`、`rename`、`move`、`sleep`、`close` | 标签页 |
| `ttb tab group @TAB... GROUP` | 把标签页放入分组；`none` 则移出 |
| `ttb tab select`、`wake`、`closed`、`reopen` | 把标签页切到前面、唤醒、列出已关闭的、重新打开 |
| `ttb group ls`、`new`、`rename`、`move`、`fold`、`unfold`、`rm` | [侧边栏](sidebar.md#pinned-groups)的分组，用名称或 ID 指定 |
| `ttb group color GROUP COLOR` | `red`、`yellow`、`green`、`cyan`、`blue`、`magenta`、`7fb4ca` 这样的颜色，或 `none` |
| `ttb group folder GROUP DIR` | 该文件夹中的标签页自动加入；`none` 则取消 |
| `ttb pane ls`、`state`、`close` | 窗格 |
| `ttb pane focus`、`swap`、`resize`、`clear`、`restart`、`handled` | 窗口对窗格所做的操作 |
| `ttb pane move %PANE [--to %PANE --side SIDE]` | 移到另一个窗格的 `left`、`right`、`up` 或 `down` 一侧，或移到单独的标签页 |

## 智能体和工作树
{: #agents-and-worktrees}

| 命令 | |
|---|---|
| `ttb agents` | 运行中的智能体和它们在做什么 |
| `ttb hooks ls`、`install`、`remove` | [准确的状态](hooks.md) |
| `ttb skill install`、`show` | [教智能体](scripts.md#the-skill)使用这些命令 |
| `ttb worktree new`、`ls`、`rm`、`clean`、`restore` | [每项任务一个工作树](worktrees.md#on-the-command-line) |

## 机器和手机
{: #machines-and-the-phone}

| 命令 | |
|---|---|
| `ttb machine ls`、`add`、`rm` | [保存的机器](remote.md) |
| `ttb machine install HOST` | 把 ttb 装到那边 |
| `ttb machine ports [HOST]`，之后可加 `add`、`rm`、`on` 或 `off` | [随每次连接打开的端口](ports.md#ports-of-a-machine) |
| `ttb machine forward HOST PORT...` | [端口](ports.md) |
| `ttb machine forget NAME` | 从钥匙串中取出它的密码 |
| `ttb machine clipboard NAME on` 或 `off` | 它的程序能否复制到这里 |
| `ttb phone [--tailscale]`、`phone ls`、`phone rm NAME` | [手机](phone.md) |

## 程序本身
{: #the-program-itself}

| 命令 | |
|---|---|
| `ttb doctor` | 检查安装情况 |
| `ttb server start`、`stop`、`restart`、`status`、`logs` | 服务器；`stop` 结束所有 shell |
| `ttb update [--check]` | [最新版本](update.md) |
| `ttb setup` | 在 [Windows](windows.md#install) 上：“开始”菜单和 `PATH` |
| `ttb version`、`ttb help` | |
