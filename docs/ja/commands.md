# コマンド
{: #commands}

`ttb` だけで、この端末にワークスペースが開きます。`ttb help` は、この一覧を短く表示します。

- **名前：** ペインは `%4`、タブは `@7`、ワークスペースは番号か名前です。ペインの中で省くと、今いるペインになります。
- **スクリプト用：** `--json` はオブジェクトを一つ、`-q` は何も表示しません。各オブジェクトの内容は `ttb skill show commands` にあります。
- **ほかの場所：** `-m MACHINE` は、どのコマンドも[ほかのマシン](remote-workspaces.md)で実行します。`--config-dir DIR` は別の設定を使います。
- **終了コード：** 0 は完了、1 は失敗、2 は意味をなさないコマンド、124 は時間切れです。`run` と `exec` は、実行したもののコードを渡します。

## 開く、表示する
{: #open-and-show}

| コマンド | |
|---|---|
| `ttb PATH...` | 各フォルダーのタブをウィンドウに開く。ウィンドウがなければ開く |
| `ttb attach [WS]` | この端末にワークスペース |
| `ttb window [WS]` | ウィンドウにワークスペース |
| `ttb ls` | ワークスペースと、それを表示しているもの |
| `ttb new [PATH] [--name NAME] [--open]` | シェルの付いたワークスペース |
| `ttb scope` | これが動いているワークスペース、グループ、タブ、ペイン |
| `ttb use [WS か %PANE]` | 以後のコマンドの対象を[選ぶ](scripts.md#choose-once)。`none` で取り消す |

## 実行する、読む
{: #run-and-read}

| コマンド | |
|---|---|
| `ttb run [--keep] [--cwd DIR] -- CMD...` | 専用の端末でコマンドを実行 |
| `ttb exec [%PANE] [--timeout SECS] -- LINE` | 開いているプロンプトで一行を実行 |
| `ttb send [%PANE] TEXT [--enter] [--key KEY]` | 文字か、`C-c`、`Escape`、`F5` のようなキーを入力 |
| `ttb send [%PANE] --stdin`、`--from-file PATH` | パイプかファイルの内容を入力 |
| `ttb capture [%PANE] [--tail N] [--scrollback] [--ansi]` | 画面の内容 |
| `ttb wait [%PANE] [--until STATE,...] [--changed] [--timeout SECS]` | [待つ](scripts.md#wait-for-something) |
| `ttb procs [%PANE]` | そのプロセスと、待ち受けているポート |
| `ttb events` | 起きたことを、一行に一つの JSON オブジェクトで |

## 並べる
{: #arrange}

| コマンド | |
|---|---|
| `ttb split [%PANE] --v` または `--h` | 下か右のペイン。`--ratio 0.3` で割合 |
| `ttb ws tree`、`new`、`rename`、`stop`、`rm`、`detach` | ワークスペース。`stop` は休止、`rm` はシェルを終える |
| `ttb tab ls`、`new`、`rename`、`move`、`sleep`、`close` | タブ |
| `ttb tab group @TAB... GROUP` | タブをグループに入れる。`none` で外す |
| `ttb tab select`、`wake`、`closed`、`reopen` | タブを前に出す、起こす、閉じたタブの一覧、閉じたタブを戻す |
| `ttb group ls`、`new`、`rename`、`move`、`fold`、`unfold`、`rm` | [サイドバー](sidebar.md#pinned-groups)のグループ。名前か ID で指定 |
| `ttb group color GROUP COLOR` | `red`、`yellow`、`green`、`cyan`、`blue`、`magenta`、`7fb4ca` のような色、または `none` |
| `ttb group folder GROUP DIR` | そのフォルダーのタブが自動で加わる。`none` でやめる |
| `ttb pane ls`、`state`、`close` | ペイン |
| `ttb pane focus`、`swap`、`resize`、`clear`、`restart`、`handled` | ウィンドウがペインに対して行うこと |
| `ttb pane move %PANE [--to %PANE --side SIDE]` | 別のペインの `left`、`right`、`up`、`down` の側へ、または自分だけのタブへ |

## エージェントとワークツリー
{: #agents-and-worktrees}

| コマンド | |
|---|---|
| `ttb agents` | 動いているエージェントと、していること |
| `ttb hooks ls`、`install`、`remove` | [正確な状態](hooks.md) |
| `ttb skill install`、`show` | これらのコマンドを[エージェントに教える](scripts.md#the-skill) |
| `ttb worktree new`、`ls`、`rm`、`clean`、`restore` | [作業ごとのチェックアウト](worktrees.md#on-the-command-line) |

## マシンとスマートフォン
{: #machines-and-the-phone}

| コマンド | |
|---|---|
| `ttb machine ls`、`add`、`rm` | [保存したマシン](remote.md) |
| `ttb machine install HOST` | 向こうに ttb を置く |
| `ttb machine ports [HOST]`、続けて `add`、`rm`、`on`、`off` | [接続するたびに開くポート](ports.md#ports-of-a-machine) |
| `ttb machine forward HOST PORT...` | [ポート](ports.md) |
| `ttb machine forget NAME` | そのパスワードをキーチェーンから消す |
| `ttb machine clipboard NAME on` または `off` | そのプログラムがここへコピーできるか |
| `ttb phone [--tailscale]`、`phone ls`、`phone rm NAME` | [スマートフォン](phone.md) |

## プログラム自体
{: #the-program-itself}

| コマンド | |
|---|---|
| `ttb doctor` | 状態を点検する |
| `ttb server start`、`stop`、`restart`、`status`、`logs` | サーバー。`stop` はすべてのシェルを終える |
| `ttb update [--check]` | [最新の版](update.md) |
| `ttb setup` | [Windows](windows.md#install) で、スタートメニューと `PATH` |
| `ttb version`、`ttb help` | |
