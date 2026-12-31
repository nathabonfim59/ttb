# テーマ
{: #themes}

「すべてを検索」の「テーマを変更…」は、一覧を移動するたびにそのテーマを表示します。Enter で決め、Esc で前のものに戻ります。

![テーマの一覧。Dark、Light、Harbor、Dracula、Nord、Gruvbox Dark など。](../assets/manual/themes-light.webp "「テーマを変更…」には、内蔵テーマと自分のテーマが並びます。")

Dark、Light、Harbor、Dracula、Nord、Gruvbox Dark、One Dark Pro、One Light、Catppuccin Mocha、Catppuccin Latte、Rosé Pine、Rosé Pine Dawn、Tokyo Night、JetBrains Dark、JetBrains Light の 15 種類があります。

## 昼は明るく、夜は暗く
{: #light-by-day-dark-by-night}

設定の「外観」で「システムの明暗設定に合わせる」を入れ、それぞれのテーマを選びます。デスクトップが切り替わると、ttb も切り替わります。入れている間、「テーマを変更…」は今の明暗のテーマを決めます。

## 自分のテーマ
{: #your-own-theme}

次のようなファイルを `~/.config/ttb/themes/mine.yaml` に置き、「テーマを変更…」で選びます。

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
frame: "#26282b"       # ターミナルの周り
marked: "#43454a"      # リストで選択中の行
lines: "#393b41"       # 区切り線
# キーワード、文字列、コメント、数値、型、関数、プロパティ
code: ["#cf8e6d", "#6aab73", "#7a7e85", "#2aacb8", "#a6bb77", "#6aa2d7", "#c77dbb"]
opacity: 0.95
background_image:
  path: "~/Pictures/wall.jpg"
  opacity: 0.25
```

「テーマの色を編集…」は、テーマの色を一つずつ変えてファイルに書き込みます。内蔵テーマは先に複製します。このフォルダーの `.itermcolors` ファイルもテーマになります。使えないファイルは、テーマの一覧の最後に理由と一緒に出ます。グラデーション、画像、選択範囲の色は、ウィンドウでは表示されますが、端末では表示されません。

## 一つか二つの色だけ
{: #only-a-color-or-two}

`ansi_colors` は、どのテーマでも、十六色のうちのいくつかだけを変えます。

```json
{ "ansi_colors": { "color1": "#ff5555", "color4": "#6ea3e0" } }
```

## プログラムの色
{: #the-colors-of-programs}

プログラムは色のほとんどを番号で指定します。最初の 16 色はテーマの色で、残りの 240 色もそこから混ぜて作るので、プロンプト、差分、全画面プログラムもテーマに合います。「フルカラー」を切ると標準の色になります。

「色付きの文字を読みやすく保つ」は、背景に近すぎる文字を色合いを保ったまま見やすくします。線やブロック、プログラムが両方の色を正確に指定した文字は変わりません。

この二つはウィンドウでの動作です。ttb をほかの端末で動かすときは、番号の色はその端末のパレットで決まり、文字の調整もしません。ただし、その端末が 24 ビットの色を表示できる必要があります。端末がそう伝えない場合、ttb はセッションを開くときに一度だけ問い合わせ、できなければ「色数を減らす」を勧めます。選択はその端末について記憶され、「この端末の色…」で変えられます。
