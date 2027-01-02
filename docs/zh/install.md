# 安装
{: #install}

Mac 请看[在 macOS 上](macos.md)，Windows 请看[在 Windows 上](windows.md)。

ttb 在 0.1.0 及以前叫 ttb59：见[你已有的东西会怎样](update.md#from-ttb59)。

ttb 运行在 64 位 Linux 上：需要 glibc 2.34 或更高版本，处理器为 x86-64-v3（支持 AVX2，2013 年以后的大多如此）或 arm64。

```sh
(
  set -e
  repo=https://github.com/nathabonfim59/ttb/releases
  url=$(curl -fsSL -o /dev/null -w '%{url_effective}' "$repo/latest")
  v=${url#"$repo/tag/v"}
  case "$v" in
    ''|*[!0-9.]*) echo "Could not find the latest ttb release." >&2; exit 1 ;;
  esac
  f=ttb-$v-linux-x86_64.tar.gz       # 或 linux-arm64
  u=$repo/download/v$v
  curl -fLO "$u/$f"
  curl -fLO "$u/SHA256SUMS"
  awk -v file="$f" '$2 == file' SHA256SUMS | sha256sum -c
  tar -xzf "$f"
  install -Dm755 "ttb-$v/ttb" "$HOME/.local/bin/ttb"
  ttb doctor
)
```

如果之后找不到 `ttb`，说明 `~/.local/bin` 不在你的 `PATH` 里：把它加进 shell 的启动文件，或者用完整路径调用程序。

然后用 `ttb window` 打开窗口；只输入 `ttb`，则在当前终端里打开同样的内容。

![窗口里有一个位于 storefront 文件夹的 shell，旁边是空的侧边栏。](../assets/manual/first-light.webp "首次启动后的窗口，位于某个项目的文件夹。")

接下来请看[第一步](first-steps.md)。

## 软件包
{: #packages}

也有软件包，安装后会出现在桌面的菜单里：

```sh
sudo apt install ./ttb_*_amd64.deb              # Debian、Ubuntu
sudo dnf install ./ttb-*.x86_64.rpm             # Fedora
sudo zypper install --allow-unsigned-rpm ./ttb-*.x86_64.rpm   # openSUSE
sudo pacman -U ttb-*-x86_64.pkg.tar.zst         # Arch
```

还有无需安装的 AppImage：赋予可执行权限后打开，就是一个窗口；在终端里运行，就是命令。它会把程序复制到 `~/.local/share/ttb/appimage`，因为窗口关闭后你的 shell 还要继续运行。

```sh
chmod +x ttb-*-linux-x86_64.AppImage && ./ttb-*-linux-x86_64.AppImage
```

arm64 对应的文件是 `linux-arm64`、`_arm64.deb`、`.aarch64.rpm` 和 `-aarch64.pkg.tar.zst`。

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

## Wayland 和 X11
{: #wayland-and-x11}

窗口在 Wayland 上运行，没有 Wayland 会话时使用 X11。标题栏由桌面绘制；像 GNOME 这样把标题栏留给程序的桌面，则由 `ttb` 绘制：拖动它移动窗口，双击占满整个屏幕，右键单击打开桌面的窗口菜单，拖动边缘和四角调整大小。

要在 Wayland 会话中使用 X11（或 XWayland），请用 `WAYLAND_DISPLAY= ttb window` 启动。两者都没有时，`ttb` 可以在任意终端里使用。

在 X11 上，字符来自键盘布局和重音键，也来自以 IBus 方式运行的输入法（例如中文或日文输入法），Fcitx 也支持这种方式。`XMODIFIERS=@im=none` 可停用输入法。
