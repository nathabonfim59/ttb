# Neovim
{: #neovim}

“设置”的“编辑器”中的“用您的 Neovim 编辑文件”（`editor_neovim`）用你自己的 Neovim 代替编辑器的文本区域，带有你的 `init.lua`、插件和按键，在终端和窗口中都可以用。显示 ttb 的电脑上需要有 Neovim 0.10 或更高版本。ttb 先在 `PATH` 中查找，再到各个包管理器的安装位置查找：Homebrew、MacPorts、Nix、Snap、`bob` 和 `~/.local/bin`；在 Windows 上则是 `Program Files\Neovim`、`AppData\Local\Programs\Neovim`、Scoop 和 Chocolatey。

![窗口中的 Neovim，两个文件并排，其中一个选中了三行。](../assets/manual/neovim-light.webp "编辑器的位置换成了你自己的 Neovim，这里并排打开两个文件。")

## 启用
{: #switch-it-on}

1. 检查版本：`nvim --version` 必须是 0.10 或更新。
2. 打开设置，转到“编辑器”，打开“用你的 Neovim 编辑文件”。
3. 从面板打开一个文件。它现在就在 Neovim 里。

想恢复 ttb 的编辑器，再把它关掉即可。两边的文件是一样的。

## 相同和不同之处
{: #what-is-the-same-and-what-isnt}

- **文件：**顶部的名称保留，`●` 表示未保存。在 ttb 任何地方打开的文件，都会在这里打开并转到相应的行；`:e` 增加一个名称，`:q`、`:wq` 和 `:bd` 去掉一个。`:qa` 关闭全部。`:q` 不会丢失未保存的文本，`:q!` 会。
- **按键：**全部是 Neovim 的，只有窗口的快捷键（设置中的“快捷键”可查看和更改）和终端里的 Ctrl-B 除外：按两次 Ctrl-B 才是 Neovim 自己的。Ctrl-S 用于保存，除非你给它设了别的含义。在窗口中，它能区分终端无法区分的按键，如 Ctrl-I 和 Tab。
- **ttb 的其他功能**对它的文本同样有效：“转到行”“替换”、注释、排序和“全局搜索”中的其他操作，以及把所选内容交给智能体。`u` 撤销这些操作。
- **剪贴板：**`"+` 和 `"*` 就是窗口的剪贴板。设置 `vim.o.clipboard = "unnamedplus"` 后，Neovim 的所有操作都使用它。
- **其他机器上的文件**由 ttb 读取和保存，所以那边不需要 Neovim。Neovim 启动的语言服务器和其他程序看不到这些文件。
- **语言服务器**是你在 Neovim 中设置的那些。ttb 不会为它启动任何服务器。
- **未保存的文本：**如果 Neovim 自行退出，你输入的内容会出现在 ttb 自带的编辑器里，尚未保存；“重新启动 Neovim”在“全局搜索”中。如果 ttb 被关闭或强行结束，内容在 Neovim 的交换文件里，再次打开该文件时会询问是否恢复。其他机器上的文件没有交换文件。
- **不在 Neovim 中：**图片、字节、更改和预览仍由 ttb 显示。多个光标和“两半”属于我们的编辑器；Ctrl-\ 在那里归 Neovim 使用，它有自己的窗口（`:vsplit`）。

## 启动不了时
{: #when-it-doesnt-start}

ttb 会在状态行说明原因，并用自己的编辑器打开文件。常见原因是 Neovim 早于 0.10，或者不在 ttb 查找的位置：这时请在 `~/.local/bin` 里放一个指向它的链接。如果是插件的原因，在 shell 里运行 `nvim --clean` 就能知道 Neovim 本身是否正常。
