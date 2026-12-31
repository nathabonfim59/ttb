# Histórico de commits
{: #commit-history}

Ctrl-Shift-G e depois `h`, ou *Histórico de commits* em Buscar em tudo, mostra os commits de todas as branches em uma
página própria. Cada branch é uma linha sem interrupções, e a branch principal fica com a primeira. Em um terminal
funciona do mesmo jeito.

![A página do histórico: as linhas de quatro branches com um commit em cada linha, e o autor, a mensagem e os arquivos de um deles ao lado da lista.](../assets/manual/commits-light.webp "Todas as branches de um projeto. Os detalhes do commit escolhido ficam à direita.")

## Abaixo das alterações
{: #below-the-changes}

*Histórico*, abaixo dos arquivos alterados na [página Alterações](changes.md), mostra os últimos commits desta branch e
fica aberto ou fechado como você o deixou. O que ainda falta puxar e enviar vem primeiro, com pontos vazios. Um clique em
um commit, ou Enter, mostra os arquivos dele logo abaixo, e um clique em um deles mostra o que o commit mudou ali. `o`
mostra de uma vez todas as alterações de um commit. Na janela, parar o ponteiro em um commit mostra a mensagem inteira,
quem o fez e quanto ele mudou.

## A página de todos os commits
{: #the-page-of-all-commits}

Ao lado da lista, ou abaixo dela quando há menos espaço, fica o que se sabe do commit em que você está: quem o fez e
quando, a mensagem inteira e os arquivos. Um clique em um arquivo abre as alterações dele, e fechá-las leva de volta à
lista. Branches e tags têm seus nomes em pequenas molduras.

| Tecla | |
|---|---|
| Cima, Baixo, PageUp, PageDown, Home, End | percorrem os commits; os mais antigos são lidos quando você chega perto do fim |
| Enter, clique duplo | as alterações do commit |
| Tab, Direita | aos arquivos dele, onde Enter abre um; Esquerda ou Esc volta |
| `/` | busca |
| `a` | todas as branches, ou só esta |
| `b` | mostra ou recolhe as branches já mescladas |
| `m`, botão direito | o menu do commit: checkout, criar uma branch dele, cherry-pick, revert, redefinir a branch para ele, copiar o SHA |
| `y` | copia o SHA |
| Esc | limpa a busca, depois fecha |

Uma redefinição Hard pergunta antes, porque perde alterações que não entraram em um commit.

Em um projeto com muitos commits, o git pode levar segundos para uma lista, e a página diz *Carregando…* enquanto isso.
`git commit-graph write --reachable`, uma única vez, torna isso rápido; nada muda nos commits.

## Buscar nos commits
{: #search-the-commits}

A busca percorre as mensagens de todos os commits, não só dos que estão na lista, ou encontra um commit pelo SHA. Com uma
palavra na frente, ela procura em outro lugar:

| Busca | Encontra commits |
|---|---|
| `author:ada` | de alguém com isso no nome |
| `file:cart` | que mudaram um arquivo com isso no caminho |
| `code:total(` | que incluíram ou removeram esse texto |

Várias palavras restringem o resultado, e aspas mantêm palavras juntas.

## Branches já mescladas
{: #merged-branches}

Branches cujo pull request entrou na principal com squash ficam recolhidas, embora o próprio git não as conte como
mescladas: o ttb compara o que a branch mudou com os commits da branch principal. A página diz quantas são, e um botão as
mostra; os detalhes então dizem qual commit tem as alterações delas. Uma branch que foi alterada ao ser mesclada continua
na lista.

## O histórico de um arquivo
{: #the-history-of-a-file}

*Histórico do arquivo*, no menu de um arquivo em *Arquivos*, nas alterações, em um commit ou no topo de um arquivo
aberto, mostra só os commits que mudaram aquele arquivo, também de antes de ele ser renomeado. Enter mostra o que um
commit fez nele, `o` tudo o que o commit mudou.
