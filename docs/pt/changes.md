# Alterações e histórico
{: #changes-and-history}

Ctrl-Shift-G, ou Ctrl-B `g`, mostra o que o git diz sobre o repositório do painel, em grupos: conflitos, arquivos
alterados e arquivos novos. Acima deles fica a mensagem do próximo commit.

![A página Alterações: a mensagem, o botão e os arquivos alterados com as suas caixas.](../assets/manual/changes-light.webp "A página Alterações. M é alterado, ? é novo para o git.")

## De uma alteração a um commit
{: #from-a-change-to-a-commit}

1. Clique em um arquivo, ou vá até ele e tecle Enter, para ver o que mudou. Com um diff aberto, as setas mostram o do
   próximo arquivo.
2. Marque os arquivos que entram no commit, com um clique na caixa deles ou com `s`. A caixa de uma pasta ou de um
   título vale para todos os arquivos abaixo, e `a` põe tudo no stage.
3. `c` ou um clique leva à mensagem. Enter faz uma nova linha, e Escape volta aos arquivos.
4. Ctrl-Enter (Cmd-Enter no macOS) ou o botão faz o commit do que está marcado. Em um terminal é Ctrl-S.
5. `p` faz o push.

Uma caixa com um traço quer dizer que só uma parte do arquivo está no stage: algumas das alterações, ou ele mudou de novo
depois. Um clique põe o resto, e mais um tira tudo.

O botão diz quantos arquivos entram no commit. Quando ele não pode ser usado, parar o ponteiro nele mostra o motivo. Nada
que você não marcou vai para o stage. A seta ao lado, ou `C`, tem as outras formas: *Commit e push…*, *Commit e
sincronizar…*, *Commit de tudo…* e *Commit (emendar)…*, que traz a última mensagem para ser mudada.

Cada repositório guarda a sua mensagem enquanto o ttb está aberto, também quando você vai a outro lugar ou o commit
falha. Ela só some quando o git fez o commit. O que o git ou um hook disse fica abaixo do botão; um clique ali, ou `w`, mostra
tudo.

O mesmo, e também *Fazer stash de tudo*, *Pull*, *Trocar de branch…* e *Criar branch…* estão em
Buscar em tudo. Se o git recusa algo, as palavras dele aparecem na linha de status.

Com painéis em vários repositórios, a primeira linha troca entre eles. Um clique na branch ao lado do título troca de
branch.

`x` descarta uma alteração depois que você pressiona *Descartar*.

`m` ou o botão direito oferece mais: em um arquivo em conflito, ficar com o seu lado ou com o deles; em um grupo, fazer
commit, stash ou descartar tudo.

Uma branch que ninguém mais tem pode ser publicada, e um merge, rebase, cherry-pick ou revert que parou pode continuar
ou ser abortado.

## Ler um diff
{: #read-a-diff}

*Abrir todas as alterações*, no menu de um grupo e em *Buscar em tudo*, mostra tudo em um só diff, também os arquivos
novos. Arquivos com mais de 400 linhas alteradas vêm recolhidos, e são mostrados no máximo 300 arquivos.

Cada arquivo tem um cabeçalho com o nome, a pasta e quantas linhas entraram e saíram. Abaixo ficam os números de linha
dos dois lados, `+` ou `-`, e o código. As palavras que mudaram em uma linha se destacam. As linhas sem alteração são
recolhidas, menos três em volta de cada alteração: um clique ou Enter em *5 linhas sem alteração* as mostra. O que você
copia é o código, sem números nem sinais.

| Tecla | |
|---|---|
| `n`, `p` | próxima alteração e a anterior, como F7 e Shift-F7 |
| `s` | prepara a alteração no cursor, ou desfaz isso; em um cabeçalho, o arquivo inteiro |
| `x` | descarta, depois que você pressiona *Descartar* |
| Enter | abre o arquivo naquela linha, ou o que está recolhido |
| Espaço, `z` | recolhe ou expande o arquivo no cursor, ou todos |
| Tab | vai para a outra coluna |

A alteração no cursor ou sob o ponteiro tem botões para o mesmo. O diff de um commit ou de um pull request é só para
leitura. Um diff aberto acompanha os arquivos.

*Alternar tipo de diff* alterna entre duas colunas e uma. Duas precisam de espaço para 100 caracteres; com menos, há uma
até haver espaço de novo. Um clique no `+5 −1` de uma aba na barra lateral abre o mesmo diff.

## Muitos arquivos
{: #many-files}

`/` mostra só arquivos com um certo texto no caminho, e `t` põe os arquivos sob suas pastas, onde a caixa de
uma pasta, ou `s` nela, prepara tudo o que há ali.

## Histórico
{: #history}

`h` nesta página, ou *Histórico de commits* em Buscar em tudo, mostra os commits.

Enter mostra um commit, `a` alterna entre todas as branches e esta, `/` filtra pela mensagem. `m` oferece o menu de um
commit: fazer checkout dele, criar uma branch a partir dele, cherry-pick, revert, redefinir a branch para ele ou copiar
o SHA. Uma redefinição Hard pergunta antes, porque perde alterações que não entraram em um commit.

## Quando algo atrapalha
{: #when-something-is-in-the-way}

- *not in a git repository*: a pasta do painel não está em um. Entre nele com `cd`, e a página acompanha.
- Um push que pede uma senha falha, pois ninguém poderia responder ali. Faça o push uma vez no shell, ou configure uma
  chave ou um gerenciador de credenciais para o git.
- O `git` precisa estar instalado na máquina em que o shell está.
