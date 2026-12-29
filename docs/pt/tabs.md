# Abas e painéis
{: #tabs-and-panes}

`ttb` abre o espaço de trabalho neste terminal, `ttb window` em uma janela própria. Um servidor em segundo plano é o
dono dos shells: feche um ou outro, e eles continuam rodando.

Com o ícone na bandeja ligado, fechar a janela pela moldura deixa o ícone: ele continua dizendo quais agentes precisam
de você, e um clique abre a janela de novo. *Fechar janela (os shells continuam)*, Ctrl-Shift-Q, fecha os dois.

Um **espaço de trabalho** tem **abas**, uma aba tem um ou mais **painéis**, e cada painel é um shell.

## Abrir e fechar abas
{: #open-and-close-tabs}

**Nova aba com…**, no botão direito sobre o `+` ou abaixo das abas, oferece seus outros shells, as máquinas salvas e os
agentes que você usou por último. **Abas fechadas recentemente…** lista o que pode ser reaberto.

As abas ficam na barra lateral ou, com `tab_bar_position` em `top`, em uma faixa acima dos painéis. Nas duas, um clique
com o botão do meio fecha uma aba, um clique duplo dá um nome a ela e o botão direito tem o resto.

Uma aba nova começa na pasta do painel em que você estava; `working_directory` nas [configurações](all-settings.md) muda
isso. Em um grupo, ela começa na pasta da última aba do grupo, a menos que *Novas abas começam na pasta do grupo delas*
esteja desligado. Ctrl-Shift-T abre uma, e **Reabrir aba fechada**, Alt-Shift-T, traz de volta a última que você fechou, com suas
divisões e pastas.

Ao fechar, o ttb só pergunta quando algo se perderia: um programa que ainda roda, ou um arquivo com alterações não
salvas. A primeira resposta é *Manter aberto*. *Perguntar antes de fechar* nas configurações faz com que pergunte
sempre, ou nunca.

## Dividir uma aba
{: #split-a-tab}

Ctrl-Shift-D põe um shell novo à direita, Ctrl-Alt-Shift-D abaixo. Em uma aba que está em outra máquina, ou roda um
shell que você escolheu, o painel novo tem o mesmo.

- Alt e uma seta vão para o painel daquele lado. Ir para a esquerda e depois para a direita termina onde você começou.
- Ctrl-B e Shift com `H` `J` `K` `L`, ou Ctrl e uma seta, movem a borda. Com o mouse, arraste a linha.
- *Trocar com o próximo painel* e *Trocar com o painel anterior*, Ctrl-B `}` e `{`, trocam os lugares.
- *Ampliar painel*, Ctrl-Shift-Enter, deixa um painel ocupar a aba. Os outros continuam atrás dele.

## Rolar para trás
{: #scroll-back}

Uma barra de rolagem aparece na borda direita do painel enquanto você rola; arraste-a para ir a qualquer ponto do
histórico. Um painel ampliado avisa disso no canto, e um clique ali traz os outros de volta.

Shift-PageUp e Shift-PageDown andam por páginas. Digitar volta ao fim. Um painel guarda 10.000 linhas, o que
`scrollback_limit` muda para painéis novos, e *Limpar histórico de rolagem* esvazia. Para procurar algo nele, veja
[Encontrar qualquer coisa](search.md#in-the-scrollback).

## Arrastar
{: #dragging}

- Arraste a linha entre dois painéis para dar mais espaço a um deles.
- Na janela, um painel mostra uma alça no meio da linha de cima quando o ponteiro está ali: arraste o painel por ela.
  Com Alt pressionado, arraste de qualquer ponto do painel, o que também funciona em um terminal.
- O lugar onde ele cairia fica tingido. Ao lado de um painel, ele entra naquela linha ou coluna; no meio de um painel,
  os dois trocam de lugar; na borda externa, ele ocupa aquele lado inteiro.
- Arraste a borda da barra lateral, do painel lateral ou de um arquivo aberto para alargá-los; a largura é guardada. Um
  clique duplo na borda volta à largura normal e, em um arquivo, passa de metade para dois terços e para um terço.
- Solte um painel na barra lateral e ele ganha uma aba própria. Arraste uma aba da barra lateral para cima dos painéis e
  ela passa a fazer parte da aba que você vê. Nada é reiniciado.

## Espaços de trabalho
{: #workspaces}

**Novo espaço de trabalho…**, Ctrl-Shift-N, pede um nome e inventa um de duas palavras se você não der nenhum. **Trocar
espaço de trabalho…**, Ctrl-Shift-O, lista todos, junto com os de [outras máquinas](remote-workspaces.md). *Renomear
espaço de trabalho…* e *Excluir espaço de trabalho…* estão em Buscar em tudo; excluir um encerra seus shells.

Uma janela mostra um espaço de trabalho. **Nova janela**, na busca geral, abre outra com um novo espaço de trabalho. **Abrir espaço de trabalho em outra janela** abre uma segunda janela. O mesmo
espaço de trabalho está [em uso em um lugar de cada vez](remote-workspaces.md#one-workspace-two-computers).

## Hibernar
{: #hibernate}

**Hibernar aba**, em *Buscar em tudo* ou no menu de uma aba, encerra os programas dela e guarda o lugar, a pasta e o que
ela mostrava. A barra lateral a marca com `z`; abri-la, ou digitar nela com `ttb send`, inicia os shells de novo, e um
agente continua a sessão dele. Ele pergunta antes quando algo está rodando. **Parar espaço de trabalho…** faz isso com
um espaço de trabalho inteiro.

Isso libera memória sem perder o seu lugar. Na linha de comando é `ttb tab sleep @3` e `ttb ws stop NAME`.
