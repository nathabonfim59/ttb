# Arquivos
{: #files}

Ctrl-Shift-E, ou Ctrl-B `e`, mostra os arquivos do repositório, ou da pasta quando ela não está em um.

Quando o painel está em `ssh`, a página Arquivos mostra [a outra máquina](remote-files.md).

## Encontrar e abrir
{: #find-and-open}

- Enter abre um arquivo, ou abre e fecha uma pasta.
- `.` mostra os arquivos ocultos, `/` vai a um arquivo pelo nome. Os nomes têm a cor do que o git diz, com a letra dele à
  direita; um ponto marca uma pasta com alterações dentro.
- `m` ou o botão direito oferece novos arquivos e pastas, renomear, excluir e copiar o caminho.
- Ctrl-C copia o arquivo ou a pasta da linha, Ctrl-X recorta e Ctrl-V cola, com Cmd no Mac; o menu também tem isso, e
  *Duplicar*. Em uma pasta, cola dentro dela; em um arquivo, ao lado dele. Se o nome já existe, a cópia vira
  `name copy.md`, depois `name copy 2.md`. Em um espaço de trabalho remoto, tudo acontece naquela máquina. Escape esquece o que foi recortado. Depois de Ctrl-C, o caminho pode ser colado
  em um terminal.
- *Ir para o arquivo* lista primeiro os nomes, cada um com a sua pasta, e os usados há pouco no topo. Enter abre e Alt-Enter
  abre ao lado do arquivo da frente; `name:12` vai a uma linha.
- Um nome novo é digitado na própria linha. Abaixo dela aparece por que um nome não pode ser usado, Escape deixa tudo como
  estava, e nada do que já existe é substituído.
- Pastas com uma única pasta dividem a linha com ela, como `src/checkout`; o que você faz ali vale para a última delas.
- A árvore mostra onde está o arquivo da frente, a não ser que você esteja trabalhando na árvore.
- As pastas que contêm a primeira linha ficam no topo enquanto a lista rola. Um clique em uma delas vai até ela.

Os três últimos podem ser desligados nas configurações, na parte da barra lateral e do painel.

Cada aba tem seus próprios arquivos abertos, que voltam depois de um reinício, e os põe ao lado ou sobre a janela
inteira por conta própria (*Documento: preencher a janela ou ao lado*).

Uma aba guarda os arquivos que você abre; os nomes ficam no topo, e `●` marca os não salvos. Clique em um ou use
Alt-PageUp e Alt-PageDown. Escape fecha o que está na frente; o `×` de uma aba ou o botão do meio fecha
qualquer um. Com alterações não salvas, pergunta antes.

Um clique na árvore ou em um resultado da busca só mostra o arquivo: o nome fica inclinado, e o próximo toma o lugar dele.
Dois cliques, uma mudança ou *Manter aberto* no botão direito o mantêm, e Enter na árvore também. `editor_previews`
desliga isso. Arraste um nome para mudá-lo de lugar; Escape cancela. A seta no fim da linha (`▾` em um terminal) lista
todos os arquivos abertos.

**Baixar** põe o arquivo em `~/Downloads` deste computador, também a partir de outra máquina. O botão direito em um nome
tem *Mostrar em Arquivos*, que abre a árvore com o arquivo escolhido, seja qual for o projeto dele, *Copiar caminho* e
mais.

As letras são as do `git status`: `M` está alterado, `A` está no stage como novo, `?` é novo para o git, `!` está em
conflito.

## Ao lado do terminal, ou no lugar dele
{: #beside-the-terminal-or-instead-of-it}

Um arquivo abre ao lado dos terminais. Ctrl-Shift-Enter nele, ou *Documento: preencher a janela ou ao lado*, o faz
ocupar o espaço e o põe de volta ao lado. Ctrl-Shift-. alterna entre o arquivo e o shell. *Documento: um terço da
largura*, *metade da largura* e *dois terços da largura* definem a parte dele, ou arraste a borda.

*Abrir arquivos* nas configurações, *Editor*, escolhe como o próximo abre.

## Soltar e arrastar
{: #drop-and-drag}

Solte arquivos de outro programa em um terminal para digitar os caminhos deles, ou em uma pasta da página Arquivos para
copiá-los para lá; se o nome já existe, ele pergunta antes. Uma pasta solta na barra lateral vira um grupo fixado. Na
janela, um arquivo ou uma pasta da página Arquivos pode ser arrastado para outro programa. Em um espaço de trabalho
remoto, soltar em uma pasta copia para aquela máquina, até 12 MB. Arrastar um arquivo de outra máquina não o baixa; o
botão direito, *Baixar*, sim. `files_drag_downloads` permite arrastá-los para outros programas.

Arraste um arquivo ou pasta da página Arquivos para um terminal para digitar o caminho dele, como é na máquina onde ele
está. Arquivos soltos em um terminal de um espaço de trabalho remoto são copiados antes para aquela máquina, de qualquer tamanho.
[Agentes](agents.md#pictures-and-files) diz para onde eles vão. Se o terminal está em `ssh` e Arquivos mostra os arquivos
do próprio espaço de trabalho, o arquivo também é copiado antes para aquela máquina.

## Markdown e diagramas
{: #markdown-and-diagrams}

Ctrl-O mostra formatados os arquivos Markdown e Mermaid, e volta.

Diagramas Mermaid dentro de Markdown são desenhados: fluxogramas, sequências, estados, classes, entidades, gráficos de
pizza e de Gantt, mapas mentais e linhas do tempo. Outros tipos continuam como código.

`d` ou um clique duplo mostra um diagrama sozinho: `+`, `-` ou Ctrl e a roda mudam o tamanho dele na janela, as setas, a
roda ou arrastar o movem, `0` ou um clique duplo o ajusta, e Escape volta.

Uma imagem em uma linha só dela também é mostrada ali; em issues e pull requests, só quando o GitHub a hospeda, para que
ninguém mais saiba que você os lê.

## Imagens
{: #pictures}

Imagens (PNG, JPEG, GIF, WebP, BMP, ICO, SVG) abrem como imagens, seja qual for o nome, em um terminal como blocos
coloridos. Ctrl e a roda, ou `+` e `-`, aproximam e afastam; a roda, arrastar ou as setas andam por ela. `0` ajusta a
imagem e `1` a mostra no tamanho real, assim como as palavras no título e um clique duplo.

*Salvar em Downloads* e *Copiar a imagem* (na janela) estão no menu do botão direito.

## Qualquer arquivo como bytes
{: #any-file-as-bytes}

Ctrl-O em qualquer outro arquivo mostra os bytes dele, como sempre acontece com arquivos que não são texto. Digite sobre
os dígitos, ou pressione Tab para digitar sobre o texto ao lado.

Ali, Ctrl-F aceita texto, `x1f 8b` para bytes e `@1f0` para uma posição. A última linha diz o que os bytes no cursor são
como números.

Arquivos de até 4 GiB abrem assim, uma parte de cada vez, e salvar grava só os bytes que você alterou; em outra máquina,
alcançada só por ssh, o limite é 16 MB.
