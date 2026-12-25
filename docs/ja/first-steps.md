# 最初の一歩
{: #first-steps}

インストールした直後から、離れても戻ってこられるワークスペースができるまでを説明します。キーは Linux と Windows のウィンドウのものです。Mac では Ctrl-Shift を Cmd に読み替えるか、[Mac の表](macos.md#keys)を見てください。

## 1. 開く
{: #1-open-it}

プロジェクトに移動して、ウィンドウを開きます。

```sh
cd ~/code/shop
ttb window
```

初回は、そのフォルダーのシェルが一つある `main` というワークスペースができます。デスクトップがない場合や、使い慣れた端末がよい場合は、`ttb` だけで、今いる端末に同じものが表示されます。そこでのショートカットはどれも、**Ctrl-B** を押して離し、続けてキーを押します。

## 2. タブと分割
{: #2-tabs-and-splits}

| | ウィンドウ | 端末 |
|---|---|---|
| 新しいタブ | Ctrl-Shift-T | Ctrl-B `c` |
| 右または下に分割 | Ctrl-Shift-D、Ctrl-Alt-Shift-D | Ctrl-B `%`、`"` |
| 隣のペインへ | Alt と矢印 | Ctrl-B と矢印 |
| 一つのペインをタブ全体に広げる、戻す | Ctrl-Shift-Enter | Ctrl-B `z` |
| ペインを閉じる | Ctrl-Shift-W | Ctrl-B `x` |

どれかのペインで `npm run dev` や `top` のような、動き続けるものを起動してください。プログラムが動いているペインを閉じようとすると、ttb はその名前を示して、先に確認します。

## 3. 閉じて、戻る
{: #3-close-it-and-come-back}

Ctrl-Shift-Q を押します（端末では Ctrl-B `d`）。ウィンドウは消えますが、プログラムは消えません。

```sh
ttb ls            # ワークスペースと、そのタブとペイン
ttb window        # 元の場所に戻る
```

ウィンドウの枠から閉じても同じですが、デスクトップにトレイがあれば、そこにアイコンが残ります。本当にすべてを終えるには、「すべてを検索」の「終了してサーバーも停止…」か `ttb server stop` を使います。

## 4. 何でも探す
{: #4-find-anything}

Ctrl-Shift-P（Ctrl-B と Space）で**すべてを検索**が開きます。欲しいものの一部を入力します。「分割」のような操作、タブ、エージェントのセッション、マシンなどです。どの操作にもキーが表示されるので、キーを覚えるのにも役立ちます。[検索について詳しく](search.md)。

## 5. ファイルを見る
{: #5-look-at-the-files}

Ctrl-Shift-E で[パネル](panel.md)が開き、プロジェクトのファイルが表示されます。Ctrl-Shift-G は git での変更です。Enter でファイルがエディターに開き、Ctrl-S で保存し、Escape でシェルに戻ります。

## 6. 自分に合わせる
{: #6-make-it-yours}

Ctrl-, で[設定](settings.md)が開きます。テーマ、フォント、言語は最初のページにあり、変更はすぐに見えます。

## 次に読むもの
{: #where-to-go-next}

- Claude Code や Codex などのエージェントを使う：[エージェント](agents.md)、次に[状態とフック](hooks.md)。
- サーバーで作業する：[SSH で接続](remote.md)、次に[向こうのワークスペース](remote-workspaces.md)。
- tmux を知っている：[キー](keys.md)に表があります。「キー配列」を `tmux` にすると、ウィンドウでも Ctrl-B が使えます。
- 何かおかしい：[うまくいかないとき](problems.md)。
