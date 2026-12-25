# No macOS
{: #on-macos}

O ttb roda no macOS 15 ou mais novo, com Apple silicon ou processador Intel, em uma janela própria ou em qualquer terminal.

## Instalação
{: #install}

Cada versão tem o `ttb-VERSION-macos-arm64.app.zip`, com o `ttb.app`, e um `.tar.gz` só com o programa; para um Mac com Intel, o nome tem `macos-x86_64`. O app não é
assinado por um desenvolvedor que a Apple conheça, então o macOS o recusa quando foi baixado por um navegador. O `curl`
evita isso:

```sh
v=VERSION; f=ttb-$v-macos-arm64.app.zip       # Intel: macos-x86_64
curl -fLO https://github.com/nathabonfim59/ttb/releases/download/v$v/$f
curl -fLO https://github.com/nathabonfim59/ttb/releases/download/v$v/SHA256SUMS
shasum -a 256 --ignore-missing -c SHA256SUMS
unzip -q $f -d /Applications
ln -s /Applications/ttb.app/Contents/MacOS/ttb /usr/local/bin/ttb   # para a linha de comando, talvez com sudo
```

## Teclas
{: #keys}

Cmd toma o lugar de Ctrl-Shift, então Ctrl fica para os programas no terminal. O que não está listado tem a tecla da
[outra tabela](keys.md), com Cmd-Shift no lugar de Ctrl-Shift. Todas podem ser [alteradas](keys.md#change-them); `secondary` em
um atalho significa Cmd aqui e Ctrl nos outros sistemas.

| | |
|---|---|
| Buscar em tudo | Cmd-P |
| Nova aba, fechar painel, reabrir uma aba | Cmd-T, Cmd-W, Cmd-Shift-T |
| Aba 1 a 9; próxima, anterior | Cmd-1 a Cmd-9; Cmd-Shift-], Cmd-Shift-[ |
| Dividir à direita, abaixo | Cmd-D, Cmd-Shift-D |
| Próximo painel, anterior; por direção | Cmd-], Cmd-[; Cmd-Option-setas |
| Ampliar um painel, tela cheia | Cmd-Shift-Enter, Cmd-Enter |
| Copiar, colar, selecionar tudo | Cmd-C, Cmd-V, Cmd-A |
| Buscar, próximo, anterior | Cmd-F, Cmd-G, Cmd-Shift-G |
| Barra lateral, painel lateral, arquivos | Cmd-B, Cmd-J, Cmd-Shift-E |
| Tamanho da fonte | Cmd-+, Cmd-\-, Cmd-0 |
| Limpar o histórico de rolagem | Cmd-K |
| Configurações | Cmd-, |
| Nova aba de agente, próximo agente que precisa de você | Cmd-Shift-A, Cmd-Shift-U |
| Ocultar, minimizar | Cmd-H, Cmd-M |
| Sair, os shells continuam | Cmd-Q |

No editor e nos campos de texto, Cmd faz o que Ctrl faz nos outros sistemas: Cmd-S salva, Cmd-Z desfaz. Cmd-clique abre
links.

Option digita os sinais do seu teclado, como `@` ou `|` em muitos deles. `"macos_option_as_alt": true` faz dela Alt para
os programas no terminal.

## O que é diferente
{: #what-is-different}

- Os shells são shells de login, como em outros terminais aqui, então `~/.zprofile` e `~/.bash_profile` valem.
- O ícone na bandeja é um item na barra de menus, e um agente à espera também põe uma marca no ícone do Dock.
- Fechar a janela (Cmd-Shift-W, ou o botão vermelho) deixa o ttb no Dock e na barra de menus, e um clique ali a abre de
  novo. Cmd-Q o encerra; os shells continuam nos dois casos.
- As senhas vão para o chaveiro de login.
- Sem uma fonte nas configurações, ele usa Menlo. Emoji e caracteres que nenhuma fonte tem são desenhados pelo sistema.

## O terminal padrão
{: #the-default-terminal}

*Tornar o ttb o terminal padrão* em *Buscar em tudo* faz o macOS abrir scripts (`.command`), endereços `ssh:` e
endereços `x-man-page:` com o ttb.app, cada um em uma aba própria. *Abrir Com* no Finder funciona sem isso, também para
pastas. Um endereço só abre quando é o nome simples de uma máquina ou página.

Um clique em uma notificação do ttb.app traz para a frente o painel de que ela trata. O programa sozinho, fora do app,
mostra suas notificações pelo *Editor de Scripts*, e um clique nelas não faz nada aqui.
