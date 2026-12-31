# ワークツリー
{: #worktrees}

一つのフォルダーに二つのエージェントがいると、互いの作業を上書きします。git のワークツリーを使えば、作業ごとに専用のフォルダー、ブランチ、タブができます。リポジトリは一つのままです。

## ウィンドウで
{: #in-the-window}

**新しいワークツリーのタブ…** は、作業に専用のチェックアウトとブランチを用意します。ダイアログは、空いている名前、元にするブランチ、開くプログラムを提案します。エージェントに最初の作業を渡すこともできます。

![ワークツリー名、新しいブランチ、元のブランチ、開く方法、最初の作業、準備コマンドの欄があるフォーム。](../assets/manual/worktree-light.webp "「新しいワークツリーのタブ…」。名前は提案されたものです。")

- 「元のブランチ」はリモートの主ブランチです。リモートがなければ、今いるブランチです。
- 「新しいブランチ」は空でもかまいません。ブランチはワークツリーと同じ名前になります。
- 「開く方法」には、シェルと手元にあるエージェントが並び、よく起動するものが先に来ます。すべてが入りきらないときは、「もっと見る…」か Space で一覧が開きます。
- 「最初の作業」は Claude Code、Codex、Gemini で働きます。ほかのエージェントは作業なしで始まります。

タブに git の進み具合が出ます。それから新しいタブが開き、作業が始まります。

## コマンドラインで
{: #on-the-command-line}

```sh
ttb worktree new fix-login --agent claude --task "Fix the login redirect"
ttb worktree ls
ttb worktree rm fix-login --close-panes
```

`--branch`、`--from`、`--setup` は、ダイアログの残りの項目です。`--no-setup` は下のスクリプトを省きます。

## チェックアウトを準備する
{: #get-a-checkout-ready}

リポジトリには、新しいチェックアウトを準備するスクリプト `.ttb/setup` を入れておけます。これは同意するまで実行されず、内容が変わると再び同意を求めます。スクリプトがなければ、ダイアログはロックファイルに合うコマンドを提案します。

ワークツリーは、リポジトリの `.ttb/worktrees` に作られます。無視されているファイルのうち、`.worktreeinclude` に名前があるものは一緒にコピーされます。実行可能な `.ttb/setup` があれば、`TTB_ROOT_PATH`、`TTB_WORKTREE_PATH`、`TTB_WORKTREE_NAME`、`TTB_PORT` を設定して最初に実行します。

`TTB_PORT` は、このチェックアウトのための十個の番号の最初です。これで、いくつもの開発サーバーを同時に動かせます。

```sh
#!/bin/sh
cp "$TTB_ROOT_PATH/.env" .env
echo "PORT=$TTB_PORT" >> .env
npm ci
```

## 作業が終わったら
{: #when-the-task-is-done}

ワークツリーでコミットし、ほかのブランチと同じようにマージします。

このようなチェックアウトの最後のタブを閉じると、チェックアウトを削除するかを尋ねます。コミットしていなかったものは `refs/ttb/trash/NAME` に残ります。

`ttb worktree rm` も同じことをします。コミットしていないものがあれば、`--force` を付けない限り断ります。ブランチは、マージ済みでなければ残ります。

残されたものを見るには、または戻すには、次のようにします。

```sh
git show --stat refs/ttb/trash/fix-login
git branch fix-login-again refs/ttb/trash/fix-login
```
