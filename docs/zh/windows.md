# 在 Windows 上
{: #on-windows}

ttb 支持 64 位的 Windows 10（1809 或更高版本）和 Windows 11，处理器为 x86-64-v3（支持 AVX2，2013 年以后的大多如此）或 arm64，可以使用自己的窗口，也可以在任意终端里运行。

## 安装
{: #install}

每个版本都提供 `ttb-VERSION-windows-x86_64-setup.exe`。它为你的账户把 ttb 安装到 `%LOCALAPPDATA%\Programs\ttb`，并在“开始”菜单中添加一项；要卸载，用“已安装的应用”。`--to FOLDER` 指定其他文件夹，`--quiet` 不询问任何问题。它没有签名，所以运行从浏览器下载的安装程序前，Windows 会询问。

在 arm64 上，请使用名称中带 `windows-arm64` 而不是 `windows-x86_64` 的文件。

也可以下载 `ttb-VERSION-windows-x86_64.zip`，解压到要长期存放的位置，然后运行一次 `setup`。在 PowerShell 中：

```powershell
$v = 'VERSION'; $f = "ttb-$v-windows-x86_64.zip"; $to = "$env:LOCALAPPDATA\Programs"
curl.exe -fLO "https://github.com/nathabonfim59/ttb/releases/download/v$v/$f"
curl.exe -fLO "https://github.com/nathabonfim59/ttb/releases/download/v$v/SHA256SUMS"
(Get-FileHash $f).Hash.ToLower() + "  $f"; Select-String $f SHA256SUMS     # 两者必须相同
mkdir -Force $to; tar.exe -xf $f -C $to
Rename-Item "$to\ttb-$v" ttb
& "$to\ttb\ttb.exe" setup
```

`setup` 把 ttb 加入“开始”菜单、已安装的应用和你的 `PATH`，只对你的账户生效。加上 `--explorer`，文件夹的菜单里还会有 *Open in ttb*；`ttb --register-explorer-menu` 和 `--unregister-explorer-menu` 只做这一件事。程序没有签名，所以运行从浏览器下载的 zip 中的程序前，Windows 可能会询问。

程序有两个：`ttb.exe` 用于终端，`ttbw.exe` 打开窗口而不带控制台。

**便携模式。** 如果 `ttb.exe` 旁边有名为 `data` 的文件夹，设置、布局和日志就都保存在里面。

建议安装 [Git for Windows](https://gitforwindows.org)：更改、分支、工作树、文件搜索，以及与其他机器互传文件，都要用到它的程序。

## Shell
{: #shells}

新窗格启动 PowerShell 7，没有时启动 Windows PowerShell。在“全局搜索”中用其他 shell“新建标签页”时，还可以选择命令提示符、Git Bash、nushell 和每个 WSL 发行版。要始终启动另一种：

```json
{ "shell": { "program": "cmd" } }
```

在 PowerShell、Git Bash 和 WSL 里，提示符、文件夹、建议和补全与其他系统上一样。命令提示符只会报告它所在的文件夹。

## Windows 里的 Linux
{: #linux-inside-windows}

每个 WSL 发行版都是一台名为 `wsl:NAME` 的机器，不需要 `ssh`。运行

```powershell
ttb machine install wsl:Ubuntu
```

之后，“在 wsl:Ubuntu 上新建工作区”会让 shell 在那里持续运行，文件、更改和智能体也都是那一边的。`ttb -m wsl:Ubuntu ls` 等命令同样可用。那边所需的程序已包含在 zip 中。

## 不同之处
{: #what-is-different}

- 按键与[表格](using.md)中的相同，只有“新建智能体标签页”是 Ctrl-Alt-Shift-Insert，“按显示内容复制”是 Ctrl-Alt-Insert：在许多带 AltGr 的键盘上，Ctrl-Alt 加字母会输入符号。
- `window_backdrop` 决定[不是完全不透明](settings.md)的窗口透出什么效果：`mica`、`mica-alt`、`acrylic`、`blur` 或 `off`。前三种需要 Windows 11。
- 密码保存在凭据管理器中。
- ttb 使用 Windows 自带的 `ssh`，即使是从 Git 的 shell 启动也一样；在那里 Git 自带的 ssh 排在前面，偶尔会卡住。只有当 `SSH_AUTH_SOCK` 指向 Git 的 ssh-agent 时才保留 Git 的 ssh，并在它停止响应时由 ttb 重新启动。
- Windows 的 `ssh` 不能共享连接，所以标签页、它的文件和每个转发的端口都各自登录。使用密钥、ssh-agent 或 ttb 保存的密码时，你不会察觉。
- 工作树的准备脚本在 Git 的 `sh` 中运行。
- 设置在 `%APPDATA%\ttb`；布局、保存的屏幕内容和日志在 `%LOCALAPPDATA%\ttb`。
- 设置中没有指定字体时，使用 Cascadia Mono 或 Consolas。Windows 的表情符号字体没有旗帜。

## 更新
{: #update}

与[其他系统](install.md#update)相同。Windows 不允许替换正在运行的程序，所以旧文件会以 `.ttb-old-…` 的名称留在新文件旁边，直到以后某次更新。

## 卸载
{: #remove}

运行 `ttb hooks remove all`、`ttb server stop`、`ttb setup --remove`，然后删除程序文件夹和上述两个文件夹。如果是用安装程序安装的，请使用 Windows 设置中的“已安装的应用”，它会留下那两个文件夹。

## 构建
{: #build}

Blood 在 Linux 上编译，结果在 Windows 上链接。在 Linux 上使用 Blood 0.0.23 和 LLVM 19：

```sh
BLOOD_CC=clang-19 scripts/windows-objects.sh objects
```

然后在装有 LLVM 和 C++ 生成工具的 Windows 上运行 `scripts/windows-link.ps1 objects bin`。
