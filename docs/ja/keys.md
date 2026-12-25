# キー
{: #keys}

端末では **Ctrl-B** を押して離し、続けてキーを押します。ウィンドウには専用のショートカットがあります。ウィンドウでも Ctrl-B を使うには、設定の「キー配列」を `tmux` にします。

| | Ctrl-B の後 | ウィンドウ |
|---|---|---|
| すべてを検索：すべての操作、タブ、ホスト | `Space` | Ctrl-Shift-P |
| 新しいタブ、ペインを閉じる | `c`、`x` | Ctrl-Shift-T、Ctrl-Shift-W |
| 閉じたタブを開き直す | `T` | Alt-Shift-T |
| 次のタブ、前のタブ | `n`、`p` | Ctrl-PageDown、Ctrl-PageUp |
| 最近のタブ。ウィンドウでは Ctrl を押したまま一覧をたどる | | Ctrl-Tab、Ctrl-Shift-Tab |
| タブ 1～9 | `1` … `9` | Alt-1 … Alt-9 |
| 右に分割、下に分割 | `%`、`"` | Ctrl-Shift-D、Ctrl-Alt-Shift-D |
| 次のペイン、前のペイン | `o`、`;` | Ctrl-Shift-]、Ctrl-Shift-[ |
| ペインを拡大 | `z` | Ctrl-Shift-Enter |
| ペインの大きさを変更 | `H` `J` `K` `L`、または Ctrl と矢印 | |
| ワークスペースを切り替え（[別のマシン](remote-workspaces.md#workspaces-over-there)も可）。Alt-1～Alt-9 で番号から選ぶ | `w` | Ctrl-Shift-O |
| スクロールバック内を検索 | `/` | Ctrl-Shift-F |
| パネル：ファイル、変更 | `e`、`g` | Ctrl-Shift-E、Ctrl-Shift-G |
| パネル：情報、検索、GitHub | `i`、`f`、`G` | |
| 対応待ちの次のエージェント | `a` | Ctrl-Shift-U |
| エージェントの受信箱、エージェントのかんばん | `A`、`B` | Ctrl-Shift-Y、Ctrl-Alt-Shift-Y |
| エージェントに[長いメッセージを書く](agents.md#writing-a-longer-message) | `M` | Ctrl-Shift-I |
| 設定 | `s` | Ctrl-, |
| 終了（シェルは動き続ける） | `d` | Ctrl-Shift-Q |

ウィンドウでは、プレフィックスだけを押すと 1 秒後にプログラムに届きます。ここで意味を持たないキーを続けた場合も、プログラムに届きます。

次のキーもあります。

| | Ctrl-B のあと | ウィンドウ |
|---|---|---|
| 隣のペイン | 矢印 | Alt と矢印 |
| 次、前のペインと入れ替え | `}`、`{` | |
| タブ、ワークスペースの名前を変更 | `,`、`$` | |
| 新しいワークスペース | | Ctrl-Shift-N |
| サイドバー、パネルの表示を切り替え | `b`、なし | Ctrl-Shift-B、Ctrl-Shift-J |
| 開いているファイルと端末を行き来 | `E` | Ctrl-Shift-. |
| 開いているファイル、問題 | | Ctrl-Shift-A、Ctrl-Shift-M |
| 上へ、下へスクロール | `[`、`]` | Shift-PageUp、Shift-PageDown |
| スクロールバックを消去 | | Ctrl-Shift-K |
| `ssh` のタブを再接続 | | Ctrl-Shift-R |
| 新しいエージェントのタブ | | Ctrl-Alt-Shift-A |
| 全画面 | | F11 |
| 文字の大きさ | | Ctrl-+、Ctrl-\-、Ctrl-0 |

キーのない行にも付けられます。下を見てください。Mac のキーは[別です](macos.md#keys)。

## キーを変える
{: #change-them}

「すべてを検索」の「キーボードショートカット…」は、すべてのショートカットを一覧にし、ウィンドウのものを変更します。行で Enter を押し、新しいキーを続けて四つまで押します。Esc で元のまま、Backspace でキーを外します。そのキーがほかで使われていれば、先に確認します。行で Ctrl-E を押すと既定に戻ります。「すべて既定に戻す…」は一覧の最後にあります。エージェントにもキーを割り当てられます。一覧の「エージェント：claude」か、`keybindings` の `"LaunchAgent:claude"` を使います。

![操作の一覧。それぞれにキー、またはダッシュが付いている。](../assets/manual/keys-light.webp "「キーボードショートカット…」。行で Enter を押し、新しいキーを押します。")

設定の「ショートカット」ページには「キー配列」があり、`tmux` にするとウィンドウでも Ctrl-B が使えます。`ctrl-a` のようなプレフィックス自体も、ここで決めます。

## ファイルで
{: #in-the-file}

ウィンドウでの操作のキーは、リストで書くと既定のキーを置き換え、空のリストにすると無効になります。リストではなく文字列で書くと、既定のキーに追加されます。続けて押すキーは、間に空白を入れます。

```json
{ "keybindings": { "NewTab": ["ctrl-shift-y"], "ScmSync": "ctrl-g s", "ToggleFullscreen": [] } }
```

操作の名前を知るには、「キーボードショートカット…」で一度キーを変えて、ファイルを見てください。

## ページの中のキー
{: #keys-inside-a-page}

- [パネル](panel.md#move-around)、[変更](changes.md)、[GitHub](github.md) では、文字一つがキーです。
- [エディター](editor.md)には専用のキーがあり、[Neovim](neovim.md) は自分のキーのままです。
- [受信箱](inbox.md#keys)には表があります。
- [ほかのマシンのファイル](remote-files.md#files)と[ポート](ports.md)にもあります。

## キーが効かないとき
{: #a-key-does-nothing}

- 前にあるプログラムが受け取ることがあります。たとえば、全画面のプログラムは Ctrl-V を受け取ります。
- ttb に届く前に、デスクトップが受け取ることがあります。デスクトップのキーボード設定を見てください。
- 端末で確実に届くのは、Ctrl-B に続くキーだけです。ウィンドウのショートカットはウィンドウのものです。
