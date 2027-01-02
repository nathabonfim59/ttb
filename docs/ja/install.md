# インストール
{: #install}

Mac の場合は [macOS で使う](macos.md)、Windows の場合は [Windows で使う](windows.md)をご覧ください。

ttb は 0.1.0 まで ttb59 という名前でした。[今あるものがどうなるか](update.md#from-ttb59)を見てください。

ttb は 64 ビットの Linux で動きます。glibc 2.34 以降と、x86-64-v3 のプロセッサー（AVX2、2013 年以降のほとんど）または arm64 が必要です。

```sh
(
  set -e
  repo=https://github.com/nathabonfim59/ttb/releases
  url=$(curl -fsSL -o /dev/null -w '%{url_effective}' "$repo/latest")
  v=${url#"$repo/tag/v"}
  case "$v" in
    ''|*[!0-9.]*) echo "Could not find the latest ttb release." >&2; exit 1 ;;
  esac
  f=ttb-$v-linux-x86_64.tar.gz       # または linux-arm64
  u=$repo/download/v$v
  curl -fLO "$u/$f"
  curl -fLO "$u/SHA256SUMS"
  awk -v file="$f" '$2 == file' SHA256SUMS | sha256sum -c
  tar -xzf "$f"
  install -Dm755 "ttb-$v/ttb" "$HOME/.local/bin/ttb"
  ttb doctor
)
```

このあと `ttb` が見つからなければ、`~/.local/bin` が `PATH` に入っていません。シェルの起動ファイルで追加するか、フルパスで呼び出してください。

あとは `ttb window` でウィンドウが開きます。`ttb` だけなら、今の端末の中で同じものが開きます。

![storefront フォルダーのシェルが一つあるウィンドウ。横に空のサイドバーがある。](../assets/manual/first-light.webp "初めて起動したウィンドウ。プロジェクトのフォルダーで開いたところ。")

続きは[最初の一歩](first-steps.md)にあります。

## パッケージ
{: #packages}

デスクトップのメニューに登録されるパッケージもあります。

```sh
sudo apt install ./ttb_*_amd64.deb              # Debian、Ubuntu
sudo dnf install ./ttb-*.x86_64.rpm             # Fedora
sudo zypper install --allow-unsigned-rpm ./ttb-*.x86_64.rpm   # openSUSE
sudo pacman -U ttb-*-x86_64.pkg.tar.zst         # Arch
```

インストールの要らない AppImage もあります。実行権限を付けて開くとウィンドウになり、端末の中ではコマンドとして働きます。ウィンドウを閉じてもシェルは動き続けるので、プログラムを `~/.local/share/ttb/appimage` にコピーします。

```sh
chmod +x ttb-*-linux-x86_64.AppImage && ./ttb-*-linux-x86_64.AppImage
```

arm64 用の名前は `linux-arm64`、`_arm64.deb`、`.aarch64.rpm`、`-aarch64.pkg.tar.zst` です。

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

## Wayland と X11
{: #wayland-and-x11}

ウィンドウは Wayland で動き、Wayland のセッションがなければ X11 で動きます。タイトルバーはデスクトップが描きます。GNOME のようにプログラムに任せるデスクトップでは `ttb` が描きます。ドラッグでウィンドウを移動し、ダブルクリックで画面いっぱいに広げ、右クリックでデスクトップのメニューを開き、端や角のドラッグで大きさを変えます。

Wayland のセッションで X11（または XWayland）を使うには、`WAYLAND_DISPLAY= ttb window` で起動します。どちらもなくても、`ttb` はどの端末でも動きます。

X11 では、文字はキーボード配列とアクセントキー、そして IBus と同じ方式で動く入力メソッド（中国語や日本語など）から入力されます。Fcitx もこの方式に対応しています。`XMODIFIERS=@im=none` で入力メソッドを使わなくなります。
