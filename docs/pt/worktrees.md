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

## A página de todas as worktrees
{: #the-page-of-all-worktrees}

O módulo *Worktrees* vem desligado: ligue-o em *Configurações*, *Módulos*. Quando um repositório tem cinco worktrees ou
mais, o ttb o oferece uma vez no canto inferior direito. *Agora não* só volta a perguntar quando houver o dobro.

Ele acrescenta ao [painel](panel.md) uma página que diz o que acontece em cada checkout do repositório, não importa quem o
criou.

![A página Worktrees, com grupos para as que estão em uso, as concluídas e as removidas.](../assets/manual/worktrees-light.webp "Em uso, concluídas e removidas.")

- **Em uso** são as que têm uma aba aberta, algo sem commit ou commits que a branch principal não tem. Letras dizem quais
  agentes estão ali, com um número pequeno quando há vários do mesmo tipo. As que esperam por você vêm primeiro.
- **Concluídas** são aquelas cujo trabalho já está na branch principal, também depois de um squash, ou que nunca tiveram um
  commit. Ninguém está nelas e nada se perderia. O sinal da página mostra quantas são.
- **Removidas** são aquelas de que o ttb guardou uma cópia. *Restaurar* traz uma de volta à sua pasta, na sua branch, com o
  que estava sem commit.

| Tecla | |
|---|---|
| Enter, ou clique duplo | o histórico da worktree |
| Espaço, ou um clique | abre a linha ali mesmo: abas, branch, pull request, alterações e tamanho |
| `g` | vai para a aba dela, ou lista as abas quando há várias |
| `d` | tudo o que ela mudou desde que saiu da branch principal |
| `n` | uma nova aba com worktree |
| `x` | remove a worktree |
| `c` | *Limpar…* |
| `/` | só as que têm isto no nome |
| `m`, ou clique direito | tudo o que se pode fazer com ela |

Várias abas podem estar em uma mesma worktree. A linha aberta as lista, e um clique leva a uma delas. Quando dois agentes
trabalham ali ao mesmo tempo, ela avisa, porque um pode escrever por cima do outro.

*Trazer as alterações para cá*, no menu, põe as alterações de uma worktree no checkout principal, sem commit. Se não se
encaixarem, nada muda.

### Limpar
{: #clean-up}

*Limpar…* marca as concluídas e diz o motivo e o tamanho de cada uma. As outras ficam abaixo, com o que se perderia.
*Desfazer* traz de volta o que acabou de ser removido.

![A caixa Limpar worktrees, com as concluídas marcadas.](../assets/manual/worktrees-clean-light.webp "O que sai, e o que se perderia.")

As branches locais já mescladas também saem, a menos que você desmarque isso. As branches no GitHub nunca são tocadas, e nada
é removido sem perguntar. Arquivos que o git ignora, como `.env`, não podem voltar, por isso o ttb pergunta antes quando há
algum. Pastas que um build refaz, como `node_modules`, não contam.

### No histórico e nas alterações
{: #in-the-history-and-the-changes}

![O histórico de uma worktree, do que está sem commit até onde ela começou.](../assets/manual/worktrees-history-light.webp "O histórico de uma worktree.")

O [histórico](history.md) de uma worktree tem no topo o que está sem commit, depois os commits, e onde ela saiu da branch
principal e voltou a ela. A página de todos os commits traz os nomes das worktrees, e *Limpar* onde uma concluída foi
mesclada. *Alterações* diz quando outras worktrees têm alterações, e o menu de branches leva à worktree que tem a branch.

## Na linha de comando
{: #on-the-command-line}

```sh
ttb worktree new fix-login --agent claude --task "Fix the login redirect"
ttb worktree ls
ttb worktree rm fix-login --close-panes
ttb worktree clean --dry-run
ttb worktree restore fix-login
```

`ls` diz de cada uma se está `merged`, tem arquivos em `changed`, está `ahead` com commits ou está `empty`. `clean` remove as
concluídas; `--dry-run` só diz quais. Uma com arquivos ignorados fica, a menos que você acrescente `--force`. No Windows, uma
que outro programa tem aberta também fica. Isto funciona sem o módulo.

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

`ttb worktree rm` faz o mesmo, também com uma worktree que o ttb não criou. Ele recusa quando algo não está em um commit, a menos que você acrescente `--force`, e
mantém a branch, a menos que o merge já tenha sido feito.

Para ver o que foi guardado, ou trazê-lo de volta:

```sh
git show --stat refs/ttb/trash/fix-login
ttb worktree restore fix-login
```
