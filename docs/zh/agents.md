# 编程智能体与脚本
{: #coding-agents-and-scripts}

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

## 状态
{: #status}

`ttb agents` 列出正在运行的智能体，侧边栏会标出哪些在工作、哪些在等你、哪些已完成。窗口还有一个托盘图标，有智能体在等待时变成琥珀色。它的菜单列出各个智能体，单击即可显示。在 GNOME 上，托盘需要 AppIndicator 扩展。

不做任何设置时，状态来自智能体显示的内容：转动的进度指示、“esc to interrupt”那一行，以及它提问用的菜单。它报告的进度条（OSC 9;4）算作正在工作。这是不错的猜测，但也只是猜测。要得到准确的状态，就让智能体自己报告：

```sh
ttb hooks install          # Claude Code
ttb hooks install codex    # 另一个智能体
ttb hooks install all      # 找到的所有智能体
ttb hooks remove all
ttb hooks ls               # 已安装、已过时或缺少
```

设置中的“智能体钩子…”作用相同。在连到另一台机器的窗口里，以及使用 `ttb -m HOST hooks` 时，针对的是那边的智能体。“已过时”表示这个版本的 ttb 所写的钩子与文件中的不同。

| 智能体 | |
| --- | --- |
| Claude Code、Codex、Gemini、Qwen、Droid、Cursor、Copilot、Kimi、Vibe、Grok、Goose、Qoder、Qoder CN、CodeBuddy、Auggie、Crush、Antigravity、Pi、Oh My Pi、OpenCode 1、TraeCode、Empryo、Muse、jcode、Prime Agent 0.9 及之前 | 有钩子 |
| Aider、Amp、Hermes、Prime Agent 0.10 及之后 | 从屏幕读取状态 |

Claude Code、Codex、Gemini、Qwen、Copilot、Kimi、Vibe、Goose、CodeBuddy、Crush、Pi、OpenCode、jcode、Empryo、Muse 和 Prime Agent 0.9 的钩子都用真实程序试过，继续它们的会话也试过；其他的需要账户，是根据它们的文档编写的。OpenCode 第一次有插件时会安装一个自己的软件包，所以它的下一次启动会比较慢。“全局搜索”会列出以往的会话，显示智能体、时间、分支和文件夹，按 Enter 即可继续。它读取以下智能体自己保存的内容：Claude Code、Codex、Gemini、Qwen、Qoder、CodeBuddy、Droid、Copilot、Kimi、Pi、Oh My Pi、Cursor（仅当前文件夹的会话）和 OpenCode。读取功能用真实的 Pi 和 OpenCode 写出的文件试过；Gemini、Copilot 和 Kimi 依据对其文件的描述，其余的部分凭记忆编写：如果某个智能体以别的格式保存会话，就不会显示任何会话。其他有钩子的智能体，在向 ttb 报告过会话之后才会显示。报告过会话的智能体，在服务器或电脑重启后会继续该会话。

这会在智能体自己的设置文件中添加条目，已有的内容保持不变。Pi、Oh My Pi 和 OpenCode 则是得到一个小的扩展文件。Codex 和 TraeCode 在运行新钩子之前，会要求你信任它们。

- **jcode** 会在 `config.toml` 的 `[hooks]` 表中为每个事件增加一行，与你已有的命令并列。它从同一个服务器运行所有会话的钩子，而该服务器不说明会话在哪个终端里。ttb 根据会话和文件夹找到窗格。如果同一文件夹中的两个新会话无法区分，就从屏幕读取它们的状态。
- **Muse** 会清空钩子的环境变量，所以钩子从 Muse 自身的环境变量中查找所在的窗格。
- **Empryo** 通过 `EMPRYO_HOOK_ENV` 得知要传递 ttb 的变量。它也会运行 Claude Code、Codex 和 Copilot 的钩子；它们报告的内容算作 Empryo 的。
- **Prime Agent** 的文档介绍了 0.9 的扩展。0.10 是重新编写的，我没有找到关于扩展的任何内容。

## 写较长的消息
{: #writing-a-longer-message}

Ctrl-Shift-I 或 Ctrl-B `M` 打开一个输入框，用来给当前的智能体写消息。Enter 发送；Ctrl-J、Alt-Enter 或 Shift-Enter 换行。`@` 引用项目中的文件，开头的 `/` 引用命令：包括智能体自带的，以及项目和你自己的命令与技能文件夹中的。拖放到窗口上的文件会变成路径，粘贴的图片会变成一个 PNG 的路径。撤销、按词移动和选择都与编辑器中一样。Esc 收起输入框，并为该窗格保留文字。智能体提问时，输入框会自动收起，让你的按键直接到达问题。

![给 claude 写消息的输入框，文字下方列出了项目中的一个文件。](../assets/manual/message-light.webp "输入 @ 之后，会列出项目中的文件。")

## 图片和文件
{: #pictures-and-files}

在窗口中，把图片粘贴到智能体的窗格里，会将它保存到临时文件夹，并把路径交给智能体。位图和 TIFF（复制的截图往往是这种格式）会转成 PNG。拖放到窗格上的文件同样给出路径。窗格处于 ssh 中时，这些内容都会先复制到那台机器上，包括文件夹和大文件，你粘贴的路径所指的文件也一样。它们放在那边 `~/.cache/ttb/pasted` 下的一个新文件夹里，只有你能读取；ttb 在下次复制时会删除超过一周的内容。

## 收件箱和看板
{: #the-inbox-and-the-board}

Ctrl-Shift-Y 或 Ctrl-B `A` 显示工作区里的智能体，取代标签页，并显示所选智能体的实时终端。等你的排在前面，等得最久的在最上面，然后是你还没看过的已完成回合。其余的在**其他智能体**中。Ctrl-Alt-Shift-Y 或 Ctrl-B `B` 把同样的智能体显示为看板，分为“等待中”“工作中”“已完成”“空闲”和“已退出”几列。

![收件箱：Currency column 在等待许可，Webhook retries 已完成。右侧是第一个的问题。](../assets/manual/inbox-light.webp "收件箱：一个智能体请求许可，一个已完成。")

![看板，有“等待中”“工作中”“已完成”“空闲”和“已退出”几列。](../assets/manual/board-light.webp "看板上的同一批智能体。")

| 键 | 作用 |
| --- | --- |
| 上、下、`j`、`k` | 切换智能体 |
| 左、右、`h`、`l` | 切换看板的列 |
| Enter | 在它的终端里输入；在看板上则是在收件箱中打开它 |
| Esc | 返回列表；从列表返回标签页 |
| `[`、`]` | 切换项目，即侧边栏的分组 |
| `/` | 搜索标题、智能体、项目和问题 |
| `m` 或 Ctrl-Alt-Shift-U | 标为已处理；有新情况时它会再次出现 |
| `o` | 展开或折叠其他智能体 |
| `b` | 切换到看板，再按返回 |

有钩子的智能体在等待许可时，会显示它请求的内容：命令、文件或问题。`ttb agents --json` 中对应的是 `prompt`。

在收件箱的终端里，Esc 会返回列表，所以不会传给智能体。Ctrl-Shift-U 转到下一个需要你的智能体。在收件箱中，它还会把你离开的那个标为已处理。状态行右端显示谁需要你，或有几个需要你；单击那里打开收件箱。设置中的 `open_in_inbox` 让 ttb 启动时就打开它。

## 技能
{: #the-skill}

`ttb skill install` 教会智能体这些命令。`ttb skill show` 显示它们读到的内容；`ttb skill show commands` 列出每条命令及其 JSON，`ttb skill show tasks` 介绍如何交接工作。

## 每个任务一个工作树
{: #a-checkout-per-task}

```sh
ttb worktree new fix-login --agent claude --task "Fix the login redirect"
ttb worktree ls
ttb worktree rm fix-login --close-panes
```

在窗口中，**新建工作树标签页…**通过对话框完成同样的事。**新建智能体标签页**（Ctrl-Alt-Shift-A）启动你上次使用的智能体，**在右侧分叉智能体会话**及其他几个同类操作会在窗格旁边放一个分叉。

工作树建在仓库的 `.ttb/worktrees` 中。`.worktreeinclude` 中列出的被忽略文件会一并复制，可执行的 `.ttb/setup` 会先运行，运行时已设置 `TTB_ROOT_PATH`、`TTB_WORKTREE_PATH`、`TTB_WORKTREE_NAME` 和 `TTB_PORT`。
