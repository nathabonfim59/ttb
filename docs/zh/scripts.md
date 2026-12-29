# 让智能体操作 ttb
{: #let-agents-run-ttb}

ttb 能做的每件事都是一条命令，所以你的智能体可以替你做。一个智能体可以打开窗格，在里面启动服务器和构建，把任务交给其他智能体，等它们完成或提出问题，读它们的屏幕并作答。这一切你都能在窗口里看到，也可以亲自在任何一个窗格里输入。

```sh
ttb skill install      # 教会你的智能体这些命令
```

然后用你自己的话提出要求：“让 Codex 在它自己的 worktree 里修复登录重定向，完成后告诉我。”智能体为此运行的命令是：

```sh
ttb worktree new fix-login --agent codex --task "Fix the login redirect" --json
ttb wait %7 --until waiting,done --timeout 1800   # 它有问题，或已完成
ttb capture %7 --tail 30                          # 它屏幕上的内容
ttb send %7 'Back to where they came from' --enter
```

## 技能
{: #the-skill}

`ttb skill install` 教会智能体这些命令。`ttb skill show` 显示它们读到的内容；`ttb skill show commands` 列出每条命令及其 JSON，`ttb skill show tasks` 介绍如何交接工作。

它会放到 `~/.claude/skills`；加上 `--agent agents` 则放到 `~/.agents/skills`，其他智能体在那里查找。`--dir` 可以指定任何其他文件夹。更新 ttb 之后，请重新安装它。

## 命令
{: #the-commands}

每条命令都支持 `--json`。在窗格里，`$TTB_PANE` 和 `$TTB_WS` 是默认值。

```sh
ttb run -- make lint                 # 使用单独的终端；以该命令的退出码退出
ttb exec %3 -- npm test              # 在已打开窗格的提示符处运行，只输出它的结果
ttb send %3 'yes' --enter            # 在窗格里输入
ttb wait %3 --until done --timeout 600
ttb capture %3 --tail 40
ttb scope                            # 当前所在的工作区、分组、标签页和窗格
ttb events                           # 发生的一切，每行一个 JSON 对象
```

[命令](commands.md)页列出了全部命令。

## 只选一次
{: #choose-once}

在一个地方工作的脚本或智能体不必每次都写名称：

```sh
ttb new ~/src/api --name api --use
ttb exec -- make test
ttb use api
ttb use none
```

这个选择属于运行这些命令的程序，并随它一起结束。即使智能体的每条命令都在新的 shell 中运行，选择也会保留；两个智能体各有自己的选择。命令中写明的窗格、`--ws` 或 `-m` 优先。`--use` 也可用于 `split` 和 `tab new`，`ttb use WS -m MACHINE` 会连同机器一起选定。

若只用于一个 shell，`eval "$(ttb use api --export)"` 会改为设置变量。

## Run、exec 还是 send
{: #run-exec-or-send}

- `run` 在单独的终端里启动命令并等待它结束。用于构建或测试。加上 `--keep`，终端会作为标签页留下，里面有一个 shell。
- `exec` 在已经打开的 shell 里运行一行，使用它的文件夹和变量，只返回输出。shell 必须是 bash、zsh 或 fish，并停在提示符处。不是这样时，`exec` 会说窗格正忙。
- `send` 直接输入，不管那里运行着什么。用于智能体、REPL 或另一台机器上的 shell，再用 `capture` 看结果如何。

## 等待某件事
{: #wait-for-something}

| `--until` | |
|---|---|
| `waiting`、`working`、`done`、`idle` | 那里的智能体的状态 |
| `free` | 命令已结束，提示符回来了 |
| `exit` | 窗格已不存在 |

多个状态用逗号隔开。不写 `--until` 时是 `waiting,done,exit`。`--changed` 忽略当前的状态，适合紧接在 `send` 之后使用。等到时退出码为 0，`--timeout` 用尽时为 124，窗格先结束时为 1。

在脚本中，把开发服务器放在单独的窗格里：

```sh
P=$(ttb split --v)                 # 输出新窗格，例如 %8
ttb send "$P" 'npm run dev' --enter
ttb capture "$P" --tail 20
ttb pane close "$P"
```
