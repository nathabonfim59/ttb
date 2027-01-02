# Установка
{: #install}

Для Mac см. [На macOS](macos.md), для Windows — [На Windows](windows.md).

До версии 0.1.0 ttb назывался ttb59: см. [что станет с тем, что у вас есть](update.md#from-ttb59).

ttb работает на 64-разрядном Linux: нужны glibc 2.34 или новее и процессор x86-64-v3 (с AVX2, большинство с 2013 года)
или arm64.

```sh
(
  set -e
  repo=https://github.com/nathabonfim59/ttb/releases
  url=$(curl -fsSL -o /dev/null -w '%{url_effective}' "$repo/latest")
  v=${url#"$repo/tag/v"}
  case "$v" in
    ''|*[!0-9.]*) echo "Could not find the latest ttb release." >&2; exit 1 ;;
  esac
  f=ttb-$v-linux-x86_64.tar.gz       # или linux-arm64
  u=$repo/download/v$v
  curl -fLO "$u/$f"
  curl -fLO "$u/SHA256SUMS"
  awk -v file="$f" '$2 == file' SHA256SUMS | sha256sum -c
  tar -xzf "$f"
  install -Dm755 "ttb-$v/ttb" "$HOME/.local/bin/ttb"
  ttb doctor
)
```

Если после этого `ttb` не находится, значит, `~/.local/bin` нет в вашем `PATH`: добавьте его в файле запуска оболочки
или вызывайте программу по полному пути.

После этого `ttb window` открывает окно, а просто `ttb` — то же самое в этом терминале.

![Окно с одной оболочкой в папке storefront и пустая боковая панель рядом.](../assets/manual/first-light.webp "Окно после первого запуска, в папке проекта.")

Дальше — [первые шаги](first-steps.md).

## Пакеты
{: #packages}

Есть и пакеты, с пунктом в меню рабочего стола:

```sh
sudo apt install ./ttb_*_amd64.deb              # Debian, Ubuntu
sudo dnf install ./ttb-*.x86_64.rpm             # Fedora
sudo zypper install --allow-unsigned-rpm ./ttb-*.x86_64.rpm   # openSUSE
sudo pacman -U ttb-*-x86_64.pkg.tar.zst         # Arch
```

Есть и AppImage, который не нужно устанавливать: сделайте его исполняемым и откройте — это окно; в терминале это
команда. Он копирует программу в `~/.local/share/ttb/appimage`, потому что ваши оболочки работают и после закрытия окна.

```sh
chmod +x ttb-*-linux-x86_64.AppImage && ./ttb-*-linux-x86_64.AppImage
```

Для arm64 в именах стоит `linux-arm64`, `_arm64.deb`, `.aarch64.rpm` и `-aarch64.pkg.tar.zst`.

Как собрать самостоятельно, написано в [README](https://github.com/nathabonfim59/ttb#build).

## Программы, которыми он пользуется, если они есть
{: #programs-it-uses-when-they-are-there}

| Программа | Для чего |
|---|---|
| `fc-match` (fontconfig) | поиск шрифтов для окна |
| `git` | изменения, ветки и рабочие деревья |
| `ssh`, `sftp` | другие машины |
| `curl` | вкладка GitHub, обновления |
| `gh` | его вход в учётную запись, для закрытых репозиториев на вкладке GitHub |
| `tar` | обновления |
| `notify-send` | уведомления из окна |

## Wayland и X11
{: #wayland-and-x11}

Окно работает на Wayland или на X11, если сеанса Wayland нет. Заголовок рисует рабочий стол, а там, где он оставляет это
программам, как GNOME, — сам `ttb`: перетащите заголовок, чтобы передвинуть окно, щёлкните дважды, чтобы развернуть его
на весь экран, правой кнопкой — чтобы открыть меню рабочего стола, а за края и углы меняйте размер.

Чтобы в сеансе Wayland окно использовало X11 (или XWayland), запустите его так: `WAYLAND_DISPLAY= ttb window`. Без того
и другого `ttb` работает в любом терминале.

На X11 буквы берутся из раскладки клавиатуры, от клавиш диакритических знаков и от метода ввода (как для китайского или
японского), который работает так же, как IBus; Fcitx это умеет. `XMODIFIERS=@im=none` отключает его.
