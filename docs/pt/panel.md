# O painel lateral
{: #the-panel}

O painel lateral, à direita, mostra o que pertence ao painel da frente: seus processos, os arquivos em volta e o
repositório.

| Página | Abre com | Em um terminal |
|---|---|---|
| Info | *Painel lateral: info* | Ctrl-B `i` |
| [Arquivos](files.md) | Ctrl-Shift-E | Ctrl-B `e` |
| [Busca](search.md#in-files) | *Painel lateral: busca* | Ctrl-B `f` |
| [Alterações](changes.md) | Ctrl-Shift-G | Ctrl-B `g` |
| [Worktrees](worktrees.md#the-page-of-all-worktrees), com o módulo ligado | *Painel lateral: Worktrees* | |
| [GitHub](github.md) | *Painel lateral: GitHub* | Ctrl-B `G` |

A mesma tecla de novo o fecha. Ctrl-Shift-J só mostra ou esconde o painel lateral, na página em que estava.

## Mover-se nele
{: #move-around}

Na janela, uma faixa de símbolos na borda direita tem um para cada página. O da página aberta fica aceso: um clique nele
esconde o painel lateral, um clique em outro troca de página. *Alterações* mostra quantos arquivos mudaram. Pare o ponteiro
sobre um símbolo para ver o nome e as teclas. Escondido, o painel lateral leva a faixa junto, e o pequeno símbolo no fim da
barra de status traz os dois de volta.

Ao lado do nome da página ficam o projeto ou o branch e o que se pode fazer ali: em *Arquivos*, novo arquivo, nova pasta,
recolher todas as pastas e mostrar arquivos ocultos. Em um terminal, as páginas são uma linha de palavras.

Tab passa de uma página a outra, Enter abre uma linha, Escape volta para o shell.

Up e Down escolhem uma linha, `r` lê de novo a maioria das páginas, e um clique direito ou `m` mostra o que pode ser
feito com uma linha. Letras como `s`, para *stage*, só valem enquanto o painel lateral está com o teclado. Escape o
devolve ao shell e deixa o painel lateral aberto.

Arraste a borda para mudar a largura. Quando aparecer *a janela é estreita demais para o painel*, alargue a janela ou
esconda a barra lateral com Ctrl-Shift-B. O ttb lembra se ele está aberto, em que página e com que largura.

## Info
{: #info}

O shell, a pasta, a branch, as alterações, os processos e as portas do painel, com o processador e a memória que cada
processo usa.

Enter copia uma branch ou um host, abre as alterações ou oferece o que pode ser feito com a pasta.

![A página Info com o painel, o shell, a pasta, a branch, as alterações, os processos e as portas.](../assets/manual/info-light.webp "A página Info de um painel.")

- O processo marcado com `*` é o que está na frente e recebe suas teclas. A parte do processador é a desde a última
  leitura, de um núcleo.
- Quando um agente roda ali, o status dele está na lista. Em um espaço de trabalho em outra máquina, *Latência* é quanto
  tempo uma mensagem leva para ir e voltar.
- As portas em que um programa escuta estão no fim. Enter abre uma no navegador.

*Adicionar porta…* abaixo das portas (ou `+`) abre um formulário: uma porta basta. Em um painel desta máquina, ele pergunta
para qual máquina salva ela é. O botão direito em uma porta, ou `m`, abre um menu, que pode salvá-la na máquina.

[Portas](ports.md) tem mais sobre isso.
