# Usando o ttb
{: #using-ttb}

`ttb` abre o espaço de trabalho neste terminal, `ttb window` em uma janela própria. Um servidor em segundo plano é o dono
dos shells: feche um ou outro, e eles continuam rodando.

Com o ícone na bandeja ligado, fechar a janela pela moldura deixa o ícone: ele continua dizendo quais agentes precisam de
você, e um clique abre a janela de novo. *Fechar janela (os shells continuam)*, Ctrl-Shift-Q, fecha os dois.

Um **espaço de trabalho** tem **abas**, uma aba tem um ou mais **painéis**, e cada painel é um shell.

![A janela com abas de dois repositórios na barra lateral e um shell à direita.](../assets/manual/tabs-light.webp "As abas ficam sob seu repositório. Os pontos e as letras são agentes, e o fim da linha de status, à direita, diz quem precisa de você.")

## Teclas
{: #keys}

Em um terminal, pressione **Ctrl-B**, solte e pressione a tecla. A janela tem atalhos próprios; mude *Teclas* para `tmux`
nas configurações para usar Ctrl-B lá também.

| | Depois de Ctrl-B | Na janela |
|---|---|---|
| Buscar em tudo: todas as ações, abas e hosts | `Space` | Ctrl-Shift-P |
| Nova aba, fechar painel | `c`, `x` | Ctrl-Shift-T, Ctrl-Shift-W |
| Reabrir uma aba fechada | `T` | Alt-Shift-T |
| Próxima aba, anterior | `n`, `p` | Ctrl-PageDown, Ctrl-PageUp |
| Abas recentes; na janela, segure Ctrl para percorrer a lista | | Ctrl-Tab, Ctrl-Shift-Tab |
| Aba 1 a 9 | `1` … `9` | Alt-1 … Alt-9 |
| Dividir à direita, abaixo | `%`, `"` | Ctrl-Shift-D, Ctrl-Alt-Shift-D |
| Próximo painel, anterior | `o`, `;` | Ctrl-Shift-], Ctrl-Shift-[ |
| Ampliar um painel | `z` | Ctrl-Shift-Enter |
| Redimensionar um painel | `H` `J` `K` `L`, ou Ctrl e uma seta | |
| Trocar de espaço de trabalho, também para [outra máquina](remote.md#workspaces-over-there); Alt-1 a Alt-9 escolhem um pelo número | `w` | Ctrl-Shift-O |
| Buscar no histórico de rolagem | `/` | Ctrl-Shift-F |
| Painel lateral: arquivos, alterações | `e`, `g` | Ctrl-Shift-E, Ctrl-Shift-G |
| Painel lateral: info, busca, GitHub | `i`, `f`, `G` | |
| Próximo agente que precisa de você | `a` | Ctrl-Shift-U |
| Caixa de entrada dos agentes, kanban dos agentes | `A`, `B` | Ctrl-Shift-Y, Ctrl-Alt-Shift-Y |
| [Escrever uma mensagem mais longa](agents.md#writing-a-longer-message) ao agente | `M` | Ctrl-Shift-I |
| Configurações | `s` | Ctrl-, |
| Sair, os shells continuam | `d` | Ctrl-Shift-Q |

Na janela, o prefixo sozinho chega ao programa depois de um segundo, assim como o prefixo com uma tecla que não significa
nada aqui.

*Atalhos de teclado…* em *Buscar em tudo* lista todos e muda os da janela: Enter em um deles, depois pressione as novas
teclas, até quatro em sequência. Esc mantém as antigas, Backspace as retira. Se as teclas já têm outro uso, ele pergunta
antes. Ctrl-E em uma linha volta ao padrão, e *Restaurar todos os padrões…* fica no fim da lista. Um agente também pode ter
um atalho: *Agente: claude* ali, ou `"LaunchAgent:claude"` em `keybindings`.

![A lista de ações, cada uma com suas teclas ou um traço.](../assets/manual/keys-light.webp "Atalhos de teclado…: Enter em uma linha, depois as novas teclas.")

## Abas e rolagem
{: #tabs-and-scrolling}

As abas ficam na barra lateral ou, com `tab_bar_position` em `top`, em uma faixa acima dos painéis. Nas duas, um clique com
o botão do meio fecha uma aba, um clique duplo dá um nome a ela e o botão direito tem o resto.

Uma barra de rolagem aparece na borda direita do painel enquanto você rola; arraste-a para ir a qualquer ponto do
histórico. Um painel ampliado avisa disso no canto, e um clique ali traz os outros de volta.

**Nova aba com…**, no botão direito sobre o `+` ou abaixo das abas, oferece seus outros shells, as máquinas salvas e os
agentes que você usou por último. **Abas fechadas recentemente…** lista o que pode ser reaberto. Com Alt pressionado, as
abas mostram seus números. Um novo espaço de trabalho recebe um nome de duas palavras, que você pode mudar.

**Hibernar aba**, em *Buscar em tudo* ou no menu de uma aba, encerra os programas dela e guarda o lugar, a pasta e o que ela
mostrava. A barra lateral a marca com `z`; abri-la, ou digitar nela com `ttb send`, inicia os shells de novo, e um agente
continua a sessão dele. Ele pergunta antes quando algo está rodando. **Parar espaço de trabalho…** faz isso com um espaço de
trabalho inteiro.

Em todo campo, Ctrl e as setas andam por palavras, com Shift elas selecionam, Ctrl-Backspace e Ctrl-Delete apagam uma
palavra, Ctrl-A seleciona tudo, Ctrl-C, Ctrl-X e Ctrl-V copiam, recortam e colam, Ctrl-Z desfaz e Ctrl-Y refaz.

O que você mais usa vem primeiro em *Buscar em tudo*. Ctrl-E em um espaço de trabalho ali oferece renomeá-lo, pará-lo,
excluí-lo ou abri-lo em outra janela; em uma sessão anterior de agente, bifurcá-la, copiar o ID ou tirá-la da lista.

![Buscar em tudo com a palavra pane digitada: ações, terminais e sessões anteriores de agentes.](../assets/manual/search-light.webp "Buscar em tudo com “pane” digitado. As páginas no topo limitam a um só tipo.")

## Uma aba com worktree
{: #a-tab-with-a-worktree}

**Nova aba com worktree…** dá a uma tarefa um checkout e uma branch só dela. O diálogo sugere um nome livre, a branch de
onde partir e o programa com que abrir, e um agente já pode receber ali a primeira tarefa. Tab vai para o próximo campo, as
setas esquerda e direita escolhem, Enter cria. [Mais sobre esses checkouts](agents.md#a-checkout-per-task).

![Um formulário com os campos nome da worktree, nova branch, branch de base, abrir com, primeira tarefa e comando de preparação.](../assets/manual/worktree-light.webp "Nova aba com worktree…, com o nome que ela sugere.")

Um repositório pode trazer um script que prepara um novo checkout, `.ttb/setup`. Ele só roda depois que você concorda, e o
pedido se repete quando ele muda. Sem um script, o diálogo sugere um comando que combina com o arquivo de lock.

Fechar a última aba de um checkout desses oferece removê-lo. O que não entrou em um commit fica guardado em
`refs/ttb/trash/NAME`.

## Arrastar
{: #dragging}

- Arraste a linha entre dois painéis para dar mais espaço a um deles.
- Na janela, um painel mostra uma alça no meio da linha de cima quando o ponteiro está ali: arraste o painel por ela. Com
  Alt pressionado, arraste de qualquer ponto do painel, o que também funciona em um terminal.
- O lugar onde ele cairia fica tingido. Ao lado de um painel, ele entra naquela linha ou coluna; no meio de um painel, os
  dois trocam de lugar; na borda externa, ele ocupa aquele lado inteiro.
- Arraste a borda da barra lateral, do painel lateral ou de um arquivo aberto para alargá-los; a largura é guardada. Um
  clique duplo na borda volta à largura normal e, em um arquivo, passa de metade para dois terços e para um terço.
- Solte um painel na barra lateral e ele ganha uma aba própria. Arraste uma aba da barra lateral para cima dos painéis e ela
  passa a fazer parte da aba que você vê. Nada é reiniciado.

## A barra lateral
{: #the-sidebar}

As abas são listadas sob o repositório em que estão, e as abas de `ssh` sob sua máquina. As abas fora de qualquer
repositório vêm por último. Um `•` marca uma aba em que algo aconteceu enquanto você estava em outro lugar.
Onde uma linha precisou encurtar um nome, um cartão ao lado do ponteiro o diz por inteiro. A linha sob o ponteiro tem uma
leve tonalidade, e o próprio ponteiro é uma mão onde um clique faz algo e setas sobre uma borda que pode ser puxada.
Ctrl e um clique escolhem mais abas, Shift e um clique, todas até ali; o botão direito sobre elas as move ou fecha juntas.
Uma aba com um agente tem a primeira letra do nome dele, X no caso do Codex: na janela, em cinza no fim; em um terminal, na
frente, sempre na mesma cor para o mesmo agente.

- Clique em um cabeçalho para recolher o grupo, e no `+` no fim dele para abrir uma aba ali.
- Solte arquivos de outro programa em um terminal para digitar os caminhos deles, ou em uma pasta da página Arquivos para
  copiá-los para lá; se o nome já existe, ele pergunta antes. Uma pasta solta na barra lateral vira um grupo fixado. Na
  janela, um arquivo ou uma pasta da página Arquivos pode ser arrastado para outro programa. Em um espaço de trabalho
  remoto, os dois casos copiam entre as máquinas, até 12 MB.
- Um clique no `+5 −1` de uma aba mostra todas as alterações dela em um só diff. Quando todas as abas de um grupo estão na
  mesma branch, a janela a mostra uma vez abaixo do nome do grupo, e um clique ali faz o mesmo.
- Arraste uma aba para cima de outra para tomar o lugar dela. O botão do meio fecha uma aba.
- Clique com o botão direito em uma aba ou um cabeçalho para o resto: renomear, mover para um grupo, copiar a pasta, marcar
  como não lida. Abaixo das abas, o botão direito oferece uma nova aba ou um novo grupo. Os menus abrem no ponteiro. As
  linhas de todo menu podem ser clicadas; um clique fora do menu o fecha. Dicas como `^S salvar` também podem ser clicadas;
  a janela as mostra como botões.
- **Terminal** e **Agentes**, na parte de baixo, alternam entre todas as abas e só os agentes em execução. Um clique em um
  agente mostra só o painel dele; ampliar (Ctrl-B z) traz os outros de volta.

![O menu de uma aba: renomear, mover para um grupo, copiar a pasta, dividir, fechar e mais.](../assets/manual/menu-light.webp "O botão direito sobre uma aba.")

### Grupos fixados
{: #pinned-groups}

Um grupo fixado tem um `◆`, fica acima dos outros e permanece quando está vazio. Todas as janelas do espaço de trabalho
mostram os mesmos.

- **Novo grupo…** em *Buscar em tudo* cria um pelo nome. Arraste abas para ele ou use **Mover aba para o grupo…**.
- **Abrir pasta como grupo…** cria um para uma pasta, e **Fixar como grupo**, no menu do cabeçalho de um repositório,
  também. Abas cuja pasta está dentro dela entram sozinhas; com pastas umas dentro das outras, vale a mais funda.
- Uma aba só sai de um grupo quando você a tira: arraste-a para uma aba ou um cabeçalho abaixo dos grupos fixados.
- **Cor…** no menu do cabeçalho muda a cor do `◆`: uma das cores do tema, ou qualquer outra, como `#7fb4ca`.
- Arraste os cabeçalhos para mudar a ordem dos grupos fixados. *Excluir grupo (as abas ficam)*, no menu dele, mantém as abas
  abertas.

## Endereços e caminhos
{: #addresses-and-paths}

Os sublinhados são desenhados como os programas pedem: duplos, ondulados, pontilhados ou tracejados, e com cor própria.

Na janela, um caminho ou endereço que leva a algum lugar ganha pontos discretos embaixo quando o ponteiro para sobre ele.
Segure Ctrl para vê-lo sublinhado e clique para abri-lo. Um caminho que um programa quebrou em várias linhas também abre, se
o caminho emendado existir. `file:12:5` abre naquela linha e coluna.

Um caminho é contado a partir da pasta do painel e da raiz do repositório dela. Agentes muitas vezes trabalham em outro
lugar, então um caminho com pasta que não está em nenhuma das duas é procurado: nas pastas acima, depois dentro da pasta e
do repositório, depois nas pastas ao lado do repositório. O lugar onde foi encontrado fica lembrado para o painel. No WSL,
`/mnt/c/…` e `C:\…` são tratados como o mesmo lugar.

## Copiar e colar
{: #copy-and-paste}

Ctrl-Shift-C copia e Ctrl-Shift-V cola. Ctrl-V também cola, exceto em programas que ocupam a tela inteira, que recebem a
tecla; `{"keybindings": {"AlternatePaste": ""}}` a entrega também ao shell. Com `copy_join_wrapped`, copiar do Claude Code
junta os parágrafos que ele quebrou na borda do painel, e Ctrl-Alt-C os copia como exibidos.

## No prompt
{: #at-the-prompt}

Com algo digitado, a seta para cima ou Ctrl-P percorre os comandos que começam igual, e a seta para baixo volta ao que você
digitou. Em uma linha vazia, elas fazem o que o seu shell faz.

Um clique põe o cursor na linha que você digita. Selecione parte da linha e digite para substituí-la, apague-a com Backspace
ou recorte-a com Ctrl-X. Ctrl-Z desfaz a última mudança. Isso funciona no bash, no zsh e no fish, onde é também o ttb que
sugere o resto da linha, no lugar do fish. Se um prompt ocupa a maior parte da linha, o que você digita começa na seguinte.

No bash, no zsh e no PowerShell, uma sugestão em cinza, tirada do seu histórico, segue o que você digita: a seta para a
direita a aceita. Tab abre um menu de conclusões com descrições sob a palavra, e Ctrl-R busca no histórico. No menu, Tab e as
setas vão de uma à outra, Enter ou um clique aceita a marcada, e digitar reduz a lista; enquanto nenhuma está marcada, Enter
executa a linha. Quando há mais do que cabe, *Buscar* na borda de baixo, ou Ctrl-F, abre todas em uma caixa grande que
acha qualquer parte de um nome. Tab também conhece os valores que muitas opções aceitam e procura nomes onde o shell está: branches, alvos
do `make`, scripts do `npm`, pacotes do `cargo`, contêineres, units e hosts de `ssh`. Cada um desses recursos pode ser
desligado nas configurações.

![Um shell onde git s foi digitado e o resto, tatus -s, aparece em cinza logo depois.](../assets/manual/suggest-light.webp "“git s” foi digitado, o resto é uma sugestão. A seta para a direita a aceita.")

![Uma lista de comandos do git que começam com ch, cada um com uma descrição.](../assets/manual/complete-light.webp "Tab depois de “git ch”.")

Ctrl-R mostra quando um comando rodou pela última vez e, com `✗`, como ele falhou. O que você rodou com frequência, há pouco
ou nesta pasta vem primeiro. Enter põe um comando no prompt; Alt-Enter, ou Ctrl-Enter na janela, o executa. O histórico é o
arquivo do próprio shell; quando e como um comando terminou é guardado ao lado dele pelo ttb, que só sabe disso para
comandos rodados no ttb.

![Os comandos do histórico, do mais novo ao mais antigo. O primeiro terminou com 2.](../assets/manual/history-light.webp "Ctrl-R. “make lint” acaba de falhar com o código de saída 2.")

Shift-Enter ou Alt-Enter começa outra linha em vez de executar a primeira (Alt-Enter em um terminal), e Enter executa todas.

## Leitores de tela
{: #screen-readers}

A janela diz ao leitor de tela do sistema o que há nela: Orca no Linux, VoiceOver no macOS, Narrador e NVDA no Windows. As
abas, as linhas dos painéis laterais, os menus e *Buscar em tudo*, os campos dos formulários e os botões têm nomes e podem
ser acionados. De um arquivo aberto ele ouve a linha com o cursor; do terminal, a tela inteira. No Linux ele também ouve o
que os programas escrevem, à medida que chega. O que está oculto em um formulário, como uma senha, é informado como uma
quantidade de caracteres.

Nada disso é calculado até que algo peça. No Linux, é quando a área de trabalho diz que há um leitor ligado; para ver isso
sem um leitor, `scripts/reader.py tree` mostra o que ele encontra.

Em um terminal vale o suporte do próprio terminal, já que ali o ttb é texto.

## O painel lateral
{: #the-panel}

Tab passa de uma página a outra, Enter abre uma linha, Escape volta para o shell.

- **Arquivos:** `.` mostra os arquivos ocultos, `/` vai a um arquivo pelo nome, e as letras à direita são o que o git diz.
  `m` ou o botão direito oferece novos arquivos e pastas, renomear, excluir e copiar o caminho. Um arquivo abre em um
  pequeno editor: Ctrl-S salva, Ctrl-Z e Ctrl-Y desfazem e refazem, Ctrl-F busca, Alt-Z quebra linhas longas. Shift com as
  setas, arrastar ou um clique duplo seleciona, com Ctrl por palavras, e Ctrl-A seleciona tudo; Ctrl-C copia, Ctrl-X recorta
  e digitar substitui. A linha e a coluna estão no título. Quando outro programa muda o arquivo, ele é lido de novo; se você
  tinha digitado algo, é avisado, e salvar pergunta antes. Cada aba tem seus próprios arquivos abertos, que voltam depois de
  um reinício, e os põe ao lado ou sobre a janela inteira por conta própria (*Documento: preencher a janela ou ao lado*).
  Ctrl-O mostra formatados os arquivos Markdown e Mermaid, e volta.

  ![Um arquivo TypeScript no editor, com o nome e botões para salvar, buscar e substituir no topo.](../assets/manual/editor-light.webp "Um arquivo no editor, com uma marca em cada linha alterada.")

  - *Vários arquivos:* uma aba guarda os arquivos que você abre; os nomes ficam no topo, e `●` marca os não salvos. Clique
    em um ou use Alt-PageUp e Alt-PageDown. Escape fecha o que está na frente.
  - *No nome:* **Baixar** põe o arquivo em `~/Downloads` deste computador, também a partir de outra máquina. O botão direito
    em um nome tem *Mostrar em Arquivos*, que abre a árvore com o arquivo escolhido, seja qual for o projeto dele, *Copiar
    caminho* e mais.
  - *Vários cursores:* Ctrl-D seleciona a palavra, depois a próxima igual a cada toque; Ctrl-Alt-Up e Ctrl-Alt-Down
    acrescentam um cursor acima ou abaixo. Digitar, apagar e colar acontecem em todos. Escape deixa um só.
  - *Tamanho:* na janela, Ctrl-+, Ctrl-\- e Ctrl-0 mudam só o texto do editor enquanto o cursor está nele, e Ctrl com a roda,
    o que está sob o ponteiro, de 50 a 300 %. Isso fica guardado em `editor_zoom`.
  - *Ir a algum lugar:* o título diz em que função ou tipo você está. *Ir para o arquivo…* também aceita `name:12` e
    `name:12:5`. Ctrl-G vai para uma linha ou `line:column`, Ctrl-T para uma função, um tipo ou um título pelo nome
    (encontrado pela aparência das linhas, não por um servidor de linguagem; o lugar aparece enquanto você escolhe), Ctrl-]
    para o parêntese correspondente. F3 e Shift-F3 encontram o próximo e o anterior.
  - *Mudar:* Ctrl-R substitui o próximo, todos ou o que está na seleção. Ctrl-/ comenta linhas, Alt-Up e Alt-Down as movem,
    Alt-Shift-Down as duplica, Ctrl-K as exclui, Tab e Shift-Tab mudam o recuo. Juntar, ordenar, maiúsculas e minúsculas e
    remover espaços no fim das linhas estão em *Buscar em tudo*.
  - *Com um servidor de linguagem:* quando o servidor de uma linguagem está instalado, ele inicia com o primeiro arquivo
    dela e termina um minuto depois que o último é fechado. O que está errado é sublinhado, contado no título e dito na
    última linha da tela quando o cursor está ali; *Problemas* (F8 no editor) lista tudo isso para todos os arquivos
    abertos. Nomes são oferecidos enquanto você digita e com Ctrl-Space: as setas para cima e para baixo escolhem, Tab ou
    Enter aceita, Escape dispensa. Uma chamada mostra seus argumentos. F12 ou Ctrl-clique vai para onde algo é definido,
    Shift-F12 lista onde é usado, F1 diz o que é, F2 renomeia no projeto inteiro, Ctrl-. (ou Alt-.) oferece correções,
    Shift-Alt-F formata o arquivo. Alt-Left volta para onde você estava e Alt-Right avança de novo. *Ir para o nome no
    projeto…* está em *Buscar em tudo*. Isso vale para arquivos deste computador; `editor_lsp` o desliga. O ttb não instala
    servidores. Ele procura estes:

    | Arquivos | Servidor |
    |---|---|
    | Rust | `rust-analyzer` |
    | TypeScript, JavaScript | `typescript-language-server`, ou `tsc` a partir do TypeScript 7 |
    | Python | `pyright-langserver`, ou `pylsp` |
    | Go | `gopls` |
    | C, C++ | `clangd` |
    | Blood | `blood` |

  - *Duas metades:* Ctrl-\ mostra o mesmo arquivo duas vezes, lado a lado; abra outro arquivo e cada metade tem o seu. F6 ou
    um clique vai para a outra metade, a roda rola a que está sob o ponteiro, Escape fecha a metade em que você está e deixa
    o arquivo dela aberto.
  - *Como está gravado:* UTF-8 com ou sem BOM, UTF-16, GB18030 (e com ele GBK e GB2312) e Windows-1252 são lidos e gravados
    como eram, e os fins de linha também; *Codificação…* e *Fins de linha: LF ou CRLF* os mudam. Um `.editorconfig` define o
    recuo, os espaços no fim das linhas e o último fim de linha. *Salvar como…* (Alt-S) pergunta antes de gravar por cima de
    um arquivo.
  - *O que você alterou:* uma marca ao lado do número é verde para linhas novas, azul para alteradas e vermelha onde linhas
    sumiram, em comparação com o que está preparado no git. F7 e Shift-F7 vão de uma à outra. Um clique em uma marca mostra o
    que havia ali e pode trazê-lo de volta.
  - O botão direito tem as mais usadas destas ações, *Mostrar em Arquivos* e *Passar ao agente*, que digita `@file#L3-9`
    para o agente da aba.

  Diagramas Mermaid dentro de Markdown são desenhados: fluxogramas, sequências, estados, classes, entidades, gráficos de
  pizza e de Gantt, mapas mentais e linhas do tempo. Outros tipos continuam como código. `d` ou um clique duplo mostra um diagrama
  sozinho: `+`, `-` ou Ctrl e a roda mudam o tamanho dele na janela, as setas, a roda ou arrastar o movem, `0` ou um clique
  duplo o ajusta, e Escape volta. Uma imagem em uma linha só dela também é mostrada ali; em issues e pull requests, só quando
  o GitHub a hospeda, para que ninguém mais saiba que você os lê. Imagens (PNG, JPEG, GIF, WebP, BMP, ICO, SVG) abrem como
  imagens, seja qual for o nome, em um terminal como blocos coloridos. Ctrl e a roda, ou `+` e `-`, aproximam e afastam; a
  roda, arrastar ou as setas andam por ela. `0` ajusta a imagem e `1` a mostra no tamanho real, assim como as palavras no
  título e um clique duplo.
  Ctrl-O em qualquer outro arquivo mostra os bytes dele, como sempre acontece com arquivos que não são texto. Digite sobre os
  dígitos, ou pressione Tab para digitar sobre o texto ao lado. Ali, Ctrl-F aceita texto, `x1f 8b` para bytes e `@1f0` para
  uma posição. A última linha diz o que os bytes no cursor são como números. Arquivos de até 4 GiB abrem assim, uma parte de
  cada vez, e salvar grava só os bytes que você alterou; em outra máquina, alcançada só por ssh, o limite é 16 MB.
  *Salvar em Downloads* e *Copiar a imagem* (na janela) estão no menu do botão direito.
- **Info:** o shell, a pasta, a branch, as alterações, os processos e as portas do painel, com o processador e a memória que
  cada processo usa. *Adicionar encaminhamento…* abaixo das portas (ou `+`) abre um formulário: uma porta basta. Em um painel
  desta máquina, ele pergunta para qual máquina salva é. Enter copia uma branch ou um host, abre as alterações ou oferece o
  que pode ser feito com a pasta.

  ![A página Info com o painel, o shell, a pasta, a branch, as alterações, os processos e as portas.](../assets/manual/info-light.webp "A página Info de um painel.")

- **Busca:** busca enquanto você digita, nos repositórios de todos os painéis, o deste primeiro. Alt-C diferencia maiúsculas,
  Alt-W busca palavras inteiras e Alt-R aceita uma expressão regular, assim como texto entre barras, como `/fn \w+/`. A seta
  para baixo vai para os resultados, e Enter em um arquivo o recolhe. Arquivos ocultos entram na busca quando a página
  Arquivos os mostra. São mostrados no máximo 2.000 resultados, e 100 por arquivo.
- **Alterações:** `s` prepara ou retira do preparo, `a` prepara tudo, `c` faz o commit, `p` faz o push, `h` mostra o
  histórico. Com painéis em vários repositórios, a primeira linha troca entre eles.
  `x` descarta uma alteração depois que você digita yes. `m` ou o botão direito oferece mais: em um arquivo em conflito, ficar
  com o seu lado ou com o deles; em um grupo, fazer commit, stash ou descartar tudo. Uma branch que ninguém mais tem pode ser
  publicada, e um merge, rebase, cherry-pick ou revert que parou pode continuar ou ser abortado.
  *Abrir todas as alterações*, no menu de um grupo e em *Buscar em tudo*, mostra tudo em um só diff, também os arquivos
  novos. Arquivos com mais de 400 linhas alteradas vêm recolhidos, e são mostrados no máximo 300 arquivos. Enter em uma linha
  de um diff abre o arquivo ali, ou o expande. A barra de espaço recolhe e expande o arquivo no cursor, `z` todos eles. Um
  diff aberto acompanha os arquivos.
  `/` mostra só arquivos com um certo texto no caminho, e `t` põe os arquivos sob suas pastas, onde `s` em uma pasta prepara
  tudo o que há nela.

  ![A página Alterações: um arquivo preparado, dois alterados e um que o git não conhece.](../assets/manual/changes-light.webp "A página Alterações. M é alterado, ? é novo para o git.")

- **Histórico:** Enter mostra um commit, `a` alterna entre todas as branches e esta, `/` filtra pela mensagem.
  `m` oferece o menu de um commit: fazer checkout dele, criar uma branch a partir dele, cherry-pick, revert, redefinir a
  branch para ele ou copiar o SHA. Uma redefinição Hard pergunta antes, porque perde alterações que não entraram em um commit.
- **GitHub:** issues e pull requests do repositório, primeiro os de atividade mais recente, 50 por vez com *Carregar mais*.
  `i` e `p` alternam entre eles, `o` entre abertos e fechados, `l` mostra só uma etiqueta, `u` escolhe o remoto (um fork começa
  com `upstream`), `d` mostra o diff inteiro de um pull request, `b` abre a linha no navegador e `r` lê de novo.
  `/` ou o campo no topo busca neles: nos títulos e, com *Buscar em*, também nos textos e comentários. O botão direito, ou `m`, mostra
  o que dá para fazer com uma linha: abrir no navegador, copiar o link, comentar ou enviar a um agente. `c` escreve um comentário, o que
  exige um login com permissão; Ctrl-S envia, e um comentário fechado sem enviar fica guardado enquanto o ttb está aberto. `a` envia ao
  agente em primeiro plano, ou deixa escolher um; você vê a mensagem antes de ela sair. Num pull request o agente também pode fazer o
  checkout, e `w` começa o trabalho numa issue em uma worktree própria. O que não pôde ser carregado diz por quê, com *Tentar de novo* embaixo.
  Enter abre uma linha como página, com os comentários; `n` vai ao próximo, e comentar, agente e mais ficam no canto superior direito. Um pull request então lista os arquivos dele embaixo, e Enter em um abre o patch. Pull
  requests que dependem uns dos outros ficam juntos, ligados por uma linha, e o da branch em checkout aqui também fica no
  topo. Abaixo de cada um aberto está a situação dele: `✓5` verificações passaram, `✗1/5` falharam, `●3/5` passaram e
  o resto ainda está em andamento, se está aprovado ou se pedem mudanças, e conflitos. Isso é lido a cada 20 segundos e exige um login. A página tem
  todas as verificações, quem o revisou e se é possível fazer o merge.
  Com várias contas no GitHub CLI, uma que consiga ver o repositório é encontrada e guardada para o dono dele.
  O login é `GH_TOKEN`, `GITHUB_TOKEN` ou o do GitHub CLI; repositórios públicos funcionam sem login, com 60 pedidos por hora.
  O ttb pergunta a partir do seu computador, também para um espaço de trabalho remoto, e só enquanto a página está aberta. Ele
  precisa do `curl`. O GitHub Enterprise não é suportado.

  ![A página GitHub com uma lista de issues abertas e suas etiquetas.](../assets/manual/github-light.webp "As issues do repositório, primeiro as de atividade mais recente.")

  ![A página de uma issue, com a descrição e dois comentários.](../assets/manual/issue-light.webp "A página de uma issue. Comentar, agente e mais ficam no canto superior direito.")


Quando o painel está em `ssh`, a página Arquivos mostra [a outra máquina](remote.md#files).

## Neovim
{: #neovim}

*Editar arquivos com o seu Neovim* em Configurações, Editor (`editor_neovim`) põe o seu próprio Neovim no lugar do texto do
editor, com seu `init.lua`, seus plugins e suas teclas, no terminal e na janela. Ele precisa do Neovim 0.10 ou mais novo no
computador que mostra o ttb. Ele é procurado no `PATH`, depois onde os gerenciadores de pacotes o põem: Homebrew, MacPorts,
Nix, Snap, `bob` e `~/.local/bin`; no Windows, `Program Files\Neovim`, `AppData\Local\Programs\Neovim`, Scoop e Chocolatey.

![O Neovim na janela com dois arquivos lado a lado, três linhas selecionadas em um deles.](../assets/manual/neovim-light.webp "Seu próprio Neovim no lugar do editor, aqui com dois arquivos lado a lado.")

- **Arquivos:** os nomes no topo continuam lá, e `●` marca os não salvos. Um arquivo aberto de qualquer lugar do ttb abre ali,
  na linha dele; `:e` acrescenta um nome, e `:q`, `:wq` e `:bd` tiram um. `:qa` fecha todos. `:q` não perde texto não salvo;
  `:q!` perde.
- **Teclas:** todas são do Neovim, exceto os atalhos da janela (*Atalhos* nas configurações os mostra e muda) e Ctrl-B no
  terminal: pressione-o duas vezes para o do Neovim. Ctrl-S salva, a menos que você tenha dado outro sentido a ele. Na
  janela, ele distingue teclas que um terminal não consegue distinguir, como Ctrl-I e Tab.
- **O resto do ttb** funciona com o texto dele: *Ir para a linha…*, *Substituir…*, comentários, ordenação e as outras ações de
  *Buscar em tudo*, e passar uma seleção a um agente. `u` as desfaz.
- **Área de transferência:** `"+` e `"*` são a área de transferência da janela. O Neovim a usa para tudo com
  `vim.o.clipboard = "unnamedplus"`.
- **Arquivos em outras máquinas** são lidos e salvos pelo ttb, então não precisam de um Neovim lá. Servidores de linguagem e
  outros programas que o Neovim inicia não os veem.
- **Servidores de linguagem** são os que você configurou no Neovim. O ttb não inicia nenhum para ele.
- **Texto não salvo:** se o Neovim terminar sozinho, o que você digitou está no editor do próprio ttb, não salvo; *Iniciar o
  Neovim de novo* está em *Buscar em tudo*. Se o ttb for fechado ou morto, o arquivo de swap do Neovim tem o texto, e abrir o
  arquivo pergunta se é para recuperá-lo. Para arquivos em outras máquinas não há arquivo de swap.
- **Fora do Neovim:** imagens, bytes, alterações e prévias são mostrados pelo ttb como antes. Vários cursores e *Editor em duas
  metades* são do nosso editor; ali, Ctrl-\ é do Neovim, que tem suas próprias janelas (`:vsplit`).
