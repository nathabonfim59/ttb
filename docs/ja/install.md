# インストール
{: #install}

Mac の場合は [macOS で使う](macos.md)、Windows の場合は [Windows で使う](windows.md)をご覧ください。

ttb は 0.1.0 まで ttb59 という名前でした。[今ある環境がどうなるか](#from-ttb59)は下で説明します。

ttb は 64 ビットの Linux で動きます。glibc 2.34 以降と、x86-64-v3 のプロセッサー（AVX2、2013 年以降のほとんど）または arm64 が必要です。

```sh
v={{ site.version }}; f=ttb-$v-linux-x86_64.tar.gz       # または linux-arm64
curl -fLO https://github.com/nathabonfim59/ttb/releases/download/v$v/$f
curl -fLO https://github.com/nathabonfim59/ttb/releases/download/v$v/SHA256SUMS
sha256sum -c --ignore-missing SHA256SUMS
tar -xzf $f
install -Dm755 ttb-$v/ttb ~/.local/bin/ttb
ttb doctor
```

あとは `ttb window` でウィンドウが開きます。`ttb` だけなら、今の端末の中で同じものが開きます。

![storefront フォルダーのシェルが一つあるウィンドウ。横に空のサイドバーがある。](../assets/manual/first-light.webp "初めて起動したウィンドウ。プロジェクトのフォルダーで開いたところ。")

デスクトップのメニューに登録されるパッケージもあります。

```sh
sudo apt install ./ttb_*_amd64.deb              # Debian、Ubuntu
sudo pacman -U ttb-*-x86_64.pkg.tar.zst         # Arch
```

インストールの要らない AppImage もあります。実行権限を付けて開くとウィンドウになり、端末の中ではコマンドとして働きます。ウィンドウを閉じてもシェルは動き続けるので、プログラムを `~/.local/share/ttb/appimage` にコピーします。

```sh
chmod +x ttb-*-linux-x86_64.AppImage && ./ttb-*-linux-x86_64.AppImage
```

arm64 用の名前は `linux-arm64`、`_arm64.deb`、`-aarch64.pkg.tar.zst` です。

自分でビルドする方法は [README](https://github.com/nathabonfim59/ttb#build) にあります。

## あれば使うプログラム
{: #programs-it-uses-when-they-are-there}

| プログラム | 用途 |
|---|---|
| `fc-match` (fontconfig) | ウィンドウのフォントを探す |
| `git` | 変更、ブランチ、ワークツリー |
| `ssh`、`sftp` | ほかのマシン |
| `curl` | GitHub タブ、更新 |
| `gh` | GitHub タブで非公開リポジトリを見るためのログイン |
| `tar` | 更新 |
| `notify-send` | ウィンドウからの通知 |

ウィンドウは Wayland で動き、Wayland のセッションがなければ X11 で動きます。タイトルバーはデスクトップが描きます。GNOME のようにプログラムに任せるデスクトップでは `ttb` が描きます。ドラッグでウィンドウを移動し、ダブルクリックで画面いっぱいに広げ、右クリックでデスクトップのメニューを開き、端や角のドラッグで大きさを変えます。Wayland のセッションで X11（または XWayland）を使うには、`WAYLAND_DISPLAY= ttb window` で起動します。どちらもなくても、`ttb` はどの端末でも動きます。X11 では、文字はキーボード配列とアクセントキー、そして IBus と同じ方式で動く入力メソッド（中国語や日本語など）から入力されます。Fcitx もこの方式に対応しています。`XMODIFIERS=@im=none` で入力メソッドを使わなくなります。

## 更新
{: #update}

ttb は自分で更新します。0.1.0 からの更新だけは、新しいバイナリーを一度手で置いてください。

ttb は起動時と 6 時間ごとに新しいバージョンを探し、裏でダウンロードしてチェックサムと照合します。指示するまでは何もインストールしません。指示するには、パレットの「アップデートをインストールしてウィンドウを再起動」か、設定の最後にある「バージョン」を使います。ウィンドウは新しいバージョンとして開き直し、**シェルは動き続けます**。新しいバージョンがウィンドウを開けなければ、古いほうに戻ります。

端末では次のようにします。

```sh
ttb update --check   # 調べるだけ
ttb update           # 取得、照合、インストール
```

サーバーは、「サーバーを再起動…」を選ぶか `ttb server restart` を実行するまで、古いバージョンのまま動きます。Linux と macOS では、再起動しても**ペインの中のものはすべて動き続けます**。全画面プログラムやエージェントも同じです。サーバーはその場で新しいバージョンになり、ウィンドウは自動でつながり直します。新しいファイルが動かなければ、古いサーバーが残ります。Windows の場合と、サーバーが 0.1.0 の場合は、プログラムが終了します。配置、フォルダー、画面は戻り、各ペインで新しいシェルが始まります。

| 設定 | |
|---|---|
| `check_for_updates` | `false` なら自動では調べない |
| `auto_download_updates` | `false` なら知らせるだけ。従量制の回線向け |
| `update_channel` | `stable`、または最新のコードのビルド（あるとき）を使う `nightly`。こちらはリリースほどテストされていない |
| `http_proxy` | `http://127.0.0.1:7890` や `socks5://127.0.0.1:1080` など。更新と GitHub ページに使う。なければ macOS や Windows に設定されたプロキシ、次に `HTTPS_PROXY` と `ALL_PROXY` を使う。ペインの中のプログラムはそれぞれの環境変数に従う |

調べるときは GitHub に最新のリリースを問い合わせるだけで、ほかには何も送りません。`curl` が必要です。システムのパッケージで入れた ttb は置き換えません。新しいバージョンを知らせるだけで、更新はパッケージマネージャーが行います。

## ttb59 から
{: #from-ttb59}

ttb は 0.1.0 まで ttb59 という名前でした。手作業は要りません。

- 設定、配置、保存された画面、マシンは、新しいサーバーが初めて起動したときに `~/.config/ttb` と `~/.local/state/ttb` に移ります。元の場所には古い名前のリンクが残ります。
- 動いている ttb59 のサーバーはそのまま動き続け、ttb はそのワークスペースを表示します。`ttb server restart` を実行すると、ペインの中のものをすべて動かしたまま新しいバージョンになります。ただし 0.1.0 だけは、プログラムが終了します。
- `TTB59_` で始まる変数は今も有効です。ペインの中では `ttb59` もコマンドとして使え、エージェントのフックも動き続けます。`ttb hooks install all` で書き直せます。
- キーチェーンのパスワードは引き続き使えます。リポジトリの `.ttb59/setup` と `.ttb59/worktrees` のチェックアウトも、そのまま使えます。
- 別のマシンにまだ ttb59 があれば、`ttb machine install` を実行するまで ttb はそれを使います。

macOS ではシステムから別のアプリに見えるため、権限と既定の端末は設定し直す必要があります。

## うまく動かないとき
{: #when-something-goes-wrong}

`ttb doctor` は環境を調べます。`ttb server logs` はサーバーのログの末尾とその場所を表示します。クラッシュがあれば、それも表示します。古いログが三つ、同じ場所に残っています。サーバーの起動前に `TTB_LOG=debug` を設定するとすべての要求が名前で記録され、`TTB_LOG=off` なら何も記録されません。入力した内容やプログラムの出力がログに入ることはありませんが、フォルダー名は入ります。人に渡す前に目を通してください。

## 削除
{: #remove}

`ttb hooks remove all`、`ttb server stop` を実行してから、バイナリー、`~/.config/ttb`（設定）、`~/.local/state/ttb`（配置と保存された画面）を削除します。
