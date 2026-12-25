# Windows で使う
{: #on-windows}

ttb は 64 ビットの Windows 10（1809 以降）と Windows 11 で動きます。x86-64-v3 のプロセッサー（AVX2、2013 年以降のほとんど）または arm64 が必要です。専用のウィンドウでも、どの端末の中でも使えます。

## インストール
{: #install}

リリースには `ttb-VERSION-windows-x86_64-setup.exe` があります。ttb を自分のアカウント用に `%LOCALAPPDATA%\Programs\ttb` へインストールし、スタートメニューに登録します。削除は「インストールされているアプリ」から行います。`--to FOLDER` で別のフォルダーを選び、`--quiet` で質問を省きます。署名されていないため、ブラウザーで取得したものは実行前に Windows が確認します。

arm64 では、名前に `windows-x86_64` ではなく `windows-arm64` が付いたファイルを使ってください。

または `ttb-VERSION-windows-x86_64.zip` を取得し、置いておきたい場所に展開して、PowerShell で `setup` を一度実行します。

```powershell
$v = 'VERSION'; $f = "ttb-$v-windows-x86_64.zip"; $to = "$env:LOCALAPPDATA\Programs"
curl.exe -fLO "https://github.com/nathabonfim59/ttb/releases/download/v$v/$f"
curl.exe -fLO "https://github.com/nathabonfim59/ttb/releases/download/v$v/SHA256SUMS"
(Get-FileHash $f).Hash.ToLower() + "  $f"; Select-String $f SHA256SUMS     # 二つが同じであること
mkdir -Force $to; tar.exe -xf $f -C $to
Rename-Item "$to\ttb-$v" ttb
& "$to\ttb\ttb.exe" setup
```

`setup` は、自分のアカウントだけを対象に、スタートメニュー、インストールされているアプリ、`PATH` に ttb を追加します。`--explorer` を付けると、フォルダーのメニューに「Open in ttb」も加わります。`ttb --register-explorer-menu` と `--unregister-explorer-menu` は、それだけを行います。プログラムは署名されていないため、ブラウザーで取得した zip は実行前に Windows が確認することがあります。

プログラムは二つあります。端末で使う `ttb.exe` と、コンソールなしでウィンドウを開く `ttbw.exe` です。

**ポータブル。** `ttb.exe` の隣に `data` という名前のフォルダーを置くと、設定、配置、ログはその中に収まります。

[Git for Windows](https://gitforwindows.org) を入れておくことをおすすめします。変更、ブランチ、ワークツリー、ファイル内の検索、ほかのマシンとのファイルのコピーに、付属のプログラムを使います。

## シェル
{: #shells}

新しいペインでは、PowerShell 7 があればそれが、なければ Windows PowerShell が始まります。「すべてを検索」では「新しいタブ」を別のシェルで開くこともでき、コマンドプロンプト、Git Bash、nushell、WSL の各ディストリビューションを選べます。いつも別のシェルで始めるには、次のようにします。

```json
{ "shell": { "program": "cmd" } }
```

プロンプト、フォルダー、候補、補完は、PowerShell、Git Bash、WSL の中で、ほかの環境と同じように働きます。コマンドプロンプトが伝えるのはフォルダーだけです。

## Windows の中の Linux
{: #linux-inside-windows}

WSL の各ディストリビューションは `wsl:NAME` という名前のマシンで、`ssh` は使いません。次を実行すると、

```powershell
ttb machine install wsl:Ubuntu
```

「wsl:Ubuntu に新しいワークスペース」で、その中でシェルを動かし続けられます。ファイル、変更、エージェントもそちら側のものになります。`ttb -m wsl:Ubuntu ls` などのコマンドも使えます。そのためのプログラムは zip に入っています。

## ほかとの違い
{: #what-is-different}

- キーは[表](using.md)のとおりですが、「新しいエージェントのタブ」は Ctrl-Alt-Shift-Insert、「表示どおりにコピー」は Ctrl-Alt-Insert です。AltGr のあるキーボードの多くでは、Ctrl-Alt と文字で記号が入力されるためです。
- `window_backdrop` は、[不透明でない](settings.md)ウィンドウの後ろの見え方を決めます。`mica`、`mica-alt`、`acrylic`、`blur`、`off` から選びます。最初の三つには Windows 11 が必要です。
- パスワードは資格情報マネージャーに入ります。
- ttb は Windows 自身の `ssh` を使います。Git のシェルから起動しても同じです。そのシェルでは Git 付属の ssh が優先されますが、それはときどき固まります。`SSH_AUTH_SOCK` が Git のエージェントを指しているときだけは Git のものを使い、応答しなくなれば ttb が起動し直します。
- Windows の `ssh` は接続を共有できないため、タブ、そのファイル、転送する各ポートが、それぞれサインインします。鍵、エージェント、ttb が保存したパスワードを使えば、気になりません。
- ワークツリーの準備スクリプトは Git の `sh` で動きます。
- 設定は `%APPDATA%\ttb`、配置、保存された画面、ログは `%LOCALAPPDATA%\ttb` にあります。
- 設定でフォントを指定しなければ、Cascadia Mono か Consolas を使います。Windows の絵文字フォントには国旗がありません。

## 更新
{: #update}

[ほかの環境](install.md#update)と同じです。Windows は実行中のプログラムのファイルを手放さないため、古いものは `.ttb-old-…` という名前で新しいものの隣に残り、あとの更新で消えます。

## 削除
{: #remove}

`ttb hooks remove all`、`ttb server stop`、`ttb setup --remove` を実行してから、フォルダーと上の二つのフォルダーを削除します。インストーラーを使った場合は、Windows の設定の「インストールされているアプリ」から削除します。その場合、上の二つは残ります。

## ビルド
{: #build}

Blood のコンパイルは Linux で行い、結果を Windows でリンクします。Linux で Blood 0.0.23 と LLVM 19 を使います。

```sh
BLOOD_CC=clang-19 scripts/windows-objects.sh objects
```

次に、LLVM と C++ ビルドツールのある Windows で `scripts/windows-link.ps1 objects bin` を実行します。
