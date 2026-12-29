# エージェントに ttb を操作させる
{: #let-agents-run-ttb}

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

## スキル
{: #the-skill}

`ttb skill install` は、これらのコマンドをエージェントに教えます。`ttb skill show` は、エージェントが読む内容を表示します。`ttb skill show commands` はすべてのコマンドとその JSON の一覧、`ttb skill show tasks` は作業の渡し方の説明です。

保存先は `~/.claude/skills` です。`--agent agents` を付けると、ほかのエージェントが見る `~/.agents/skills` になります。`--dir` でほかのフォルダーも指定できます。ttb を更新したら、もう一度インストールしてください。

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

すべては[コマンド](commands.md)にあります。

## 一度だけ選ぶ
{: #choose-once}

一か所で作業するスクリプトやエージェントは、毎回名前を書かなくて済みます。

```sh
ttb new ~/src/api --name api --use
ttb exec -- make test
ttb use api
ttb use none
```

選んだものは、コマンドを実行するプログラムのもので、それが終わると消えます。エージェントのコマンドがそれぞれ新しいシェルで動いても残り、二つのエージェントは別々に選べます。コマンドに書いたペイン、`--ws`、`-m` が優先されます。`--use` は `split` と `tab new` でも使え、`ttb use WS -m MACHINE` はマシンも選びます。

一つのシェルだけなら、`eval "$(ttb use api --export)"` が変数を設定します。

## Run、exec、send の使い分け
{: #run-exec-or-send}

- `run` は専用の端末でコマンドを始め、終わるまで待ちます。ビルドやテストに使います。`--keep` を付けると、端末はシェルの付いたタブとして残ります。
- `exec` は、開いているシェルで、そのフォルダーと変数のまま一行を実行し、出力だけを返します。シェルは bash、zsh、fish のどれかで、プロンプトにいる必要があります。そうでなければ、`exec` はペインが使用中だと知らせます。
- `send` は、そこで何が動いていても入力します。エージェント、REPL、ほかのマシンのシェルに使い、`capture` で結果を見ます。

## 何かを待つ
{: #wait-for-something}

| `--until` | |
|---|---|
| `waiting`、`working`、`done`、`idle` | そこのエージェントの状態 |
| `free` | コマンドが終わり、プロンプトが戻った |
| `exit` | ペインがなくなった |

複数はコンマで並べます。`--until` がなければ `waiting,done,exit` です。`--changed` は今の状態を無視するので、`send` の直後に使います。終了コードは、そうなったときに 0、`--timeout` が過ぎたときに 124、先にペインが終わったときに 1 です。

スクリプトで、開発サーバーを専用のペインに置く例です。

```sh
P=$(ttb split --v)                 # 新しいペインを表示する。例：%8
ttb send "$P" 'npm run dev' --enter
ttb capture "$P" --tail 20
ttb pane close "$P"
```
