# 在 macOS 上
{: #on-macos}

ttb 支持搭载 Apple 芯片或 Intel 处理器、运行 macOS 15 或更高版本的 Mac，可以使用自己的窗口，也可以在任意终端里运行。

## 安装
{: #install}

每个版本都提供包含 `ttb.app` 的 `ttb-VERSION-macos-arm64.app.zip`，以及只含程序的 `.tar.gz`；Intel Mac 对应的文件名里是 `macos-x86_64`。应用没有经过 Apple 认可的开发者签名，所以用浏览器下载时，macOS 会拒绝打开。用 `curl` 可以避免：

```sh
v=VERSION; f=ttb-$v-macos-arm64.app.zip       # Intel: macos-x86_64
curl -fLO https://github.com/nathabonfim59/ttb/releases/download/v$v/$f
curl -fLO https://github.com/nathabonfim59/ttb/releases/download/v$v/SHA256SUMS
shasum -a 256 --ignore-missing -c SHA256SUMS
unzip -q $f -d /Applications
ln -s /Applications/ttb.app/Contents/MacOS/ttb /usr/local/bin/ttb   # 供命令行使用，可能需要 sudo
```

## 按键
{: #keys}

Cmd 代替 Ctrl-Shift，这样 Ctrl 就留给终端里的程序。这里没有列出的操作，按[另一张表](keys.md)中的按键，把 Ctrl-Shift 换成 Cmd-Shift。所有按键都可以[更改](keys.md#change-them)；快捷键中的 `secondary` 在这里指 Cmd，在其他系统上指 Ctrl。

| | |
|---|---|
| 全局搜索 | Cmd-P |
| 新建标签页、关闭窗格、重新打开标签页 | Cmd-T、Cmd-W、Cmd-Shift-T |
| 标签页 1 到 9；下一个、上一个 | Cmd-1 到 Cmd-9；Cmd-Shift-]、Cmd-Shift-[ |
| 向右、向下拆分 | Cmd-D、Cmd-Shift-D |
| 下一个、上一个窗格；按方向切换 | Cmd-]、Cmd-[；Cmd-Option-方向键 |
| 放大窗格、全屏 | Cmd-Shift-Enter、Cmd-Enter |
| 复制、粘贴、全选 | Cmd-C、Cmd-V、Cmd-A |
| 查找、下一个、上一个 | Cmd-F、Cmd-G、Cmd-Shift-G |
| 侧边栏、面板、文件 | Cmd-B、Cmd-J、Cmd-Shift-E |
| 字号 | Cmd-+、Cmd-\-、Cmd-0 |
| 清除回滚内容 | Cmd-K |
| 设置 | Cmd-, |
| 新建智能体标签页、下一个需要你的智能体 | Cmd-Shift-A、Cmd-Shift-U |
| 隐藏、最小化 | Cmd-H、Cmd-M |
| 离开，shell 继续运行 | Cmd-Q |

在编辑器和文本框里，Cmd 的作用相当于其他系统上的 Ctrl：Cmd-S 保存，Cmd-Z 撤销。按住 Cmd 单击可打开链接。

Option 用来输入键盘上的符号，例如许多键盘上的 `@` 或 `|`。设置 `"macos_option_as_alt": true` 后，它对终端里的程序来说就是 Alt。

## 不同之处
{: #what-is-different}

- shell 是登录 shell，与这里的其他终端一样，所以 `~/.zprofile` 和 `~/.bash_profile` 会生效。
- 托盘图标是菜单栏里的一项；有智能体在等待时，程序坞中的图标上也会出现标记。
- 关闭窗口（Cmd-Shift-W 或红色按钮）后，ttb 仍留在程序坞和菜单栏里，单击即可重新打开。Cmd-Q 退出 ttb；无论哪种方式，shell 都继续运行。
- 密码保存在“登录”钥匙串中。
- 设置中没有指定字体时使用 Menlo。所有字体都缺少的字符以及表情符号由系统绘制。

## 默认终端
{: #the-default-terminal}

“全局搜索”中的“将 ttb 设为默认终端”会让 macOS 用 ttb.app 打开脚本（`.command`）、`ssh:` 地址和 `x-man-page:` 地址，每个都有自己的标签页。访达里的“打开方式”不设置也能用，对文件夹同样有效。地址只有在是单纯的机器名或手册页名时才会打开。

单击 ttb.app 的通知，会把相关窗格带到最前面。脱离应用单独运行的程序通过“脚本编辑器”显示通知，单击这种通知不会有任何反应。
