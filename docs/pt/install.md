# Instalação
{: #install}

Para um Mac, veja [No macOS](macos.md); para Windows, [No Windows](windows.md).

O ttb se chamava ttb59 até a versão 0.1.0. [O que acontece com o que você já tem](#from-ttb59) está mais abaixo.

O ttb roda em Linux de 64 bits: glibc 2.34 ou mais nova, em um processador x86-64-v3 (com AVX2, a maioria desde 2013) ou em arm64.

```sh
v={{ site.version }}; f=ttb-$v-linux-x86_64.tar.gz       # ou linux-arm64
curl -fLO https://github.com/nathabonfim59/ttb/releases/download/v$v/$f
curl -fLO https://github.com/nathabonfim59/ttb/releases/download/v$v/SHA256SUMS
sha256sum -c --ignore-missing SHA256SUMS
tar -xzf $f
install -Dm755 ttb-$v/ttb ~/.local/bin/ttb
ttb doctor
```

Depois, `ttb window` abre a janela, e `ttb` sozinho abre o mesmo neste terminal.

![A janela com um shell na pasta storefront e uma barra lateral vazia ao lado.](../assets/manual/first-light.webp "A janela depois do primeiro início, na pasta de um projeto.")

Também há pacotes, com uma entrada no menu da área de trabalho:

```sh
sudo apt install ./ttb_*_amd64.deb              # Debian, Ubuntu
sudo pacman -U ttb-*-x86_64.pkg.tar.zst         # Arch
```

Há ainda um AppImage, que dispensa instalação: torne-o executável e abra-o, e ele é uma janela; em um terminal, ele é o
comando. Ele copia o programa para `~/.local/share/ttb/appimage`, porque seus shells continuam depois da janela.

```sh
chmod +x ttb-*-linux-x86_64.AppImage && ./ttb-*-linux-x86_64.AppImage
```

Para arm64, os nomes são `linux-arm64`, `_arm64.deb` e `-aarch64.pkg.tar.zst`.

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

A janela roda no Wayland, ou no X11 quando não há sessão Wayland. A área de trabalho desenha a barra de título, ou o `ttb`
a desenha onde isso fica a cargo dos programas, como no GNOME: arraste-a para mover a janela, clique duas vezes para ocupar
a tela toda, clique com o botão direito para o menu da área de trabalho e arraste as bordas e os cantos para redimensionar.
Para usar X11 (ou XWayland) em uma sessão Wayland, inicie com `WAYLAND_DISPLAY= ttb window`. Sem nenhum dos dois, o `ttb`
funciona em qualquer terminal.
No X11, as letras vêm do layout do teclado e das teclas de acento, e de um método de entrada (como para chinês ou japonês)
que funcione como o IBus; o Fcitx consegue. `XMODIFIERS=@im=none` o deixa de fora.

## Atualização
{: #update}

O ttb se atualiza sozinho. A partir da 0.1.0, ponha o novo binário no lugar à mão uma vez.

O ttb procura uma nova versão ao iniciar e a cada seis horas, baixa-a em segundo plano e a confere com a soma de
verificação. Nada é instalado até você mandar: *Instalar atualização e reiniciar a janela* em *Buscar em tudo*, ou
*Versão* no fim das configurações. A janela abre de novo já na nova versão e **seus shells continuam rodando**. Se a nova
versão não abrir a janela, a antiga é posta de volta.

Em um terminal:

```sh
ttb update --check   # só verifica
ttb update           # baixa, confere e instala
```

O servidor continua na versão antiga até você escolher *Reiniciar o servidor…* ou rodar `ttb server restart`. No Linux e no
macOS, **tudo o que está nos painéis continua**, inclusive agentes e programas em tela cheia: o servidor se torna a nova
versão ali mesmo, e as janelas se reconectam sozinhas. Se o novo arquivo não puder rodar, o servidor antigo fica. No
Windows, e quando o servidor é o 0.1.0, os programas terminam: layout, pastas e telas voltam, com um shell novo em cada
painel.

| Configuração | |
|---|---|
| `check_for_updates` | com `false`, nunca procura por conta própria |
| `auto_download_updates` | com `false`, só avisa, para conexões limitadas |
| `update_channel` | `stable`, ou `nightly` para builds do código mais recente, quando houver. Elas não são testadas como uma versão publicada |
| `http_proxy` | como `http://127.0.0.1:7890` ou `socks5://127.0.0.1:1080`, para atualizações e a página GitHub. Sem ele, vale o proxy definido no macOS ou no Windows, depois `HTTPS_PROXY` e `ALL_PROXY`. Os programas nos painéis seguem o próprio ambiente |

A verificação pergunta ao GitHub qual é a versão mais recente e não envia mais nada. Ela precisa do `curl`. Um ttb vindo de
um pacote do sistema nunca é substituído: ele avisa da nova versão, e seu gerenciador de pacotes a traz.

## Vindo do ttb59
{: #from-ttb59}

Até a 0.1.0, o ttb se chamava ttb59. Nada precisa ser feito à mão:

- Configurações, layout, telas salvas e máquinas vão para `~/.config/ttb` e `~/.local/state/ttb` quando o servidor inicia
  pela primeira vez. Links com os nomes antigos ficam no lugar.
- Um servidor do ttb59 em execução continua, e o ttb mostra os espaços de trabalho dele. `ttb server restart` o transforma
  na nova versão sem interromper o que está nos painéis, exceto no caso da própria 0.1.0, cujos programas terminam.
- Variáveis que começam com `TTB59_` ainda valem, `ttb59` funciona como comando dentro dos painéis, e os hooks dos agentes
  continuam. `ttb hooks install all` os grava de novo.
- As senhas no chaveiro são encontradas. O `.ttb59/setup` de um repositório e os checkouts em `.ttb59/worktrees` continuam
  funcionando.
- Outra máquina pode ainda ter o ttb59: o ttb o usa lá até um `ttb machine install`.

No macOS, o app é outro para o sistema, então é preciso conceder de novo as permissões e definir de novo o terminal padrão.

## Quando algo dá errado
{: #when-something-goes-wrong}

`ttb doctor` verifica a instalação. `ttb server logs` mostra o fim do log do servidor e onde ele está, com a falha, se houve
uma; três logs mais antigos ficam ao lado. `TTB_LOG=debug` antes de o servidor iniciar registra cada pedido pelo nome,
`TTB_LOG=off` não registra nada. O que você digita e o que os programas escrevem nunca está no log, mas as pastas estão:
leia-o antes de passá-lo adiante.

## Remoção
{: #remove}

`ttb hooks remove all`, `ttb server stop`, depois apague o binário, `~/.config/ttb` (configurações) e
`~/.local/state/ttb` (layout e telas salvas).
