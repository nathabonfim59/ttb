# うまくいかないとき
{: #when-it-doesnt-work}

まずこれを実行してください。サーバーが動いているか、どの版か、設定がどこにあるか、どのエージェントにフックがあるかがわかります。

```sh
ttb doctor
```

## 開かない
{: #it-doesnt-open}

| 表示 | |
|---|---|
| *there is no display for a window here* | 素のコンソールか `ssh` の中です。`ttb` なら端末にワークスペースが出ます |
| *already inside a ttb pane* | もうペインの中にいます。`ttb window` で別のウィンドウが開きます |
| *no server is running* | `ttb server start`、または `ttb` だけ |
| *no TrueType monospace font found* | フォントを入れるか、`TTB_FONT` でファイルを示します |
| *must be a directory only you can open* | ソケットのフォルダーの権限が違います。`chmod 700` を実行します |

## 何かがおかしい
{: #something-looks-wrong}

- **更新のあと：** サーバーがまだ古い版かもしれません。「サーバーを再起動…」を選んでください。Linux と macOS では、プログラムは動き続けます。
- **設定が消えた：** [設定が効かないとき](settings.md#when-a-setting-does-nothing)を見てください。
- **端末の大きさが違う、キーを受け付けない：** ワークスペースは[ほかの場所で使用中](remote-workspaces.md#one-workspace-two-computers)です。「取り戻す」でここに戻ります。
- **GNOME でトレイアイコンが出ない：** AppIndicator 拡張機能が必要です。

## 内容から探す
{: #look-by-subject}

- [候補と補完が出ない](prompt.md#if-it-isnt-there)
- [キーが効かない](keys.md#a-key-does-nothing)
- [エージェントの状態が違う](hooks.md#check-that-it-works)
- [マシンに接続できない](remote.md#when-it-doesnt-connect)
- [転送したポートが開かない](ports.md#when-the-page-doesnt-open)
- [git に拒まれる](changes.md#when-something-is-in-the-way)
- [更新に失敗する](update.md#when-it-doesnt-update)
- [スマートフォンから入れない](phone.md#when-it-doesnt-work)

## ログ
{: #the-log}

`ttb server logs` はサーバーのログの末尾とその場所を表示します。クラッシュがあれば、それも表示します。古いログが三つ、同じ場所に残っています。

サーバーの起動前に `TTB_LOG=debug` を設定するとすべての要求が名前で記録され、`TTB_LOG=off` なら何も記録されません。入力した内容やプログラムの出力がログに入ることはありませんが、フォルダー名は入ります。人に渡す前に目を通してください。

## 報告する
{: #report-it}

「すべてを検索」の「問題を報告」で、[問題の一覧](https://github.com/nathabonfim59/ttb/issues)が開きます。何をして何が起きたかを書き、`ttb version` と `ttb doctor` の出力を添えてください。「ttb について」でバージョンをコピーできます。

自分の設定なしで試すには、ttb の外の端末で、設定用の空のフォルダーを使って始めます。今あるシェルは動き続けます。

```sh
TTB_CONFIG_DIR=$(mktemp -d) TTB_SOCKET=$(mktemp -d)/s ttb
```
