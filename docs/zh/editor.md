# 编辑器
{: #the-editor}

编辑器很小，随时可用：足以不离开窗口就改好一行。如果你更想用自己的编辑器，ttb 可以在它的位置显示[你的 Neovim](neovim.md)。

![编辑器中的 TypeScript 文件，顶部是文件名以及保存、查找和替换按钮。](../assets/manual/editor-light.webp "编辑器中的文件，每个更改过的行都有标记。")

## 基本操作
{: #the-basics}

文件在一个小编辑器中打开：Ctrl-S 保存，Ctrl-Z 和 Ctrl-Y 撤销和重做，Ctrl-F 查找，Alt-Z 让长行换行。Shift 加方向键、拖动或双击进行选择，加上 Ctrl 则按词选择，Ctrl-A 全选；Ctrl-C 复制，Ctrl-X 剪切，直接输入则替换。

其他程序更改文件时，会重新读取；如果你已输入了内容，则会通知你，保存前也会先询问。

有未保存的内容时按 Escape，ttb 会提示并留在原处；再按一次 Escape 就放弃更改。下面的一切也都能在“全局搜索”中按名称找到，最常用的在右键菜单里。

## 移动
{: #get-around}

标题显示你位于哪个函数或类型中。“转到文件”也接受 `name:12` 和 `name:12:5`。Ctrl-G 转到某行或 `line:column`；Ctrl-T 按名称转到函数、类型或标题（根据行的样子查找，不依靠语言服务器；选择时会显示该位置）；Ctrl-] 转到匹配的括号。F3 和 Shift-F3 查找下一个和上一个。

在窗口中，光标位于编辑器内时，Ctrl-+、Ctrl-\- 和 Ctrl-0 只更改编辑器的文字，Ctrl 加滚轮则更改指针下方的那一个，范围为 50 到 300%。该值保存为 `editor_zoom`。

## 修改文字
{: #change-text}

Ctrl-R 替换下一个、全部或所选内容中的匹配项。Ctrl-/ 注释行，Alt-Up 和 Alt-Down 移动行，Alt-Shift-Down 复制行，Ctrl-K 删除行，Tab 和 Shift-Tab 调整缩进。合并行、排序、转换大小写和删除行尾空格都在“全局搜索”中。

Ctrl-D 选中单词，之后每按一次再选中下一个相同项；Ctrl-Alt-Up 和 Ctrl-Alt-Down 在上方或下方添加光标。输入、删除和粘贴在所有光标处同时进行。Esc 只留下一个。

## 查看你改了什么
{: #see-what-you-changed}

与 git 中已暂存的内容相比，行号旁的标记用绿色表示新增的行，蓝色表示更改的行，红色表示有行被删除。F7 和 Shift-F7 在各处更改间跳转。单击标记可查看原来的内容，并可恢复。

## 两个文件并排
{: #two-files-side-by-side}

Ctrl-\ 把同一个文件并排显示两次；再打开另一个文件，两半就各有各的文件。F6 或单击转到另一半，滚轮滚动指针下方的一半，Esc 关闭你所在的一半，其中的文件仍保持打开。

## 语言服务器
{: #language-servers}

如果安装了某种语言的服务器，它会随该语言的第一个文件启动，并在最后一个文件关闭一分钟后结束。出错的地方有下划线，数量显示在标题中，光标到达该行时，最后一行显示说明；“问题”（编辑器中按 F8）列出所有打开的文件中的问题。输入时和按 Ctrl-Space 时会给出名称：上、下方向键选择，Tab 或 Enter 采用，Esc 收起。调用函数时会显示参数。F12 或按住 Ctrl 单击转到定义，Shift-F12 列出使用之处，F1 说明它是什么，F2 在整个项目中重命名，Ctrl-.（或 Alt-.）提供修复方法，Shift-Alt-F 整理文件格式。Alt-Left 返回之前的位置，Alt-Right 再次前进。“转到项目中的名称…”在“全局搜索”中。这些只适用于这台电脑上的文件；`editor_lsp` 可将其关闭。ttb 不安装任何服务器，它会查找以下这些：

| 文件 | 服务器 |
|---|---|
| Rust | `rust-analyzer` |
| TypeScript、JavaScript | `typescript-language-server`，TypeScript 7 起也可以是 `tsc` |
| Python | `pyright-langserver` 或 `pylsp` |
| Go | `gopls` |
| C、C++ | `clangd` |
| Blood | `blood` |

如果没有反应，请看标题和状态行：*No language server for …* 表示启动 ttb 时的 `PATH` 里没有这个程序。安装它，然后重新打开文件。“问题”只统计已打开文件中的错误。

## 编码和换行符
{: #encoding-and-line-ends}

带或不带 BOM 的 UTF-8、UTF-16、GB18030（包括 GBK 和 GB2312）和 Windows-1252 都能读取，并按原编码写回，行尾也一样；“编码…”和“行尾”可以更改它们。`.editorconfig` 决定缩进、行尾空格和文件末尾的换行。“另存为…”（Alt-S）在覆盖文件前会询问。

## 交给智能体
{: #hand-it-to-an-agent}

右键单击有其中最常用的操作，还有“在文件面板中显示”和“交给智能体”，后者为该标签页中的智能体输入 `@file#L3-9`。
