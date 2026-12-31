# 工作树
{: #worktrees}

两个智能体在同一个文件夹里，会互相覆盖对方的工作。有了 git 工作树，每项任务都有自己的文件夹、分支和标签页，而仓库仍是同一个。

## 在窗口中
{: #in-the-window}

**新建工作树标签页…**让一项任务拥有自己的工作树（worktree）和分支。对话框会建议一个未被占用的名称、起始分支和用来打开它的程序，智能体还可以在这里得到首个任务。Tab 转到下一个字段，左、右方向键进行选择，Enter 创建。

![一个表单，字段有工作树名称、新分支、基础分支、打开方式、首个任务和准备命令。](../assets/manual/worktree-light.webp "“新建工作树标签页…”，以及它建议的名称。")

- “基础分支”是远程仓库的主分支；没有远程仓库时，是你当前所在的分支。
- “新分支”可以留空：分支就使用工作树的名称。
- “打开方式”并排显示 shell 和你已有的智能体，常用的排在前面。放不下时，“更多…”或空格键会打开完整列表。
- “首个任务”适用于 Claude Code、Codex 和 Gemini。其他智能体启动时不带任务。

一个标签页会显示 git 的进度；然后新标签页打开，任务开始。

## 在命令行上
{: #on-the-command-line}

```sh
ttb worktree new fix-login --agent claude --task "Fix the login redirect"
ttb worktree ls
ttb worktree rm fix-login --close-panes
```

`--branch`、`--from` 和 `--setup` 对应对话框的其他字段。`--no-setup` 跳过下面的脚本。

## 准备工作树
{: #get-a-checkout-ready}

仓库可以自带一个脚本 `.ttb/setup`，为新的工作树做好准备。它只在你同意后运行，内容改变后会再次征求同意。没有这个脚本时，对话框会根据锁文件建议合适的命令。

工作树建在仓库的 `.ttb/worktrees` 中。`.worktreeinclude` 中列出的被忽略文件会一并复制，可执行的 `.ttb/setup` 会先运行，运行时已设置 `TTB_ROOT_PATH`、`TTB_WORKTREE_PATH`、`TTB_WORKTREE_NAME` 和 `TTB_PORT`。

`TTB_PORT` 是属于这个工作树的十个端口号中的第一个，这样几个开发服务器可以同时运行：

```sh
#!/bin/sh
cp "$TTB_ROOT_PATH/.env" .env
echo "PORT=$TTB_PORT" >> .env
npm ci
```

## 任务完成后
{: #when-the-task-is-done}

在工作树中提交，然后像其他分支一样合并它的分支。

关闭这种工作树的最后一个标签页时，会询问是否移除它。未提交的内容保存在 `refs/ttb/trash/NAME` 下。

`ttb worktree rm` 作用相同。有未提交的内容时它会拒绝，除非加上 `--force`；分支会保留，除非已经合并。

要查看保留下来的内容，或把它取回来：

```sh
git show --stat refs/ttb/trash/fix-login
git branch fix-login-again refs/ttb/trash/fix-login
```
