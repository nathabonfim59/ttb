# A barra lateral
{: #the-sidebar}

As abas são listadas sob o repositório em que estão, e as abas de `ssh` sob sua máquina. As abas fora de qualquer
repositório vêm por último.

Uma aba com um agente tem a primeira letra do nome dele, X no caso do Codex: na janela, em cinza no fim; em um terminal,
na frente, sempre na mesma cor para o mesmo agente.

Onde uma linha precisou encurtar um nome, um cartão ao lado do ponteiro o diz por inteiro. A linha sob o ponteiro tem
uma leve tonalidade, e o próprio ponteiro é uma mão onde um clique faz algo e setas sobre uma borda que pode ser puxada.

![O menu de uma aba: renomear, mover para um grupo, copiar a pasta, dividir, fechar e mais.](../assets/manual/menu-light.webp "O botão direito sobre uma aba.")

Ctrl-Shift-B, ou Ctrl-B `b`, esconde e mostra a barra lateral. A largura se muda pela borda. Para ter as abas em uma
faixa no topo, mude *Abas* para *no topo* nas configurações, *Abas e painéis*.

## O que as marcas querem dizer
{: #what-the-marks-mean}

| Marca | |
|---|---|
| um ponto e uma letra | um agente de código, e [como ele está](agents.md#see-how-they-are-doing) |
| `•` | algo aconteceu ali enquanto você estava em outro lugar: um aviso sonoro, um comando que terminou, um agente que terminou ou pergunta |
| `z` | a aba [hiberna](tabs.md#hibernate) |
| `+5 −1` | linhas acrescentadas e removidas no checkout desde o último commit |
| `◆` | um [grupo fixado](#pinned-groups) |

*Marcar como não lida* no menu de uma aba põe o `•` à mão, como lembrete.

## Trabalhar com várias abas
{: #work-with-several-tabs}

Ctrl e um clique escolhem mais abas, Shift e um clique, todas até ali; o botão direito sobre elas as move ou fecha
juntas.

- Clique em um cabeçalho para recolher o grupo, e no `+` no fim dele para abrir uma aba ali.
- Um clique no `+5 −1` de uma aba mostra todas as alterações dela em um só diff. Quando todas as abas de um grupo estão
  na mesma branch, a janela a mostra uma vez abaixo do nome do grupo, e um clique ali faz o mesmo.
- Arraste uma aba para a metade de cima de outra para pô-la antes dela, e para a metade de baixo para pô-la depois. Uma
  linha mostra onde ela cai, e Escape a devolve. Parada sobre uma aba por três segundos, ela entra
  [em uma divisão](tabs.md#dragging) daquela aba. O botão do meio fecha uma aba.
- Clique com o botão direito em uma aba ou um cabeçalho para o resto: renomear, mover para um grupo, copiar a pasta,
  marcar como não lida. Abaixo das abas, o botão direito oferece uma nova aba ou um novo grupo.
- **Terminal** e **Agentes**, na parte de baixo, alternam entre todas as abas e só os agentes em execução. Um clique em
  um agente mostra só o painel dele; ampliar (Ctrl-B z) traz os outros de volta.

Os menus abrem no ponteiro. As linhas de todo menu podem ser clicadas; um clique fora do menu o fecha. Dicas como
`^S salvar` também podem ser clicadas; a janela desenha cada tecla.
Os menus dela mostram que teclas fazem o mesmo.

Em um menu, o que combina fica junto, o que exclui é vermelho e vem por último, e a linha a que ele se refere fica
marcada. Um menu curto não tem campo: digite, e ele aparece. Home e End vão ao primeiro e ao último item.

## Grupos fixados
{: #pinned-groups}

Um grupo fixado tem um `◆`, fica acima dos outros e permanece quando está vazio. Todas as janelas do espaço de trabalho
mostram os mesmos.

- **Novo grupo…** em *Buscar em tudo* cria um pelo nome. Arraste abas para ele ou use **Mover aba para o grupo…**.
- **Abrir pasta como grupo…** cria um para uma pasta, e **Fixar como grupo**, no menu do cabeçalho de um repositório,
  também. Abas cuja pasta está dentro dela entram sozinhas; com pastas umas dentro das outras, vale a mais funda.
- Uma aba só sai de um grupo quando você a tira: arraste-a para uma aba ou um cabeçalho abaixo dos grupos fixados.
- **Cor…** no menu do cabeçalho muda a cor do `◆`: uma das cores do tema, ou qualquer outra, como `#7fb4ca`.
  *Cores dos grupos*, nas configurações, desliga e liga as cores.
  *Marca dos grupos* a mostra como quadrado, barra na borda esquerda, preenchimento da linha ou sublinhado do nome.
- Arraste os cabeçalhos para mudar a ordem dos grupos fixados. *Excluir grupo (as abas ficam)*, no menu dele, mantém as
  abas abertas.

*Mover para o grupo…* no menu de uma aba tem *Nenhum grupo* para tirá-la de novo. *Definir pasta…* no menu de um grupo
muda a pasta cujas abas entram nele.

Um script ou um agente faz tudo isso com [`ttb group`](commands.md#arrange), mesmo sem nenhuma janela aberta.

```sh
ttb group new api --color blue --tab @7
ttb tab group @9 api
```

## Leitores de tela
{: #screen-readers}

A janela diz ao leitor de tela do sistema o que há nela: Orca no Linux, VoiceOver no macOS, Narrador e NVDA no Windows.
As abas, as linhas dos painéis laterais, os menus e *Buscar em tudo*, os campos dos formulários e os botões têm nomes e
podem ser acionados. De um arquivo aberto ele ouve a linha com o cursor; do terminal, a tela inteira. No Linux ele
também ouve o que os programas escrevem, à medida que chega. O que está oculto em um formulário, como uma senha, é
informado como uma quantidade de caracteres.

Nada disso é calculado até que algo peça. No Linux, é quando a área de trabalho diz que há um leitor ligado; para ver
isso sem um leitor, `scripts/reader.py tree` mostra o que ele encontra.

Em um terminal vale o suporte do próprio terminal, já que ali o ttb é texto.
