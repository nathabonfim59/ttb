# 用 SSH 连接
{: #connect-with-ssh}

ttb 使用你自己的 `ssh`，所以密钥、ssh-agent 和 `~/.ssh/config` 都与平时一样。

## 连接
{: #connect}

在“全局搜索”中输入 `me@host`、`me@host:2222`，或已保存的机器、`~/.ssh/config` 中的机器的名称。这会在新标签页中打开 `ssh`。

```sh
ttb machine add devbox me@10.0.0.5:2222 -- -J jump   # -- 之后是 ssh 的选项
ttb machine ls
ttb machine rm devbox
```

它们保存在 `~/.config/ttb/servers.json` 中。

## Tailscale 网络中的机器
{: #machines-in-your-tailscale-network}

在设置的“模块”中打开“Tailscale”后，它的页面会列出你网络中的其他机器。有 SSH 服务器响应的机器也会出现在“新建标签页…”菜单和“全局搜索”中。第一次连接时，ttb 会询问你在那里的用户名，然后保存这台机器并连接。

“无 ssh”表示端口 22 没有响应：请打开那台机器的 SSH 服务器。“离线”的机器已关机，或没有连接到 Tailscale。

## 保存机器
{: #save-a-machine}

“全局搜索”中的 **SSH 机器…**打开设置中的“远程机器”：上面是已保存的机器，下面是对所有连接生效的设置。单击一台机器会打开它的页面，其中有[它的端口](ports.md#ports-of-a-machine)。那里的“编辑…”打开表单：地址、密钥、跳板机、代理、登录方式等。“更多”用于连接、复制和删除。“所有机器”包含共用的端口和选项，“从 ~/.ssh/config 导入…”导入其中的内容。

![设置中的“远程机器”：devbox 已连接，有一个端口未打开；“所有机器”有一个端口。下面是添加或导入机器的行，以及所有连接的设置。](../assets/manual/machines-light.webp "远程机器")

`ssh` 标签页菜单中的**编辑或保存此 SSH 机器…**打开当前所在机器的表单。

表单开头是大多数机器需要的内容，其余的在“更多选项”（Ctrl-O）里。表单中的“测试”（Ctrl-T）在保存前试连机器，使用单独的连接：它会告诉你登录花了多长时间，或者卡在了哪里。所有内容都以 `ssh` 选项的形式保存在 `servers.json` 中；其中绝不会有密码。

在表单中可以用左、右方向键从 `~/.ssh` 里选择密钥。“密码”和“密钥的口令”在输入时是隐藏的，Ctrl-R 显示它们。它们会存入钥匙串，见[下文](#passwords)；密码只会交给那台机器，不会交给跳板机。“测试”使用屏幕上当前的内容，此时什么都还没有保存。

![一台机器的表单：名称、主机、用户、端口、密码、密钥、跳板机等，还有“测试”和“保存”按钮。](../assets/manual/form-light.webp "一台机器的表单。")

## 那边的 shell
{: #the-shell-there}

ttb 在那边启动你的登录 shell（bash、zsh 或 fish），并加上与本机相同的功能，所以 `ssh` 标签页也会显示文件夹和退出码，并具有提示符处的各种功能。脚本放在临时文件夹里，shell 读完后就会删除。你自己指定的命令、隧道或 `RemoteCommand` 保持不变。如果设备的 `ssh` 只接受普通登录，请在机器的表单中把“Shell 集成”设为 `否`。“登录后运行”是那边的 shell 最先运行的一行命令。

## 密码
{: #passwords}

`ssh` 需要密码或密钥的口令时，ttb 会询问，并可以把它保存到桌面的钥匙串里（GNOME Keyring、KWallet、KeePassXC，任何提供 Secret Service 的都行）。之后就直接使用，不再询问，`ttb -m devbox …` 也一样。如果密码不对，会再次询问。一次性验证码从不保存，也不会有任何内容写入文件。

```sh
ttb machine forget devbox      # 删除为它保存的密码；`machine rm` 也会这样做
```

你自己在 shell 里输入的 `ssh` 不受影响。此功能需要 OpenSSH 8.4 或更高版本。

## 连接不上时
{: #when-it-doesnt-connect}

`ssh` 标签页的连接失败时，标签页会保留：Enter 重新连接，Ctrl-D 关闭。Ctrl-Shift-R 随时可以重新连接。

- 表单中的“测试”显示 `ssh` 说了什么。如果看到 `Permission denied`，说明密钥或密码不对；也请检查“用户”。
- 如果在 shell 里运行 `ssh NAME` 也失败，原因在你的 `ssh` 配置，而不在 ttb。
- *there is no keychain here*：你的桌面没有 ttb 可用的钥匙串。每次都会询问密码，或者改用密钥。

`ssh` 照常检查机器的密钥。`{"verify_host_keys": false}` 会关闭检查，这样中间的任何人都可以冒充那台机器。
