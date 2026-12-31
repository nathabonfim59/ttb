# Teclas
{: #keys}

Em um terminal, pressione **Ctrl-B**, solte e pressione a tecla. A janela tem atalhos próprios; mude *Teclas* para
`tmux` nas configurações para usar Ctrl-B lá também.

| | Depois de Ctrl-B | Na janela |
|---|---|---|
| Buscar em tudo: todas as ações, abas e hosts | `Space` | Ctrl-Shift-P |
| Nova aba, fechar painel | `c`, `x` | Ctrl-Shift-T, Ctrl-Shift-W |
| Reabrir uma aba fechada | `T` | Alt-Shift-T |
| Próxima aba, anterior | `n`, `p` | Ctrl-PageDown, Ctrl-PageUp |
| Abas recentes; na janela, segure Ctrl para percorrer a lista | | Ctrl-Tab, Ctrl-Shift-Tab |
| [Aba 1 a 9](tabs.md#go-to-a-tab-by-its-number) | `1` … `9` | Alt-1 … Alt-9 |
| Dividir à direita, abaixo | `%`, `"` | Ctrl-Shift-D, Ctrl-Alt-Shift-D |
| Próximo painel, anterior | `o`, `;` | Ctrl-Shift-], Ctrl-Shift-[ |
| Ampliar um painel | `z` | Ctrl-Shift-Enter |
| Redimensionar um painel | `H` `J` `K` `L`, ou Ctrl e uma seta | |
| Trocar de espaço de trabalho, também para [outra máquina](remote-workspaces.md#workspaces-over-there); Alt-1 a Alt-9 escolhem um pelo número | `w` | Ctrl-Shift-O |
| Nessa lista: abrir o espaço de trabalho escolhido em uma nova janela | | Ctrl-Enter |
| Buscar no histórico de rolagem | `/` | Ctrl-Shift-F |
| Painel lateral: arquivos, alterações | `e`, `g` | Ctrl-Shift-E, Ctrl-Shift-G |
| Painel lateral: info, busca, GitHub | `i`, `f`, `G` | |
| Próximo agente que precisa de você | `a` | Ctrl-Shift-U |
| Caixa de entrada dos agentes, kanban dos agentes | `A`, `B` | Ctrl-Shift-Y, Ctrl-Alt-Shift-Y |
| [Escrever uma mensagem mais longa](agents.md#writing-a-longer-message) ao agente | `M` | Ctrl-Shift-I |
| Configurações | `s` | Ctrl-, |
| Sair, os shells continuam | `d` | Ctrl-Shift-Q |

Na janela, o prefixo sozinho chega ao programa depois de um segundo, assim como o prefixo com uma tecla que não
significa nada aqui.

Estas também existem:

| | Depois de Ctrl-B | Na janela |
|---|---|---|
| Painel ao lado deste | uma seta | Alt e uma seta |
| Trocar com o próximo painel, com o anterior | `}`, `{` | |
| Mover o painel para uma aba própria | `!` | |
| Renomear a aba, o espaço de trabalho | `,`, `$` | |
| Novo espaço de trabalho | | Ctrl-Shift-N |
| Mostrar ou esconder a barra lateral, o painel lateral | `b`, nenhuma | Ctrl-Shift-B, Ctrl-Shift-J |
| Alternar entre o arquivo aberto e o terminal | `E` | Ctrl-Shift-. |
| Próxima parte da janela, anterior | F6, Shift-F6 | F6, Shift-F6 |
| Arquivos abertos, problemas | | Ctrl-Shift-A, Ctrl-Shift-M |
| Rolar para trás, para a frente | `[`, `]` | Shift-PageUp, Shift-PageDown |
| Limpar o histórico de rolagem | | Ctrl-Shift-K |
| Reconectar uma aba de `ssh` | | Ctrl-Shift-R |
| Nova aba de agente | | Ctrl-Alt-Shift-A |
| Tela cheia | | F11 |
| Tamanho da fonte | | Ctrl-+, Ctrl-\-, Ctrl-0 |

F6 vai da barra lateral ao terminal, ao arquivo aberto, a cada metade dele e ao painel, sem parar no que está fechado, e um
anel mostra onde está o teclado. Na barra lateral, as setas para cima e para baixo escolhem uma linha, Enter a abre, as
setas para os lados dobram um grupo e Escape volta. Um programa que roda no terminal recebe o F6, e o Neovim também; ali
serve Ctrl-B F6 no cliente de terminal, ou outra tecla para *Ir para a próxima parte*. Em um prompt que o ttb não
reconhece, F6 também é do shell.

Uma linha sem tecla pode ganhar uma: veja abaixo. No Mac as teclas são [outras](macos.md#keys).

## Mudar as teclas
{: #change-them}

*Atalhos de teclado…* em *Buscar em tudo* lista todos e muda os da janela: Enter em um deles, depois pressione as novas
teclas, até quatro em sequência. Esc mantém as antigas, Backspace as retira. Se as teclas já têm outro uso, ele pergunta
antes. Ctrl-E em uma linha volta ao padrão, e *Restaurar todos os padrões…* fica no fim da lista. Um agente também pode
ter um atalho: *Agente: claude* ali, ou `"LaunchAgent:claude"` em `keybindings`.

![A lista de ações, cada uma com suas teclas ou um traço.](../assets/manual/keys-light.webp "Atalhos de teclado…: Enter em uma linha, depois as novas teclas.")

A página *Atalhos* das configurações tem *Teclas*, que em `tmux` dá o Ctrl-B também na janela, e o próprio prefixo, como
`ctrl-a`.

## No arquivo
{: #in-the-file}

As teclas de uma ação na janela são uma lista, que substitui as de costume; uma lista vazia as desliga. Um texto no
lugar da lista acrescenta teclas às de costume. Teclas a pressionar uma depois da outra têm um espaço entre si:

```json
{ "keybindings": { "NewTab": ["ctrl-shift-y"], "ScmSync": "ctrl-g s", "ToggleFullscreen": [] } }
```

Para saber o nome de uma ação, mude as teclas dela uma vez em *Atalhos de teclado…* e olhe o arquivo.

## Teclas dentro de uma página
{: #keys-inside-a-page}

- [O painel lateral](panel.md#move-around), [as alterações](changes.md) e [o GitHub](github.md) usam letras sozinhas.
- [O editor](editor.md) tem as suas, e [o Neovim](neovim.md) mantém as dele.
- [A caixa de entrada](inbox.md#keys) tem uma tabela.
- [Os arquivos em outra máquina](remote-files.md#files) e [as portas](ports.md) também.

## Uma tecla não faz nada
{: #a-key-does-nothing}

- O programa da frente pode ficar com ela. Um programa de tela cheia recebe Ctrl-V, por exemplo.
- O ambiente gráfico pode ficar com ela antes que o ttb saiba. Olhe as configurações de teclado dele.
- Em um terminal, só Ctrl-B e uma tecla chegam com certeza; os atalhos da janela são da janela.
