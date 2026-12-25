# 状態とフック
{: #status-and-hooks}

何も設定しなければ、状態はエージェントの表示から判断します。スピナー、「esc to interrupt」の行、質問のメニューです。エージェントが報告する進捗バー（OSC 9;4）は作業中とみなします。これはよく当たる推測ですが、推測にすぎません。正確な状態を知るには、エージェントに報告させます。

```sh
ttb hooks install          # Claude Code
ttb hooks install codex    # 別のエージェント
ttb hooks install all      # 見つかったものすべて
ttb hooks remove all
ttb hooks ls               # インストール済み、古い版、なし
```

設定の「エージェントのフック…」でも同じことができます。別のマシンを開いたウィンドウと `ttb -m HOST hooks` では、向こうのエージェントが対象です。「古い版です」は、この版の ttb が書くフックが、ファイルにあるものと違うという意味です。

これはエージェント自身の設定ファイルに項目を追加し、すでにある内容はそのままにします。Pi、Oh My Pi、OpenCode には、代わりに小さな拡張ファイルを置きます。Codex と TraeCode は、新しいフックを実行する前に、信頼するかを尋ねます。

すでに動いているエージェントには見えないことがあります。起動し直してください。

## 働いているか確かめる
{: #check-that-it-works}

```sh
ttb hooks ls       # エージェントごとに、導入済み、古い、なし
ttb agents         # 動いている各エージェントが今していること
```

`ttb agents` は、フックのないエージェントを示します。入れてあるのに状態が変わらないときは、次を確かめてください。

- エージェントは ttb のペインで動いている必要があります。ほかの場所では、フックは何もしません。
- *is not plain JSON, so I left it alone*：エージェントの設定にコメントか誤りがあります。ttb はそのようなファイルに触れません。直すか、フックを手で加えてください。
- `outdated`：エージェントの名前を付けて `ttb hooks install` をもう一度実行します。

## 対応するエージェント
{: #which-agents}

| エージェント | |
| --- | --- |
| Claude Code、Codex、Gemini、Qwen、Droid、Cursor、Copilot、Kimi、Vibe、Grok、Goose、Qoder、Qoder CN、CodeBuddy、Auggie、Crush、Antigravity、Pi、Oh My Pi、OpenCode 1、TraeCode、Empryo、Muse、jcode、Prime Agent 0.9 まで | フックあり |
| Aider、Amp、Hermes、Prime Agent 0.10 以降 | 画面から状態を判断 |

Claude Code、Codex、Gemini、Qwen、Copilot、Kimi、Vibe、Goose、CodeBuddy、Crush、Pi、OpenCode、jcode、Empryo、Muse、Prime Agent 0.9 のフックは、セッションの再開も含めて、実際のプログラムで試しました。ほかはアカウントが必要なため、ドキュメントをもとに書いたものです。OpenCode は、初めてプラグインを持ったときに自分のパッケージをインストールするので、次の起動は時間がかかります。

## 特別な点のあるエージェント
{: #agents-with-peculiarities}

- **jcode** では、`config.toml` の `[hooks]` の表に、すでにあるコマンドと並べて、イベントごとに一行を加えます。jcode は全セッションのフックを一つのサーバーから実行し、どの端末のものかを伝えません。ttb は、セッションとフォルダーからペインを見つけます。同じフォルダーの新しい二つを区別できなければ、状態は画面から読み取ります。
- **Muse** はフックの環境変数を消すので、フックは Muse 自身の環境変数から自分のペインを探します。
- **Empryo** には、`EMPRYO_HOOK_ENV` で ttb の変数を渡すよう指示します。Empryo は Claude Code、Codex、Copilot のフックも実行し、それらの報告は Empryo のものとして扱います。
- **Prime Agent** は、0.9 の拡張機能についてはドキュメントがあります。書き直された 0.10 については、ドキュメントに記載がありません。

## 自分で通知を出す
{: #notifications-of-your-own}

どのプログラムも、出力するだけで通知を送れます。エージェントの通知と同じように表示されます。

```sh
printf '\033]777;notify;Backup;It is done\007'
```
