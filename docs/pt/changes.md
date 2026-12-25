# Alterações e histórico
{: #changes-and-history}

Ctrl-Shift-G, ou Ctrl-B `g`, mostra o que o git diz sobre o repositório do painel, em grupos: conflitos, no stage,
alterados e arquivos novos.

![A página Alterações: um arquivo preparado, dois alterados e um que o git não conhece.](../assets/manual/changes-light.webp "A página Alterações. M é alterado, ? é novo para o git.")

## De uma alteração a um commit
{: #from-a-change-to-a-commit}

1. Vá até um arquivo. Enter mostra o que mudou nele.
2. `s` o põe no stage, e `s` em um arquivo no stage o tira. `a` põe tudo.
3. `c` pede uma mensagem e faz o commit do que está no stage.
4. `p` faz o push.

*Commit e push…*, *Commit (emendar)…*, *Fazer stash de tudo*, *Pull*, *Trocar de branch…* e *Criar branch…* estão em
Buscar em tudo. Se o git recusa algo, as palavras dele aparecem na linha de status.

Com painéis em vários repositórios, a primeira linha troca entre eles.

`x` descarta uma alteração depois que você digita yes.

`m` ou o botão direito oferece mais: em um arquivo em conflito, ficar com o seu lado ou com o deles; em um grupo, fazer
commit, stash ou descartar tudo.

Uma branch que ninguém mais tem pode ser publicada, e um merge, rebase, cherry-pick ou revert que parou pode continuar
ou ser abortado.

## Ler um diff
{: #read-a-diff}

*Abrir todas as alterações*, no menu de um grupo e em *Buscar em tudo*, mostra tudo em um só diff, também os arquivos
novos. Arquivos com mais de 400 linhas alteradas vêm recolhidos, e são mostrados no máximo 300 arquivos.

Enter em uma linha de um diff abre o arquivo ali, ou o expande. A barra de espaço recolhe e expande o arquivo no cursor,
`z` todos eles. Um diff aberto acompanha os arquivos.

*Alternar tipo de diff* alterna entre duas colunas e uma. Um clique no `+5 −1` de uma aba na barra lateral abre o mesmo
diff.

## Muitos arquivos
{: #many-files}

`/` mostra só arquivos com um certo texto no caminho, e `t` põe os arquivos sob suas pastas, onde `s` em uma pasta
prepara tudo o que há nela.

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
