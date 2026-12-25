# コーディングエージェントとスクリプト
{: #coding-agents-and-scripts}

ttb がすることは、すべてコマンドです。だから、エージェントに代わりにさせることができます。あるエージェントが、ペインを開き、その中でサーバーやビルドを動かし、ほかのエージェントに作業を渡し、終わるか質問が出るまで待ち、画面を読んで答えます。その様子はすべてウィンドウに見え、どのペインにも自分で入力できます。

```sh
ttb skill install      # エージェントにコマンドを教える
```

あとは自分の言葉で頼みます。「ログイン後の遷移先を直す作業を、専用のワークツリーで Codex にさせて。終わったら教えて。」すると、エージェントは次のように実行します。

```sh
ttb worktree new fix-login --agent codex --task "Fix the login redirect" --json
ttb wait %7 --until waiting,done --timeout 1800   # 質問があるか、終わった
ttb capture %7 --tail 30                          # 画面にあるもの
ttb send %7 'Back to where they came from' --enter
```

## コマンド
{: #the-commands}

どのコマンドにも `--json` が使えます。ペインの中では `$TTB_PANE` と `$TTB_WS` が既定値になります。

```sh
ttb run -- make lint                 # 専用の端末で実行し、コマンドの終了コードで終わる
ttb exec %3 -- npm test              # 開いているペインのプロンプトで実行し、出力だけを表示
ttb send %3 'yes' --enter            # ペインに入力する
ttb wait %3 --until done --timeout 600
ttb capture %3 --tail 40
ttb scope                            # これを実行しているワークスペース、グループ、タブ、ペイン
ttb events                           # 起きたことすべて。一行に一つの JSON オブジェクト
```

## 状態
{: #status}

`ttb agents` は動いているエージェントを一覧にします。サイドバーでは、作業中、待機中、完了のものに印が付きます。ウィンドウにはトレイアイコンもあり、エージェントが待っていると琥珀色になります。そのメニューにはエージェントが並び、クリックするとそのエージェントが表示されます。GNOME のトレイには AppIndicator 拡張機能が必要です。

何も設定しなければ、状態はエージェントの表示から判断します。スピナー、「esc to interrupt」の行、質問のメニューです。エージェントが報告する進捗バー（OSC 9;4）は作業中とみなします。これはよく当たる推測ですが、推測にすぎません。正確な状態を知るには、エージェントに報告させます。

```sh
ttb hooks install          # Claude Code
ttb hooks install codex    # 別のエージェント
ttb hooks install all      # 見つかったものすべて
ttb hooks remove all
ttb hooks ls               # インストール済み、古い版、なし
```

設定の「エージェントのフック…」でも同じことができます。別のマシンを開いたウィンドウと `ttb -m HOST hooks` では、向こうのエージェントが対象です。「古い版です」は、この版の ttb が書くフックが、ファイルにあるものと違うという意味です。

| エージェント | |
| --- | --- |
| Claude Code、Codex、Gemini、Qwen、Droid、Cursor、Copilot、Kimi、Vibe、Grok、Goose、Qoder、Qoder CN、CodeBuddy、Auggie、Crush、Antigravity、Pi、Oh My Pi、OpenCode 1、TraeCode、Empryo、Muse、jcode、Prime Agent 0.9 まで | フックあり |
| Aider、Amp、Hermes、Prime Agent 0.10 以降 | 画面から状態を判断 |

Claude Code、Codex、Gemini、Qwen、Copilot、Kimi、Vibe、Goose、CodeBuddy、Crush、Pi、OpenCode、jcode、Empryo、Muse、Prime Agent 0.9 のフックは、セッションの再開も含めて、実際のプログラムで試しました。ほかはアカウントが必要なため、ドキュメントをもとに書いたものです。OpenCode は、初めてプラグインを持ったときに自分のパッケージをインストールするので、次の起動は時間がかかります。「すべてを検索」には、過去のセッションがエージェント、経過時間、ブランチ、フォルダーと一緒に並び、Enter で続きを始めます。一覧は、エージェント自身の記録から読み込みます。対象は Claude Code、Codex、Gemini、Qwen、Qoder、CodeBuddy、Droid、Copilot、Kimi、Pi、Oh My Pi、Cursor（今いるフォルダーのもの）、OpenCode です。読み込みは、実際の Pi と OpenCode が書いたファイルで試しました。Gemini、Copilot、Kimi はファイル形式の説明に基づき、残りは一部が記憶に基づいています。セッションを別の形式で保存しているものは、何も表示されません。フックのあるそのほかのエージェントは、ttb に報告したあとでセッションが表示されます。セッションを報告したエージェントは、サーバーやコンピューターの再起動後に、その続きから動きます。

これはエージェント自身の設定ファイルに項目を追加し、すでにある内容はそのままにします。Pi、Oh My Pi、OpenCode には、代わりに小さな拡張ファイルを置きます。Codex と TraeCode は、新しいフックを実行する前に、信頼するかを尋ねます。

- **jcode** では、`config.toml` の `[hooks]` の表に、すでにあるコマンドと並べて、イベントごとに一行を加えます。jcode は全セッションのフックを一つのサーバーから実行し、どの端末のものかを伝えません。ttb は、セッションとフォルダーからペインを見つけます。同じフォルダーの新しい二つを区別できなければ、状態は画面から読み取ります。
- **Muse** はフックの環境変数を消すので、フックは Muse 自身の環境変数から自分のペインを探します。
- **Empryo** には、`EMPRYO_HOOK_ENV` で ttb の変数を渡すよう指示します。Empryo は Claude Code、Codex、Copilot のフックも実行し、それらの報告は Empryo のものとして扱います。
- **Prime Agent** は、0.9 の拡張機能についてはドキュメントがあります。書き直された 0.10 については、ドキュメントに記載がありません。

## 長いメッセージを書く
{: #writing-a-longer-message}

Ctrl-Shift-I、または Ctrl-B `M` で、前にいるエージェントに書くための入力欄が開きます。Enter で送信し、Ctrl-J、Alt-Enter、Shift-Enter で改行します。`@` はプロジェクトのファイルを、先頭の `/` はコマンドを指定します。コマンドは、エージェント自身のものと、プロジェクトと自分のコマンド用、スキル用のフォルダーにあるものです。ウィンドウに落としたファイルはそのパスに、貼り付けた画像は PNG のパスになります。元に戻す操作、単語ごとの移動、選択は、エディターと同じです。Esc は入力欄を閉じ、書いた内容をそのペイン用に残します。エージェントが何かを尋ねると、入力欄は自動で閉じるので、キーは質問に届きます。

![claude へのメッセージの入力欄。本文の下に、候補としてプロジェクトのファイルが出ている。](../assets/manual/message-light.webp "@ の後にプロジェクトのファイルが候補として出ます。")

## 画像とファイル
{: #pictures-and-files}

ウィンドウでは、エージェントのペインに画像を貼り付けると、一時フォルダーに保存され、そのパスがエージェントに渡されます。コピーしたスクリーンショットに多いビットマップと TIFF は、PNG になります。ペインに落としたファイルも、パスとして渡されます。ペインが ssh の中にあれば、先にすべてがそのマシンにコピーされます。フォルダーや大きなファイルも、パスを貼り付けたファイルも同じです。コピー先は、向こうの `~/.cache/ttb/pasted` にできる新しいフォルダーで、読めるのは自分だけです。1 週間より古いものは、次にコピーするときに ttb が削除します。

## 受信箱とかんばん
{: #the-inbox-and-the-board}

Ctrl-Shift-Y、または Ctrl-B `A` で、ワークスペースのタブの代わりにエージェントが並び、選んだものの端末がそのまま表示されます。待っているものが先で、最も長く待っているものが一番上です。その次に、まだ見ていない終わったターンが並びます。残りは **その他のエージェント** にあります。Ctrl-Alt-Shift-Y、または Ctrl-B `B` で、同じエージェントがかんばんとして表示されます。列は「待機中」「作業中」「完了」「休止中」「終了」です。

![受信箱。Currency column が許可を待ち、Webhook retries は完了している。右に前者の質問がある。](../assets/manual/inbox-light.webp "受信箱。一つのエージェントが許可を求め、一つは完了しています。")

![「待機中」「作業中」「完了」「休止中」「終了」の列があるかんばん。](../assets/manual/board-light.webp "同じエージェントをかんばんで見たところ。")

| キー | 働き |
| --- | --- |
| 上、下、`j`、`k` | 別のエージェント |
| 左、右、`h`、`l` | かんばんの別の列 |
| Enter | その端末に入力する。かんばんでは受信箱で開く |
| Esc | 一覧に戻る。一覧からはタブに戻る |
| `[`、`]` | 別のプロジェクト（サイドバーのグループ） |
| `/` | タイトル、エージェント、プロジェクト、質問を検索 |
| `m`、または Ctrl-Alt-Shift-U | 対応済みにする。新しいことが起きるとまた出る |
| `o` | その他のエージェントを表示、または折りたたむ |
| `b` | かんばんとの切り替え |

フックのあるエージェントが許可を待っているときは、何の許可を求めているかが表示されます。コマンド、ファイル、または質問です。`ttb agents --json` では `prompt` に入っています。

受信箱の端末では、Esc は一覧に戻るキーなので、エージェントには届きません。Ctrl-Shift-U は対応待ちの次のエージェントへ移ります。受信箱では、離れるエージェントを対応済みにもします。ステータス行の右端には、対応待ちのエージェントの名前か数が出ます。そこをクリックすると受信箱が開きます。設定の `open_in_inbox` をオンにすると、受信箱から始まります。

## スキル
{: #the-skill}

`ttb skill install` は、これらのコマンドをエージェントに教えます。`ttb skill show` は、エージェントが読む内容を表示します。`ttb skill show commands` はすべてのコマンドとその JSON の一覧、`ttb skill show tasks` は作業の渡し方の説明です。

## 作業ごとのチェックアウト
{: #a-checkout-per-task}

```sh
ttb worktree new fix-login --agent claude --task "Fix the login redirect"
ttb worktree ls
ttb worktree rm fix-login --close-panes
```

ウィンドウでは、**新しいワークツリーのタブ…** のダイアログで同じことができます。**新しいエージェントのタブ**（Ctrl-Alt-Shift-A）は、最後に使ったエージェントを起動します。**エージェントのセッションを右にフォーク** とその仲間は、フォークをペインの隣に置きます。

ワークツリーは、リポジトリの `.ttb/worktrees` に作られます。無視されているファイルのうち、`.worktreeinclude` に名前があるものは一緒にコピーされます。実行可能な `.ttb/setup` があれば、`TTB_ROOT_PATH`、`TTB_WORKTREE_PATH`、`TTB_WORKTREE_NAME`、`TTB_PORT` を設定して最初に実行します。
