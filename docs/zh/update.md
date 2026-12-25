# 更新和移除
{: #update-and-remove}

ttb 会自行更新。如果现在是 0.1.0，需要先手动替换一次程序文件。

ttb 在启动时和之后每六小时检查一次新版本，在后台下载并核对校验和。未经你同意，什么都不会安装：请在命令面板中选择“安装更新并重启窗口”，或使用设置末尾的“版本”。窗口会以新版本重新打开，**你的 shell 继续运行**。如果新版本打不开窗口，就换回旧版本。

在终端里：

```sh
ttb update --check   # 只检查
ttb update           # 下载、核对并安装
```

## 服务器继续运行
{: #the-server-goes-on}

服务器会继续以旧版本运行，直到你选择“重启服务器…”或运行 `ttb server restart`。在 Linux 和 macOS 上，这时**窗格里的一切都会继续运行**，包括全屏程序和智能体：服务器原地变成新版本，窗口自动重新连接。如果新文件无法运行，旧服务器会保留。在 Windows 上，或者服务器是 0.1.0 时，程序会结束：布局、文件夹和屏幕内容会恢复，每个窗格里是一个新的 shell。

在那之前，窗口和服务器的版本不同，这没有问题。这时 `ttb doctor` 会告诉你。

## 更新的设置
{: #settings-for-updates}

| 设置 | |
|---|---|
| `check_for_updates` | 设为 `false` 则从不自动检查 |
| `auto_download_updates` | 设为 `false` 则只通知你，适合按流量计费的网络 |
| `update_channel` | `stable`，或 `nightly`：有最新代码的构建时就使用它。这些构建没有经过正式版那样的测试 |
| `http_proxy` | 如 `http://127.0.0.1:7890` 或 `socks5://127.0.0.1:1080`，用于更新和 GitHub 页。未设置时，先采用 macOS 或 Windows 中设置的代理，再看 `HTTPS_PROXY` 和 `ALL_PROXY`。窗格里的程序使用它们自己的环境变量 |

检查更新时只向 GitHub 询问最新版本，不发送其他内容。这需要 `curl`。通过系统软件包安装的 ttb 从不会被替换：它只告诉你有新版本，更新由软件包管理器完成。

## 更新不了时
{: #when-it-doesnt-update}

- *updates need curl, which isn't here*：安装 `curl`。
- *doesn't match its checksum, so it was thrown away*：文件下载时损坏了。请再试一次。
- 在代理后面时，按上面所说设置 `http_proxy`。
- *can't replace*：程序所在的文件夹你没有写入权限。把它装到 `~/.local/bin`，或用当初安装的方式更新。

## 从 ttb59 迁移
{: #from-ttb59}

ttb 在 0.1.0 及之前叫 ttb59。你不需要手动做任何事：

- 新的服务器首次启动时，设置、布局、保存的屏幕内容和机器会移到 `~/.config/ttb` 和 `~/.local/state/ttb`，原处留下旧名称的链接。
- 正在运行的 ttb59 服务器会继续运行，ttb 会显示它的工作区。`ttb server restart` 把它变成新版本，窗格里的一切继续运行；只有 0.1.0 例外，它的程序会结束。
- 以 `TTB59_` 开头的变量仍然有效，`ttb59` 在窗格里仍可作为命令使用，智能体的钩子也继续工作。`ttb hooks install all` 会重新写入钩子。
- 钥匙串里的密码仍能找到。仓库的 `.ttb59/setup` 和 `.ttb59/worktrees` 中的工作树继续可用。
- 另一台机器上可能还是 ttb59：在运行 `ttb machine install` 之前，ttb 会使用那边的 ttb59。

在 macOS 上，系统把它当作另一个应用，所以需要重新授予权限，并重新设为默认终端。

## 移除
{: #remove}

运行 `ttb hooks remove all` 和 `ttb server stop`，然后删除程序文件、`~/.config/ttb`（设置）和 `~/.local/state/ttb`（布局和保存的屏幕内容）。
