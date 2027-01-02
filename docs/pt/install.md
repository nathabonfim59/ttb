# Instalação
{: #install}

Para um Mac, veja [No macOS](macos.md); para Windows, [No Windows](windows.md).

O ttb se chamava ttb59 até a versão 0.1.0: veja [o que acontece com o que você tem](update.md#from-ttb59).

O ttb roda em Linux de 64 bits: glibc 2.34 ou mais nova, em um processador x86-64-v3 (com AVX2, a maioria desde 2013) ou
em arm64.

```sh
(
  set -e
  repo=https://github.com/nathabonfim59/ttb/releases
  url=$(curl -fsSL -o /dev/null -w '%{url_effective}' "$repo/latest")
  v=${url#"$repo/tag/v"}
  case "$v" in
    ''|*[!0-9.]*) echo "Could not find the latest ttb release." >&2; exit 1 ;;
  esac
  f=ttb-$v-linux-x86_64.tar.gz       # ou linux-arm64
  u=$repo/download/v$v
  curl -fLO "$u/$f"
  curl -fLO "$u/SHA256SUMS"
  awk -v file="$f" '$2 == file' SHA256SUMS | sha256sum -c
  tar -xzf "$f"
  install -Dm755 "ttb-$v/ttb" "$HOME/.local/bin/ttb"
  ttb doctor
)
```

Se depois disso o `ttb` não for encontrado, `~/.local/bin` não está no seu `PATH`: acrescente-o no arquivo de início do
seu shell, ou chame o programa pelo caminho completo.

Depois, `ttb window` abre a janela, e `ttb` sozinho abre o mesmo neste terminal.

![A janela com um shell na pasta storefront e uma barra lateral vazia ao lado.](../assets/manual/first-light.webp "A janela depois do primeiro início, na pasta de um projeto.")

Os [primeiros passos](first-steps.md) continuam daqui.

## Pacotes
{: #packages}

Também há pacotes, com uma entrada no menu da área de trabalho:

```sh
sudo apt install ./ttb_*_amd64.deb              # Debian, Ubuntu
sudo dnf install ./ttb-*.x86_64.rpm             # Fedora
sudo zypper install --allow-unsigned-rpm ./ttb-*.x86_64.rpm   # openSUSE
sudo pacman -U ttb-*-x86_64.pkg.tar.zst         # Arch
```

Há ainda um AppImage, que dispensa instalação: torne-o executável e abra-o, e ele é uma janela; em um terminal, ele é o
comando. Ele copia o programa para `~/.local/share/ttb/appimage`, porque seus shells continuam depois da janela.

```sh
chmod +x ttb-*-linux-x86_64.AppImage && ./ttb-*-linux-x86_64.AppImage
```

Para arm64, os nomes são `linux-arm64`, `_arm64.deb`, `.aarch64.rpm` e `-aarch64.pkg.tar.zst`.

Para compilar você mesmo, veja o [README](https://github.com/nathabonfim59/ttb#build).

## Programas que ele usa quando existem
{: #programs-it-uses-when-they-are-there}

| Programa | Para |
|---|---|
| `fc-match` (fontconfig) | encontrar fontes para a janela |
| `git` | alterações, branches e worktrees |
| `ssh`, `sftp` | outras máquinas |
| `curl` | a página GitHub, atualizações |
| `gh` | o login dele, para repositórios privados na página GitHub |
| `tar` | atualizações |
| `notify-send` | notificações da janela |

## Wayland e X11
{: #wayland-and-x11}

A janela roda no Wayland, ou no X11 quando não há sessão Wayland. A área de trabalho desenha a barra de título, ou o
`ttb` a desenha onde isso fica a cargo dos programas, como no GNOME: arraste-a para mover a janela, clique duas vezes
para ocupar a tela toda, clique com o botão direito para o menu da área de trabalho e arraste as bordas e os cantos para
redimensionar.

Para usar X11 (ou XWayland) em uma sessão Wayland, inicie com `WAYLAND_DISPLAY= ttb window`. Sem nenhum dos dois, o
`ttb` funciona em qualquer terminal.

No X11, as letras vêm do layout do teclado e das teclas de acento, e de um método de entrada (como para chinês ou
japonês) que funcione como o IBus; o Fcitx consegue. `XMODIFIERS=@im=none` o deixa de fora.
