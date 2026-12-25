# 状态和钩子
{: #status-and-hooks}

不做任何设置时，状态来自智能体显示的内容：转动的进度指示、“esc to interrupt”那一行，以及它提问用的菜单。它报告的进度条（OSC 9;4）算作正在工作。这是不错的猜测，但也只是猜测。要得到准确的状态，就让智能体自己报告：

```sh
ttb hooks install          # Claude Code
ttb hooks install codex    # 另一个智能体
ttb hooks install all      # 找到的所有智能体
ttb hooks remove all
ttb hooks ls               # 已安装、已过时或缺少
```

设置中的“智能体钩子…”作用相同。在连到另一台机器的窗口里，以及使用 `ttb -m HOST hooks` 时，针对的是那边的智能体。“已过时”表示这个版本的 ttb 所写的钩子与文件中的不同。

这会在智能体自己的设置文件中添加条目，已有的内容保持不变。Pi、Oh My Pi 和 OpenCode 则是得到一个小的扩展文件。Codex 和 TraeCode 在运行新钩子之前，会要求你信任它们。

已经在运行的智能体可能看不到它们：请重新启动它。

## 检查是否有效
{: #check-that-it-works}

```sh
ttb hooks ls       # 每个智能体：已安装、过期或缺失
ttb agents         # 每个运行中的智能体正在做什么
```

`ttb agents` 会指出哪些智能体缺少钩子。如果装了钩子状态仍不变：

- 智能体必须在 ttb 的窗格里运行。在别处，钩子什么也不做。
- *is not plain JSON, so I left it alone*：智能体的设置里有注释或错误。ttb 不会动这样的文件。请修正它，或手动加上钩子。
- `outdated`：再次运行 `ttb hooks install`，加上智能体的名称。

## 哪些智能体
{: #which-agents}

| 智能体 | |
| --- | --- |
| Claude Code、Codex、Gemini、Qwen、Droid、Cursor、Copilot、Kimi、Vibe、Grok、Goose、Qoder、Qoder CN、CodeBuddy、Auggie、Crush、Antigravity、Pi、Oh My Pi、OpenCode 1、TraeCode、Empryo、Muse、jcode、Prime Agent 0.9 及之前 | 有钩子 |
| Aider、Amp、Hermes、Prime Agent 0.10 及之后 | 从屏幕读取状态 |

Claude Code、Codex、Gemini、Qwen、Copilot、Kimi、Vibe、Goose、CodeBuddy、Crush、Pi、OpenCode、jcode、Empryo、Muse 和 Prime Agent 0.9 的钩子都用真实程序试过，继续它们的会话也试过；其他的需要账户，是根据它们的文档编写的。OpenCode 第一次有插件时会安装一个自己的软件包，所以它的下一次启动会比较慢。

## 有特殊之处的智能体
{: #agents-with-peculiarities}

- **jcode** 会在 `config.toml` 的 `[hooks]` 表中为每个事件增加一行，与你已有的命令并列。它从同一个服务器运行所有会话的钩子，而该服务器不说明会话在哪个终端里。ttb 根据会话和文件夹找到窗格。如果同一文件夹中的两个新会话无法区分，就从屏幕读取它们的状态。
- **Muse** 会清空钩子的环境变量，所以钩子从 Muse 自身的环境变量中查找所在的窗格。
- **Empryo** 通过 `EMPRYO_HOOK_ENV` 得知要传递 ttb 的变量。它也会运行 Claude Code、Codex 和 Copilot 的钩子；它们报告的内容算作 Empryo 的。
- **Prime Agent** 的文档介绍了 0.9 的扩展。0.10 是重新编写的，其文档中没有关于扩展的内容。

## 自己的通知
{: #notifications-of-your-own}

任何程序都可以通过输出内容来发送通知。它的显示方式与智能体的通知相同：

```sh
printf '\033]777;notify;Backup;It is done\007'
```
