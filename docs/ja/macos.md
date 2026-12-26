# macOS で使う
{: #on-macos}

ttb は Apple シリコンまたは Intel の Mac の macOS 15 以降で、専用のウィンドウでも、どの端末の中でも動きます。

## インストール
{: #install}

リリースには、`ttb.app` の入った `ttb-VERSION-macos-arm64.app.zip` と、プログラムだけの `.tar.gz` があります。Intel の Mac 用は名前に `macos-x86_64` が入ります。アプリは Apple が知る開発者の署名を持たないため、ブラウザーで取得したものは macOS に拒否されます。`curl` なら拒否されません。

```sh
v=VERSION; f=ttb-$v-macos-arm64.app.zip       # Intel: macos-x86_64
curl -fLO https://github.com/nathabonfim59/ttb/releases/download/v$v/$f
curl -fLO https://github.com/nathabonfim59/ttb/releases/download/v$v/SHA256SUMS
shasum -a 256 --ignore-missing -c SHA256SUMS
unzip -q $f -d /Applications
ln -s /Applications/ttb.app/Contents/MacOS/ttb /usr/local/bin/ttb   # コマンドライン用。sudo が必要な場合もある
```

## キー
{: #keys}

Ctrl-Shift の代わりに Cmd を使うので、Ctrl は端末の中のプログラムがそのまま使えます。ここにないものは、[もう一つの表](keys.md)のキーの Ctrl-Shift を Cmd-Shift に読み替えてください。どのキーも[変更](keys.md#change-them)できます。ショートカットの `secondary` は、ここでは Cmd、ほかでは Ctrl を指します。

| | |
|---|---|
| すべてを検索 | Cmd-P |
| 新しいタブ、ペインを閉じる、タブを開き直す | Cmd-T、Cmd-W、Cmd-Shift-T |
| タブ 1～9、次、前 | Cmd-1～Cmd-9、Cmd-Shift-]、Cmd-Shift-[ |
| 右に分割、下に分割 | Cmd-D、Cmd-Shift-D |
| 次のペイン、前のペイン、方向で移動 | Cmd-]、Cmd-[、Cmd-Option-矢印 |
| ペインを拡大、全画面 | Cmd-Shift-Enter、Cmd-Enter |
| コピー、貼り付け、すべて選択 | Cmd-C、Cmd-V、Cmd-A |
| 検索、次、前 | Cmd-F、Cmd-G、Cmd-Shift-G |
| サイドバー、パネル、ファイル | Cmd-B、Cmd-J、Cmd-Shift-E |
| 文字サイズ | Cmd-+、Cmd-\-、Cmd-0 |
| スクロールバックを消去 | Cmd-K |
| 設定 | Cmd-, |
| 新しいエージェントのタブ、対応待ちの次のエージェント | Cmd-Shift-A、Cmd-Shift-U |
| 隠す、しまう | Cmd-H、Cmd-M |
| 終了（シェルは動き続ける） | Cmd-Q |

エディターと入力欄では、ほかの環境の Ctrl の役目を Cmd がします。Cmd-S で保存、Cmd-Z で元に戻します。Cmd クリックでリンクを開きます。

Option は、多くのキーボードでの `@` や `|` のように、キーボードにある記号を入力します。`"macos_option_as_alt": true` にすると、端末の中のプログラムには Alt として届きます。

## ほかとの違い
{: #what-is-different}

- macOS のほかの端末と同じく、シェルはログインシェルです。`~/.zprofile` と `~/.bash_profile` が読み込まれます。
- トレイアイコンはメニューバーに入ります。エージェントが待っていると、Dock のアイコンにも印が付きます。
- ウィンドウを閉じても（Cmd-Shift-W または赤いボタン）、ttb は Dock とメニューバーに残り、そこをクリックするとまた開きます。Cmd-Q で終了します。どちらの場合もシェルは動き続けます。
- パスワードはログインキーチェーンに入ります。
- 設定にフォントがなければ Menlo を使います。どのフォントにもない文字と絵文字は、システムが描きます。

## 既定の端末
{: #the-default-terminal}

「すべてを検索」の「ttb を既定の端末にする」を使うと、macOS はスクリプト（`.command`）、`ssh:` のアドレス、`x-man-page:` のアドレスを ttb.app で、それぞれ別のタブに開きます。Finder の「このアプリケーションで開く」は、これをしなくても使え、フォルダーにも使えます。アドレスは、マシンやページの単純な名前のときだけ開きます。

ttb.app の通知をクリックすると、その通知のペインが前に出ます。アプリを使わずプログラムだけで動かした場合、通知は「スクリプトエディタ」を通して表示され、クリックしても ttb では何も起きません。
