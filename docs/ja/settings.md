# 設定
{: #settings}

以下のほとんどは「設定…」（ウィンドウでは Ctrl-,、端末では Ctrl-B `s`）で変更できます。ウィンドウでは左にページが並びます。クリックか、Tab と Shift-Tab で移り、入力するとすべてのページを検索します。

![設定。左にページが並び、「外観」ページにテーマ、言語、フォントがある。](../assets/manual/settings-light.webp "Ctrl-, で設定が開きます。")

関連する設定は一枚のカードにまとまっています。選択肢が二つか三つなら、使いたいものを押すか、Enter で次に進めます。それより多ければ、Enter で一覧が開き、Esc で戻ります。

変更したものには点が付きます。「変更したものだけ表示」でほかを隠し、行で Ctrl-E を押すと既定に戻ります。入力すると、設定をその働きやキーから、またキーボードショートカットも探せます。「フォント」には、このマシンにある端末向きのフォントが並びます。「別の名前…」でほかのものも指定できます。

![設定に font と入力したところ。フォントに関するものがすべて、キーボードショートカットも含めて出ている。](../assets/manual/settings-typed-light.webp "入力すると、すべてのページを検索します。")

## ページ
{: #the-pages}

| ページ | 内容 |
|---|---|
| 外観 | [テーマ](themes.md)、フォント、言語、ウィンドウの見た目 |
| 端末 | カーソル、プロンプト、コピー、マウス、リンク |
| タブとペイン | タブの場所、閉じるときの確認、サイドバーとパネル |
| エージェント | 受信箱、再起動後の再開、[フック](hooks.md) |
| エディター | ファイルの開き方、言語サーバー、[Neovim](neovim.md)、差分 |
| 通知 | ベル、知らせるとき、トレイアイコン |
| リモートマシン | [保存したマシン](remote.md#save-a-machine)とその[ポート](ports.md#ports-of-a-machine)、すべての接続に共通の設定 |
| ショートカット | [キー](keys.md) |
| 更新 | [時期と方法](update.md) |
| モジュール | 全員が使うわけではないもの：[GitHub](github.md)、[ワークツリー](worktrees.md#the-page-of-all-worktrees)、[Tailscale](phone.md#with-tailscale)、[言語サーバー](editor.md#language-servers) |
| Tailscale | モジュールがオンの間だけある。スマートフォンと[ほかのマシン](remote.md#machines-in-your-tailscale-network) |
| 言語サーバー | モジュールがオンの間だけある。言語ごとの[サーバー](editor.md#language-servers) |

## モジュール
{: #modules}

全員に必要なわけではない部分は、まとめてオンとオフを切り替えられます。

- **GitHub** は最初からオンです。オフにすると、パネルからページが消え、issue とプルリクエストは読み込まれなくなります。
- **ワークツリー**は最初はオフです。オンにすると、それぞれの様子、履歴、片付けの[ページ](worktrees.md#the-page-of-all-worktrees)がパネルに増えます。
- **Tailscale** は最初はオフです。オンにすると、設定に専用のページができ、[スマートフォン](phone.md#with-tailscale)と[ほかのマシン](remote.md#machines-in-your-tailscale-network)に使えます。それまで ttb は Tailscale の有無を調べません。
- **言語サーバー**は最初はオフです。オンにすると、インストール済みの[プログラム](editor.md#language-servers)を使って、エディターがエラーを示し、名前を提案し、定義へ移動します。設定に専用のページができます。

## ファイル
{: #the-file}

設定は `~/.config/ttb/config.json` に保存されます。どのキーも省略でき、編集するとすぐに反映されます。

JSON で、既定と違うものだけを書きます。

```json
{
  "theme_preset": "nord",
  "font_family": "JetBrains Mono",
  "font_size": 14,
  "confirm_close": "always"
}
```

Windows では `%APPDATA%\ttb\config.json` です。キーの一覧は[すべての設定](all-settings.md)にあります。別のコンピューターにファイルをコピーすれば、そこでも同じになります。[保存したマシン](remote.md)は隣の `servers.json` にあり、パスワードは入っていません。

## 設定が効かないとき
{: #when-a-setting-does-nothing}

- コンマの抜けのようなファイルの誤りは、ステータス行に出ます。直るまでは前の設定のままで、ファイルの写しが `config.json.corrupt` に残ります。
- 使えない値は既定値とみなされ、範囲を超えた数はいちばん近い値になります。
- `shell`、`env`、`scrollback_limit` は新しいペインのためのものです。開いているペインは変わりません。
- ウィンドウだけのものもあります。端末には、自分のフォント、不透明度、カーソルがあります。
