# すべての設定
{: #all-settings}

`config.json` のキーを、[設定](settings.md)のページごとに並べています。行の残りは、ほかに何にできるかを示します。

## 外観
{: #appearance}

| キー | 既定 | |
|---|---|---|
| `theme_preset` | `"dark"` | 内蔵テーマ、または自分のテーマの名前 |
| `theme_follow_system` | `false` | ウィンドウで有効。`theme_preset_light` と `theme_preset_dark` を使う |
| `full_colors` | `true` | 16 色以外の 240 色もテーマから作り、ttb を動かしているほかの端末には 24 ビットの色を送る。`false` なら標準の色、端末には 256 色 |
| `terminal_colors` | | ttb を動かす端末ごとの設定（名前で指定）：`{"Apple_Terminal": "limited"}` または `"full"`。「この端末の色…」で変わる |
| `theme_legible_palette` | `true` | 背景に近すぎるプログラムの文字を見やすくする |
| `ansi_colors` | | テーマの色を一つずつ上書きする：`{"color1": "#ff5555"}`。`color0` から `color15` まで |
| `font_family`、`font_size` | 自動、`15` | ウィンドウのフォント。Ctrl-+ と Ctrl-\- で変えた大きさは、Ctrl-0 を押すかウィンドウを閉じるまで続く |
| `font_family_bold`、`font_family_italic` | フォント自身のもの | |
| `font_fallbacks` | `[]` | 最初のフォントにない文字のために順に試すフォント。その後は、その文字を持つインストール済みのフォントを使う。絵文字は、Noto Color Emoji のようなシステムの絵文字フォントか、ここで指定したもので、カラーになる |
| `line_height` | フォント自身のもの | 文字サイズの倍数、0.5～4 |
| `font_ligatures` | `false` | 対応するフォントで、`->` や `!=` を一つの記号として描く |
| `font_thicken` | `false` | 線を太くする。特に明るい文字向け |
| `font_features` | | OpenType の機能を四文字の名前で指定する：`{"zero": 1, "ss01": true}`。どれかを指定すると合字がオンになる。`calt`、`liga`、`clig` を `0` と指定した場合を除く |
| `gui_language` | `"en"` | ほかに `zh-CN`、`ja-JP`、`ru-RU`、`pt-BR`。長めのメッセージの一部とコマンドラインは英語のまま |
| `ui_style` | `"graphical"` | 端末のまわりの描き方：`graphical` はインターフェースのフォントで描き、`cells` は端末のように描く |
| `terminal_frame` | `true` | ウィンドウで有効。端末とファイルを角丸の面に載せる。オフにすると、隣にあるものまで広がる |
| `ui_font_family`、`ui_font_size` | システムのインターフェースのフォント、端末より少し小さく | 端末のまわりすべてのフォント。大きさは 12～24。開いたファイルは `font_family` のまま。行、ボタン、間隔は大きさに合わせて広がる |
| `startup_mode` | `"normal"` | または `maximized`、`fullscreen` |
| `remember_window_size` | `true` | |
| `window_opacity` | | 0.2～1。指定がなければテーマが決める |
| `window_backdrop` | `"auto"` | Windows と macOS で、不透明でないウィンドウの後ろの見え方。`off` は後ろにあるものをそのまま見せる。それ以外では、macOS はぼかし、Windows では `mica`、`mica-alt`、`acrylic`、`blur` を選べる |

## 端末
{: #terminal}

| キー | 既定 | |
|---|---|---|
| `cursor_style` | `"block"` | または `bar`、`underline` |
| `prompt_cursor_style` | `"follow"` | シェルのプロンプトでのカーソル：`block`、`bar`、`underline`、またはほかの場所と同じ |
| `cursor_blink` | `true` | ペインのプログラムが別に指定しないかぎり |
| `prompt_editor` | `true` | プロンプトの候補と色付け |
| `tab_completion`、`history_search` | `true` | Tab と Ctrl-R のメニュー |
| `per_pane_history` | `false` | bash、zsh、fish：新しいペインは履歴のコピーから始まり、そこで増えた分はペインを閉じると元の履歴に加わる |
| `copy_on_select` | `false` | |
| `smart_select` | `true` | ダブルクリックで、アドレスやパスの全体、または括弧や引用符の間を選択 |
| `word_separators` | 括弧、引用符、空白、タブ、`,` `:` `\|` `│` | `smart_select` がオフのときの単語の区切り |
| `copy_join_wrapped` | `false` | Claude Code からコピーするとき、端で折り返された行をつなぐ |
| `clipboard_trim_trailing_spaces` | `false` | コピー時 |
| `program_clipboard` | `true` | このマシンのプログラムが、テキスト (OSC 52) と画像 (OSC 5522) をクリップボードに入れてよい。別のマシンについては[こちら](remote-files.md#copying-from-there) |
| `smooth_scroll` | `true` | ウィンドウで有効。ホイールの一回分を少し時間をかけて動かす |
| `mouse_scroll_multiplier` | `1` | |
| `mouse_reporting` | `true` | オフ：ペインのプログラムにクリックもホイールも届かない |
| `mouse_hide_while_typing` | `true` | ウィンドウで有効 |
| `mouse_zoom_modifier` | `"none"` | ホイールで文字サイズを変えるキー：`ctrl`、`alt`、または `platform`（Ctrl） |
| `link_url` | `true` | Ctrl クリックでリンクを開く |
| `link_file_open` | `"internal"` | Ctrl クリックでファイルを開く方法：`internal`、`system`、`command` |
| `link_file_command` | | `command` のときのコマンド。例：`code --goto {path}:{line}:{column}`。リンクに行がなければ、行の要る部分は省かれる |
| `scrollback_limit` | `10000` | 行数。新しいペインから有効 |
| `install_cli_on_path` | `true` | ペインのプログラムが `ttb` を名前で見つけられる。`PATH` の最後に入るので、自分で入れたものが優先される |
| `macos_option_as_alt` | `false` | Mac で、Option を記号の入力ではなくプログラム用の Alt にする |

新しいペインで何を始めるかは、ファイルでだけ設定できます。

| キー | 既定 | |
|---|---|---|
| `shell` | ログインシェル | `{"program": "fish", "args": ["-l"]}`。`args` があると書いたとおりに起動し、シェル連携は付かない |
| `working_directory` | `{"strategy": "inherit"}` | 新しいタブが始まる場所：`inherit`、`home`、または `path` を添えた `custom` |
| `env` | `{}` | すべてのペインに追加する環境変数 |
| `custom_shells` | `[]` | 「すべてを検索」に加えるシェル：`[{"name": "Nix", "command": "nix develop"}]`。`/etc/shells` にあるものは最初から出る |

## タブとペイン
{: #tabs-and-panes}

| キー | 既定 | |
|---|---|---|
| `tab_bar_position` | `"left"` | `top` はサイドバーをなくし、タブを上の一列に置く |
| `new_tab_position` | `"after-current"` | または `end` |
| `new_tab_group_folder` | `true` | グループの中のタブから開いたタブは、`working_directory` の値にかかわらず、そのグループの最後のタブのフォルダーで始まる |
| `sidebar_auto_grouping` | `true` | オフ：固定グループにないタブを、一つの平らな一覧にする |
| `tab_group_activation` | `"recent"` | そのときグループが表示するタブ：最後に使ったもの、または `first` |
| `restore_session` | `true` | サーバーの起動時にタブを復元 |
| `restore_programs` | `true` | 再開方法を伝えるプログラム（[Program Resume Protocol](overview.md#programs-that-come-back)）を再び起動。root では、ファイルで `true` と書いたときだけ |
| `confirm_close` | `"when-busy"` | または `never`、`always` |
| `dim_inactive_panes` | `false` | |
| `focus_follows_mouse` | `false` | ウィンドウで有効 |
| `sidebar_collapsed`、`sidebar_columns` | `false`、`26` | |
| `right_panel_width`、`right_panel_visible`、`right_panel_tab` | `44`、`false`、`"info"` | 最後の状態のパネル。ページは `info`、`files`、`search`、`changes`、`github` のどれか |
| `files_show_hidden` | `false` | 「ファイル」と「検索」での、名前がドットで始まるファイル |
| `files_follow_open` | `true` | 「ファイル」が、前にあるファイルの上のフォルダーを開いて表示する |
| `files_drag_downloads` | `false` | 別のマシンのファイルをドラッグするとすぐにダウンロードし、ほかのプログラムに渡せるようにする |
| `files_join_folders` | `true` | フォルダーが一つだけのフォルダーを、`src/checkout` のように一行にまとめる |
| `files_sticky_folders` | `true` | 「ファイル」をスクロールしても、最初の行が入っているフォルダーが上に残る。五つまで |

## エージェント
{: #agents}

| キー | 既定 | |
|---|---|---|
| `sidebar_agents_switch` | `true` | サイドバーの下の「端末」と「エージェント」の切り替え |
| `sidebar_group_colors` | `true` | 固定したグループの `◆` の色。オフの間も色は保存されています |
| `sidebar_group_mark` | `"square"` | または `bar`、`fill`、`underline`。固定したグループの色を名前の行に示す方法。24 ビットカラーのない端末では `fill` は四角になる |
| `open_in_inbox` | `false` | エージェントの受信箱から始める |
| `restore_agent_sessions` | `true` | 再起動後にエージェントを再開 |
| `agent_launch` | | エージェントを起動するコマンド。例：`{"claude": "claude --model opus"}`。ペインのメニューの **現在の起動引数を既定にする** は、そこで動いているエージェントから取り込む |
| `agent_commands` | `{}` | エージェントに自分で付けた名前：`{"cc": "claude"}` |
| `hidden_agent_sessions` | `[]` | 一覧から外したセッションの ID |

## エディター
{: #editor}

| キー | 既定 | |
|---|---|---|
| `document_layout`、`document_ratio` | `"dock"`、`0.5` | ファイルを端末の横に置く。または `fill`。幅の割合は 0.2～0.8 |
| `editor_zoom` | `100` | エディターの文字の大きさ。端末の文字に対する割合で 50～300 %。ウィンドウで有効 |
| `editor_soft_wrap` | `false` | エディターで長い行を折り返す。Alt-Z で切り替え |
| `editor_markdown_preview` | `false` | Markdown を整形して開く |
| `editor_previews` | `true` | ツリーや検索での 1 回のクリックはプレビューだけで、次のファイルと入れ替わる。ダブルクリック、編集、「開いたままにする」で残る |
| `editor_git_gutter` | `true` | git と違う行に印を付ける |
| `editor_sticky_names` | `true` | 最初の行が入っている関数やクラスがファイルの上に残る。三つまで |
| `editor_neovim` | `false` | ここにインストールされた Neovim（0.10 以降）で、そのモードと自分の設定のままファイルを編集する。[Neovim](neovim.md) を参照 |
| `diff_view` | `"split"` | または `ribbons`、`unified` |
| `scm_tree_view` | `false` | 変更したファイルをフォルダーの下にまとめる |
| `scm_graph_expanded` | `false` | 変更の下の履歴 |

## 通知
{: #notifications}

| キー | 既定 | |
|---|---|---|
| `bell` | `"visual"` | または `none`、`audible`、`both` |
| `notify_on_command_finish` | `"unfocused"` | または `never`、`always` |
| `notify_threshold_secs` | `10` | これより短いコマンドは知らせない |
| `show_tray_icon` | `true` | エージェントが対応待ちだと知らせるアイコン。最後のウィンドウを閉じた後も残る |

## リモートマシン
{: #remote-machines}

| キー | 既定 | |
|---|---|---|
| `verify_host_keys` | `true` | オフ：`ssh` はマシンが示すどの鍵も受け入れる |
| `ssh_warn_on_close` | `false` | `ssh` 中のペインを閉じる前に確認 |
| `ssh_loopback_forward` | `true` | リモートワークスペースのポートを転送 |
| `remote_images` | `false` | `ssh` の先やリモートワークスペースのプログラムも[画像を表示](agents.md#pictures-an-agent-shows)できる。プログラムを次に起動したときから有効 |

## ショートカット
{: #shortcuts}

| キー | 既定 | |
|---|---|---|
| `keybinding_preset` | `"default"` | `tmux` はウィンドウで Ctrl-B をプレフィックスにする |
| `prefix` | `"ctrl-b"` | プレフィックス。Ctrl と文字一つ。端末でも有効 |
| `tab_group_shortcuts` | `false` | Alt-1～9 は前にあるグループの中で数え、Alt-Shift-1～9 はグループへ移る。番号は Alt を押している間に出る |
| `keybindings` | | [キー](keys.md#in-the-file)を参照 |

## 更新
{: #updates}

| 設定 | |
|---|---|
| `check_for_updates` | `false` なら自動では調べない |
| `auto_download_updates` | `false` なら知らせるだけ。従量制の回線向け |
| `update_channel` | `stable`、または最新のコードのビルド（あるとき）を使う `nightly`。こちらはリリースほどテストされていない |
| `http_proxy` | `http://127.0.0.1:7890` や `socks5://127.0.0.1:1080` など。更新と GitHub ページに使う。なければ macOS や Windows に設定されたプロキシ、次に `HTTPS_PROXY` と `ALL_PROXY` を使う。ペインの中のプログラムはそれぞれの環境変数に従う |

## モジュール
{: #modules}

| キー | 既定 | |
|---|---|---|
| `module_github` | `true` | パネルの [GitHub](github.md) タブ |
| `module_worktrees` | `false` | パネルの[ワークツリー](worktrees.md#the-page-of-all-worktrees)ページ |
| `worktrees_hint` | | `false` ではこのモジュールを勧めません。「今はしない」を選んだとき、リポジトリにあったワークツリーの数を ttb がここに書きます |
| `module_tailscale` | `false` | Tailscale ネットワークの[スマートフォン](phone.md#with-tailscale)と[マシン](remote.md#machines-in-your-tailscale-network) |
| `module_lsp` | `false` | エディターのファイル用の[言語サーバー](editor.md#language-servers)。これがない間は、古い名前の `editor_lsp` が有効 |

## 言語サーバー
{: #language-servers}

`language_servers` には、既定と違う言語ごとに項目を書きます。名前は `rust`, `typescript`, `python`, `go`, `cpp`, `blood` です。

```json
{
  "module_lsp": true,
  "language_servers": {
    "rust": { "settings": { "cargo": { "features": "all" } } },
    "python": { "server": "pylsp" },
    "go": { "on": false },
    "zig": { "command": "zls", "files": ["zig", "zon"] }
  }
}
```

| キー | 既定 | |
|---|---|---|
| `server` | `""` | 複数ある場合にどれを使うか。なければ最初に見つかったもの |
| `version` | `"installed"` | `PATH` にあるもの、または `2026-12-21` のような特定のバージョン。[設定のページ](editor.md#language-servers)でインストールする |
| `command` | `""` | 標準の代わりに使うコマンドと引数。シェルは通さない |
| `settings` | `{}` | サーバーの起動時と、サーバーが求めたときに送る |
| `on` | `true` | `false` ならこの言語ではサーバーを使わない |

ほかの名前は自分のサーバーになります。`command` と、対象の拡張子 `files` が必要で、ttb が知っているものより優先されます。

## 環境変数
{: #variables}

| | |
|---|---|
| `TTB_CONFIG_DIR` | 設定用の別のフォルダー |
| `TTB_SOCKET` | 別のサーバー。保存される状態はソケットの隣に入る |
| `TTB_UPDATE_URL` | リリースの別の取得元。構成は GitHub の API と同じ |
| `TTB_STATE` | 配置と保存された画面用の別のフォルダー |
