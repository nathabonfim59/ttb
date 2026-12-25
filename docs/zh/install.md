# 安装
{: #install}

Mac 请看[在 macOS 上](macos.md)，Windows 请看[在 Windows 上](windows.md)。

ttb 在 0.1.0 及之前叫 ttb59。[原有的内容会怎样](#from-ttb59)，见下文。

ttb 运行在 64 位 Linux 上：需要 glibc 2.34 或更高版本，处理器为 x86-64-v3（支持 AVX2，2013 年以后的大多如此）或 arm64。

```sh
v={{ site.version }}; f=ttb-$v-linux-x86_64.tar.gz       # 或 linux-arm64
curl -fLO https://github.com/nathabonfim59/ttb/releases/download/v$v/$f
curl -fLO https://github.com/nathabonfim59/ttb/releases/download/v$v/SHA256SUMS
sha256sum -c --ignore-missing SHA256SUMS
tar -xzf $f
install -Dm755 ttb-$v/ttb ~/.local/bin/ttb
ttb doctor
```

然后用 `ttb window` 打开窗口；只输入 `ttb`，则在当前终端里打开同样的内容。

![窗口里有一个位于 storefront 文件夹的 shell，旁边是空的侧边栏。](../assets/manual/first-light.webp "首次启动后的窗口，位于某个项目的文件夹。")

也有软件包，安装后会出现在桌面的菜单里：

```sh
sudo apt install ./ttb_*_amd64.deb              # Debian、Ubuntu
sudo pacman -U ttb-*-x86_64.pkg.tar.zst         # Arch
```

还有无需安装的 AppImage：赋予可执行权限后打开，就是一个窗口；在终端里运行，就是命令。它会把程序复制到 `~/.local/share/ttb/appimage`，因为窗口关闭后你的 shell 还要继续运行。

```sh
chmod +x ttb-*-linux-x86_64.AppImage && ./ttb-*-linux-x86_64.AppImage
```

arm64 对应的文件是 `linux-arm64`、`_arm64.deb` 和 `-aarch64.pkg.tar.zst`。

要自己构建，请看 [README](https://github.com/nathabonfim59/ttb#build)。

## 有则使用的程序
{: #programs-it-uses-when-they-are-there}

| 程序 | 用途 |
|---|---|
| `fc-match`（fontconfig） | 为窗口查找字体 |
| `git` | 更改、分支和工作树 |
| `ssh`、`sftp` | 其他机器 |
| `curl` | GitHub 页、更新 |
| `gh` | 用它的登录信息在 GitHub 页访问私有仓库 |
| `tar` | 更新 |
| `notify-send` | 窗口发出的通知 |

窗口在 Wayland 上运行，没有 Wayland 会话时使用 X11。标题栏由桌面绘制；像 GNOME 这样把标题栏留给程序的桌面，则由 `ttb` 绘制：拖动它移动窗口，双击占满整个屏幕，右键单击打开桌面的窗口菜单，拖动边缘和四角调整大小。要在 Wayland 会话中使用 X11（或 XWayland），请用 `WAYLAND_DISPLAY= ttb window` 启动。两者都没有时，`ttb` 可以在任意终端里使用。在 X11 上，字符来自键盘布局和重音键，也来自以 IBus 方式运行的输入法（例如中文或日文输入法），Fcitx 也支持这种方式。`XMODIFIERS=@im=none` 可停用输入法。

## 更新
{: #update}

ttb 会自行更新。如果现在是 0.1.0，需要先手动替换一次程序文件。

ttb 在启动时和之后每六小时检查一次新版本，在后台下载并核对校验和。未经你同意，什么都不会安装：请在命令面板中选择“安装更新并重启窗口”，或使用设置末尾的“版本”。窗口会以新版本重新打开，**你的 shell 继续运行**。如果新版本打不开窗口，就换回旧版本。

在终端里：

```sh
ttb update --check   # 只检查
ttb update           # 下载、核对并安装
```

服务器会继续以旧版本运行，直到你选择“重启服务器…”或运行 `ttb server restart`。在 Linux 和 macOS 上，这时**窗格里的一切都会继续运行**，包括全屏程序和智能体：服务器原地变成新版本，窗口自动重新连接。如果新文件无法运行，旧服务器会保留。在 Windows 上，或者服务器是 0.1.0 时，程序会结束：布局、文件夹和屏幕内容会恢复，每个窗格里是一个新的 shell。

| 设置 | |
|---|---|
| `check_for_updates` | 设为 `false` 则从不自动检查 |
| `auto_download_updates` | 设为 `false` 则只通知你，适合按流量计费的网络 |
| `update_channel` | `stable`，或 `nightly`：有最新代码的构建时就使用它。这些构建没有经过正式版那样的测试 |
| `http_proxy` | 如 `http://127.0.0.1:7890` 或 `socks5://127.0.0.1:1080`，用于更新和 GitHub 页。未设置时，先采用 macOS 或 Windows 中设置的代理，再看 `HTTPS_PROXY` 和 `ALL_PROXY`。窗格里的程序使用它们自己的环境变量 |

检查更新时只向 GitHub 询问最新版本，不发送其他内容。这需要 `curl`。通过系统软件包安装的 ttb 从不会被替换：它只告诉你有新版本，更新由软件包管理器完成。

## 从 ttb59 迁移
{: #from-ttb59}

ttb 在 0.1.0 及之前叫 ttb59。你不需要手动做任何事：

- 新的服务器首次启动时，设置、布局、保存的屏幕内容和机器会移到 `~/.config/ttb` 和 `~/.local/state/ttb`，原处留下旧名称的链接。
- 正在运行的 ttb59 服务器会继续运行，ttb 会显示它的工作区。`ttb server restart` 把它变成新版本，窗格里的一切继续运行；只有 0.1.0 例外，它的程序会结束。
- 以 `TTB59_` 开头的变量仍然有效，`ttb59` 在窗格里仍可作为命令使用，智能体的钩子也继续工作。`ttb hooks install all` 会重新写入钩子。
- 钥匙串里的密码仍能找到。仓库的 `.ttb59/setup` 和 `.ttb59/worktrees` 中的工作树继续可用。
- 另一台机器上可能还是 ttb59：在运行 `ttb machine install` 之前，ttb 会使用那边的 ttb59。

在 macOS 上，系统把它当作另一个应用，所以需要重新授予权限，并重新设为默认终端。

## 出问题时
{: #when-something-goes-wrong}

`ttb doctor` 检查安装情况。`ttb server logs` 显示服务器日志的末尾和日志的位置，如果发生过崩溃也会显示；旁边还有三份更早的日志。在服务器启动前设置 `TTB_LOG=debug`，会按名称记录每个请求；`TTB_LOG=off` 则什么都不记录。日志里绝不会有你输入的内容和程序的输出，但会有文件夹路径：转给别人之前请先看一遍。

## 卸载
{: #remove}

运行 `ttb hooks remove all` 和 `ttb server stop`，然后删除程序文件、`~/.config/ttb`（设置）和 `~/.local/state/ttb`（布局和保存的屏幕内容）。
