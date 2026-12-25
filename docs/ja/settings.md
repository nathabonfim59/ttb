# 設定
{: #settings}

以下のほとんどは「設定…」（ウィンドウでは Ctrl-,、端末では Ctrl-B `s`）で変更できます。ウィンドウでは左にページが並びます。クリックか、Tab と Shift-Tab で移り、入力するとすべてのページを検索します。関連する設定は一枚のカードにまとまっています。選択肢が二つか三つなら、使いたいものを押すか、Enter で次に進めます。それより多ければ、Enter で一覧が開き、Esc で戻ります。設定は `~/.config/ttb/config.json` に保存されます。どのキーも省略でき、編集するとすぐに反映されます。

変更したものには点が付きます。「変更したものだけ表示」でほかを隠し、行で Ctrl-E を押すと既定に戻ります。入力すると、設定をその働きやキーから、またキーボードショートカットも探せます。「フォント」には、このマシンにある端末向きのフォントが並びます。「別の名前…」でほかのものも指定できます。

![設定。左にページが並び、「外観」ページにテーマ、言語、フォントがある。](../assets/manual/settings-light.webp "Ctrl-, で設定が開きます。")

![設定に font と入力したところ。フォントに関するものがすべて、キーボードショートカットも含めて出ている。](../assets/manual/settings-typed-light.webp "入力すると、すべてのページを検索します。")

| キー | 既定 | |
|---|---|---|
| `theme_preset` | `"dark"` | 内蔵テーマ、または自分のテーマの名前 |
| `font_family`、`font_size` | 自動、`15` | ウィンドウのフォント。Ctrl-+ と Ctrl-\- で変えた大きさは、Ctrl-0 を押すかウィンドウを閉じるまで続く |
| `cursor_style` | `"block"` | または `bar`、`underline` |
| `gui_language` | `"en"` | ほかに `zh-CN`、`ja-JP`、`ru-RU`、`pt-BR`。長めのメッセージの一部とコマンドラインは英語のまま |
| `theme_follow_system` | `false` | ウィンドウで有効。`theme_preset_light` と `theme_preset_dark` を使う |
| `show_tray_icon` | `true` | エージェントが対応待ちだと知らせるアイコン。最後のウィンドウを閉じた後も残る |
| `ansi_colors` | | テーマの色を一つずつ上書きする：`{"color1": "#ff5555"}`。`color0` から `color15` まで |
| `prompt_cursor_style` | `"follow"` | シェルのプロンプトでのカーソル：`block`、`bar`、`underline`、またはほかの場所と同じ |
| `shell` | ログインシェル | `{"program": "fish", "args": ["-l"]}`。`args` があると書いたとおりに起動し、シェル連携は付かない |
| `working_directory` | `{"strategy": "inherit"}` | 新しいタブが始まる場所：`inherit`、`home`、または `path` を添えた `custom` |
| `env` | `{}` | すべてのペインに追加する環境変数 |
| `focus_follows_mouse` | `false` | ウィンドウで有効 |
| `mouse_reporting` | `true` | オフ：ペインのプログラムにクリックもホイールも届かない |
| `mouse_hide_while_typing` | `true` | ウィンドウで有効 |
| `mouse_zoom_modifier` | `"none"` | ホイールで文字サイズを変えるキー：`ctrl`、`alt`、または `platform`（Ctrl） |
| `smart_select` | `true` | ダブルクリックで、アドレスやパスの全体、または括弧や引用符の間を選択 |
| `word_separators` | 括弧、引用符、空白、タブ、`,` `:` `\|` `│` | `smart_select` がオフのときの単語の区切り |
| `clipboard_trim_trailing_spaces` | `false` | コピー時 |
| `theme_legible_palette` | `true` | 背景に埋もれる明るい色をずらす |
| `startup_mode` | `"normal"` | または `maximized`、`fullscreen` |
| `remember_window_size` | `true` | |
| `ssh_warn_on_close` | `false` | `ssh` 中のペインを閉じる前に確認 |
| `agent_commands` | `{}` | エージェントに自分で付けた名前：`{"cc": "claude"}` |
| `cursor_blink` | `true` | ペインのプログラムが別に指定しないかぎり |
| `font_ligatures` | `false` | 対応するフォントで、`->` や `!=` を一つの記号として描く |
| `font_thicken` | `false` | 線を太くする。特に明るい文字向け |
| `font_features` | | OpenType の機能を四文字の名前で指定する：`{"zero": 1, "ss01": true}`。どれかを指定すると合字がオンになる。`calt`、`liga`、`clig` を `0` と指定した場合を除く |
| `ui_style` | `"graphical"` | 端末のまわりの描き方：`graphical` はインターフェースのフォントで描き、`cells` は端末のように描く |
| `terminal_frame` | `true` | ウィンドウで有効。端末とファイルを角丸の面に載せる。オフにすると、隣にあるものまで広がる |
| `ui_font_family`、`ui_font_size` | システムのインターフェースのフォント、端末より少し小さく | 端末のまわりすべてのフォント。大きさは 12～24。開いたファイルは `font_family` のまま。行、ボタン、間隔は大きさに合わせて広がる |
| `font_family_bold`、`font_family_italic` | フォント自身のもの | |
| `font_fallbacks` | `[]` | 最初のフォントにない文字のために順に試すフォント。その後は、その文字を持つインストール済みのフォントを使う。絵文字は、Noto Color Emoji のようなシステムの絵文字フォントか、ここで指定したもので、カラーになる |
| `line_height` | フォント自身のもの | 文字サイズの倍数、0.5～4 |
| `window_opacity` | | 0.2～1。指定がなければテーマが決める |
| `bell` | `"visual"` | または `none`、`audible`、`both` |
| `dim_inactive_panes` | `false` | |
| `sidebar_auto_grouping` | `true` | オフ：固定グループにないタブを、一つの平らな一覧にする |
| `sidebar_agents_switch` | `true` | サイドバーの下の「端末」と「エージェント」の切り替え |
| `tab_bar_position` | `"left"` | `top` はサイドバーをなくし、タブを上の一列に置く |
| `sidebar_collapsed`、`sidebar_columns` | `false`、`26` | |
| `right_panel_width`、`right_panel_visible`、`right_panel_tab` | `44`、`false`、`"info"` | 最後の状態のパネル。ページは `info`、`files`、`search`、`changes`、`github` のどれか |
| `new_tab_position` | `"after-current"` | または `end` |
| `diff_view` | `"split"` | または `unified` |
| `document_layout`、`document_ratio` | `"dock"`、`0.5` | ファイルを端末の横に置く。または `fill`。幅の割合は 0.2～0.8 |
| `files_show_hidden` | `false` | 「ファイル」と「検索」での、名前がドットで始まるファイル |
| `scm_tree_view` | `false` | 変更したファイルをフォルダーの下にまとめる |
| `scm_graph_expanded` | `false` | 変更の下の履歴 |
| `copy_join_wrapped` | `false` | Claude Code からコピーするとき、端で折り返された行をつなぐ |
| `custom_shells` | `[]` | 「すべてを検索」に加えるシェル：`[{"name": "Nix", "command": "nix develop"}]`。`/etc/shells` にあるものは最初から出る |
| `hidden_agent_sessions` | `[]` | 一覧から外したセッションの ID |
| `restore_session` | `true` | サーバーの起動時にタブを復元 |
| `editor_lsp` | `true` | エディターのファイル用に、インストール済みの言語サーバーを起動 |
| `editor_neovim` | `false` | ここにインストールされた Neovim（0.10 以降）で、そのモードと自分の設定のままファイルを編集する。[Neovim](using.md#neovim) を参照 |
| `editor_zoom` | `100` | エディターの文字の大きさ。端末の文字に対する割合で 50～300 %。ウィンドウで有効 |
| `editor_git_gutter` | `true` | git と違う行に印を付ける |
| `install_cli_on_path` | `true` | ペインのプログラムが `ttb` を名前で見つけられる。`PATH` の最後に入るので、自分で入れたものが優先される |
| `editor_soft_wrap` | `false` | エディターで長い行を折り返す。Alt-Z で切り替え |
| `editor_markdown_preview` | `false` | Markdown を整形して開く |
| `confirm_close` | `"when-busy"` | または `never`、`always` |
| `copy_on_select` | `false` | |
| `window_backdrop` | `"auto"` | Windows と macOS で、不透明でないウィンドウの後ろの見え方。`off` は後ろにあるものをそのまま見せる。それ以外では、macOS はぼかし、Windows では `mica`、`mica-alt`、`acrylic`、`blur` を選べる |
| `macos_option_as_alt` | `false` | Mac で、Option を記号の入力ではなくプログラム用の Alt にする |
| `program_clipboard` | `false` | このマシンのプログラムが、テキスト (OSC 52) と画像 (OSC 5522) をクリップボードに入れてよい。別のマシンについては[こちら](remote.md#copying-from-there) |
| `mouse_scroll_multiplier` | `1` | |
| `smooth_scroll` | `true` | ウィンドウで有効。ホイールの一回分を少し時間をかけて動かす |
| `prompt_editor` | `true` | プロンプトの候補と色付け |
| `per_pane_history` | `false` | bash、zsh、fish：新しいペインは履歴のコピーから始まり、そこで増えた分はペインを閉じると元の履歴に加わる |
| `tab_completion`、`history_search` | `true` | Tab と Ctrl-R のメニュー |
| `link_url` | `true` | Ctrl クリックでリンクを開く |
| `link_file_open` | `"internal"` | Ctrl クリックでファイルを開く方法：`internal`、`system`、`command` |
| `link_file_command` | | `command` のときのコマンド。例：`code --goto {path}:{line}:{column}`。リンクに行がなければ、行の要る部分は省かれる |
| `verify_host_keys` | `true` | オフ：`ssh` はマシンが示すどの鍵も受け入れる |
| `ssh_loopback_forward` | `true` | リモートワークスペースのポートを転送 |
| `scrollback_limit` | `10000` | 行数。新しいペインから有効 |
| `notify_on_command_finish` | `"unfocused"` | または `never`、`always` |
| `notify_threshold_secs` | `10` | これより短いコマンドは知らせない |
| `open_in_inbox` | `false` | エージェントの受信箱から始める |
| `restore_agent_sessions` | `true` | 再起動後にエージェントを再開 |
| `keybinding_preset` | `"default"` | `tmux` はウィンドウで Ctrl-B をプレフィックスにする |
| `prefix` | `"ctrl-b"` | プレフィックス。Ctrl と文字一つ。端末でも有効 |
| `tab_group_shortcuts` | `false` | Alt-1～9 は前にあるグループの中で数え、Alt-Shift-1～9 はグループへ移る。番号は Alt を押している間に出る |
| `tab_group_activation` | `"recent"` | そのときグループが表示するタブ：最後に使ったもの、または `first` |
| `keybindings` | | 下を参照 |
| `agent_launch` | | エージェントを起動するコマンド。例：`{"claude": "claude --model opus"}`。ペインのメニューの **現在の起動引数を既定にする** は、そこで動いているエージェントから取り込む |

ウィンドウでの操作のキーは、リストで書くと既定のキーを置き換え、空のリストにすると無効になります。リストではなく文字列で書くと、既定のキーに追加されます。続けて押すキーは、間に空白を入れます。

```json
{ "keybindings": { "NewTab": ["ctrl-shift-y"], "ScmSync": "ctrl-g s", "ToggleFullscreen": [] } }
```

## 自分のテーマ
{: #your-own-theme}

次のようなファイルを `~/.config/ttb/themes/mine.yaml` に置き、「テーマを変更…」で選びます。

![テーマの一覧。Dark、Light、Harbor、Dracula、Nord、Gruvbox Dark など。](../assets/manual/themes-light.webp "「テーマを変更…」には、内蔵テーマと自分のテーマが並びます。")

```yaml
name: "Mine"
background: "#101418"
foreground: "#d8dee9"
accent: "#88c0d0"
cursor: "#88c0d0"
ansi:
  normal: ["#2e3440", "#bf616a", "#a3be8c", "#ebcb8b", "#81a1c1", "#b48ead", "#88c0d0", "#e5e9f0"]
  bright: ["#4c566a", "#d08770", "#b5d19c", "#f0d99b", "#93b3d3", "#c6a0bf", "#9ad2e2", "#eceff4"]
```

次の項目は省略できます。

```yaml
background: { top: "#0d1117", bottom: "#161b22" }   # または left と right
selection: "#264f78"
opacity: 0.95
background_image:
  path: "~/Pictures/wall.jpg"
  opacity: 0.25
```

「テーマの色を編集…」は、テーマの色を一つずつ変えてファイルに書き込みます。内蔵テーマは先に複製します。このフォルダーの `.itermcolors` ファイルもテーマになります。使えないファイルは、テーマの一覧の最後に理由と一緒に出ます。グラデーション、画像、選択範囲の色は、ウィンドウでは表示されますが、端末では表示されません。

## 環境変数
{: #variables}

| | |
|---|---|
| `TTB_CONFIG_DIR` | 設定用の別のフォルダー |
| `TTB_SOCKET` | 別のサーバー。保存される状態はソケットの隣に入る |
| `TTB_UPDATE_URL` | リリースの別の取得元。構成は GitHub の API と同じ |
| `TTB_STATE` | 配置と保存された画面用の別のフォルダー |
