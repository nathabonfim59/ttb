# Worktrees
{: #worktrees}

Dois agentes na mesma pasta escrevem por cima do trabalho um do outro. Com uma worktree do git, cada tarefa tem sua
própria pasta e branch, e sua própria aba. O repositório continua um só.

## Na janela
{: #in-the-window}

**Nova aba com worktree…** dá a uma tarefa um checkout e uma branch só dela. O diálogo sugere um nome livre, a branch de
onde partir e o programa com que abrir, e um agente já pode receber ali a primeira tarefa. Tab vai para o próximo campo,
as setas esquerda e direita escolhem, Enter cria.

![Um formulário com os campos nome da worktree, nova branch, branch de base, abrir com, primeira tarefa e comando de preparação.](../assets/manual/worktree-light.webp "Nova aba com worktree…, com o nome que ela sugere.")

- *Branch de base* é a branch principal do remoto, ou aquela em que você está quando não há remoto.
- *Nova branch* pode ficar vazia: a branch então tem o nome da worktree.
- *Abrir com* mostra lado a lado o shell e os agentes que você tem, primeiro os que você mais inicia. Quando não há
  espaço para todos, *Mais…* ou Espaço abre a lista deles.
- *Primeira tarefa* funciona com Claude Code, Codex e Gemini. Outros agentes começam sem uma.

Uma aba mostra o git trabalhando; depois a aba nova abre e a tarefa começa.

## Na linha de comando
{: #on-the-command-line}

```sh
ttb worktree new fix-login --agent claude --task "Fix the login redirect"
ttb worktree ls
ttb worktree rm fix-login --close-panes
```

`--branch`, `--from` e `--setup` são os outros campos do diálogo. `--no-setup` dispensa o script abaixo.

## Preparar um checkout
{: #get-a-checkout-ready}

Um repositório pode trazer um script que prepara um novo checkout, `.ttb/setup`. Ele só roda depois que você concorda, e
o pedido se repete quando ele muda. Sem um script, o diálogo sugere um comando que combina com o arquivo de lock.

As worktrees são criadas em `.ttb/worktrees` do repositório. Arquivos ignorados citados em `.worktreeinclude` são
copiados junto, e um `.ttb/setup` executável roda antes, com `TTB_ROOT_PATH`, `TTB_WORKTREE_PATH`, `TTB_WORKTREE_NAME` e
`TTB_PORT` definidas.

`TTB_PORT` é o primeiro de dez números que pertencem a este checkout, para que vários servidores de desenvolvimento
possam rodar ao mesmo tempo:

```sh
#!/bin/sh
cp "$TTB_ROOT_PATH/.env" .env
echo "PORT=$TTB_PORT" >> .env
npm ci
```

## Quando a tarefa termina
{: #when-the-task-is-done}

Faça o commit na worktree e depois o merge da branch, como de qualquer outra.

Fechar a última aba de um checkout desses oferece removê-lo. O que não entrou em um commit fica guardado em
`refs/ttb/trash/NAME`.

`ttb worktree rm` faz o mesmo. Ele recusa quando algo não está em um commit, a menos que você acrescente `--force`, e
mantém a branch, a menos que o merge já tenha sido feito.

Para ver o que foi guardado, ou trazê-lo de volta:

```sh
git show --stat refs/ttb/trash/fix-login
git branch fix-login-again refs/ttb/trash/fix-login
```
