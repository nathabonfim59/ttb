# 第一步
{: #first-steps}

本页从刚装好开始，到有一个可以离开再回来的工作区为止。这里的按键是 Linux 和 Windows 上窗口的按键。在 Mac 上，把 Ctrl-Shift 换成 Cmd，或者查看[它的按键表](macos.md#keys)。

## 1. 打开
{: #1-open-it}

进入一个项目，打开窗口：

```sh
cd ~/code/shop
ttb window
```

第一次打开时，会创建名为 `main` 的工作区，其中有一个位于该文件夹的 shell。没有桌面，或者喜欢自己的终端时，单独运行 `ttb` 就会在当前终端里显示同样的内容。在那里，每个快捷键都是先按 **Ctrl-B**，松开，再按一个键。

## 2. 标签页和拆分
{: #2-tabs-and-splits}

| | 在窗口中 | 在终端里 |
|---|---|---|
| 新标签页 | Ctrl-Shift-T | Ctrl-B `c` |
| 向右或向下拆分 | Ctrl-Shift-D、Ctrl-Alt-Shift-D | Ctrl-B `%`、`"` |
| 转到旁边的窗格 | Alt 加方向键 | Ctrl-B 再按方向键 |
| 让一个窗格占满标签页，再还原 | Ctrl-Shift-Enter | Ctrl-B `z` |
| 关闭窗格 | Ctrl-Shift-W | Ctrl-B `x` |

在其中一个里启动会一直运行的程序，例如 `npm run dev` 或 `top`。如果关闭的窗格里还有程序在运行，ttb 会说出程序名并先询问。

## 3. 关闭再回来
{: #3-close-it-and-come-back}

按 Ctrl-Shift-Q（在终端里是 Ctrl-B `d`）。窗口没了，你的程序还在：

```sh
ttb ls            # 各工作区，以及其中的标签页和窗格
ttb window        # 回到离开时的地方
```

从窗口边框上关闭也一样，但如果桌面有托盘，会在那里留下一个图标。要真正结束一切，使用“全局搜索”中的“退出并停止服务器…”或 `ttb server stop`。

## 4. 查找任何内容
{: #4-find-anything}

Ctrl-Shift-P（Ctrl-B 再按 Space）打开**全局搜索**。输入你想要的内容的一部分：操作（例如“拆分”）、标签页、智能体的会话或机器。每个操作都显示它的按键，所以这也是学会按键的办法。[更多关于搜索的内容](search.md)。

## 5. 看看文件
{: #5-look-at-the-files}

Ctrl-Shift-E 打开[面板](panel.md)，显示项目的文件；Ctrl-Shift-G 显示 git 中的更改。Enter 在编辑器中打开文件，Ctrl-S 保存，Escape 回到 shell。

## 6. 调成你喜欢的样子
{: #6-make-it-yours}

Ctrl-, 打开[设置](settings.md)。主题、字体和语言在第一页，更改立即可见。

## 接下来去哪里
{: #where-to-go-next}

- 你使用 Claude Code、Codex 或其他智能体：[智能体](agents.md)，然后是[状态和钩子](hooks.md)。
- 你在服务器上工作：[用 SSH 连接](remote.md)，然后是[那边的工作区](remote-workspaces.md)。
- 你熟悉 tmux：[按键](keys.md)里有对照表；把“按键方案”设为 `tmux`，Ctrl-B 在窗口中也有效。
- 有什么不对劲：[出问题时](problems.md)。
