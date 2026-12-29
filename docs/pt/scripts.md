# Deixar agentes usarem o ttb
{: #let-agents-run-ttb}

Tudo o que o ttb faz é um comando, para que seus agentes possam fazer por você. Um deles pode abrir painéis, iniciar
neles servidores e builds, passar tarefas a outros agentes, esperar até que terminem ou tenham uma pergunta, ler as
telas deles e responder. Você vê tudo acontecer na janela e pode digitar em qualquer um dos painéis.

```sh
ttb skill install      # ensina os comandos ao seu agente
```

Depois, peça com suas próprias palavras: “Peça ao Codex para corrigir o redirecionamento do login em uma worktree
própria e me avise quando terminar.” O que o agente roda para isso:

```sh
ttb worktree new fix-login --agent codex --task "Fix the login redirect" --json
ttb wait %7 --until waiting,done --timeout 1800   # ele tem uma pergunta ou terminou
ttb capture %7 --tail 30                          # o que está na tela dele
ttb send %7 'Back to where they came from' --enter
```

## A skill
{: #the-skill}

`ttb skill install` ensina estes comandos aos agentes. `ttb skill show` mostra o que eles leem;
`ttb skill show commands` lista todos os comandos com o JSON de cada um, `ttb skill show tasks` trata de repassar
trabalho.

Ela vai para `~/.claude/skills`, ou com `--agent agents` para `~/.agents/skills`, onde outros agentes procuram. `--dir`
aceita qualquer outra pasta. Depois de uma atualização do ttb, instale-a de novo.

## Os comandos
{: #the-commands}

Todo comando aceita `--json`. Dentro de um painel, `$TTB_PANE` e `$TTB_WS` são os padrões.

```sh
ttb run -- make lint                 # um terminal próprio; sai com o código do comando
ttb exec %3 -- npm test              # no prompt de um painel aberto, mostra só a saída dele
ttb send %3 'yes' --enter            # digita em um painel
ttb wait %3 --until done --timeout 600
ttb capture %3 --tail 40
ttb scope                            # o espaço de trabalho, o grupo, a aba e o painel onde isto roda
ttb events                           # tudo o que acontece, um objeto JSON por linha
```

[Comandos](commands.md) tem todos eles.

## Escolher uma vez
{: #choose-once}

Um script ou agente que trabalha em um só lugar não precisa dizer o nome toda vez:

```sh
ttb new ~/src/api --name api --use
ttb exec -- make test
ttb use api
ttb use none
```

A escolha pertence ao programa que roda os comandos e termina com ele. Um agente a mantém mesmo que cada comando ganhe um
shell novo, e dois agentes têm cada um a sua. Um painel, `--ws` ou `-m` no comando vale mais. `--use` também funciona com
`split` e `tab new`, e `ttb use WS -m MACHINE` escolhe a máquina junto.

Para um só shell, `eval "$(ttb use api --export)"` define variáveis.

## Run, exec ou send
{: #run-exec-or-send}

- `run` inicia um comando em um terminal próprio e espera por ele. Use para uma compilação ou um teste. Com `--keep` o
  terminal fica como aba, com um shell dentro.
- `exec` roda uma linha em um shell que está aberto, na pasta e com as variáveis dele, e devolve só a saída. O shell
  precisa ser bash, zsh ou fish, parado no prompt. Quando não está, `exec` diz que o painel está ocupado.
- `send` digita, seja o que for que rode ali. Use para agentes, um REPL ou um shell em outra máquina, e `capture` para
  ver no que deu.

## Esperar por algo
{: #wait-for-something}

| `--until` | |
|---|---|
| `waiting`, `working`, `done`, `idle` | o status do agente ali |
| `free` | o comando terminou e o prompt voltou |
| `exit` | o painel não existe mais |

Vários ficam juntos, com vírgulas. Sem `--until` é `waiting,done,exit`. `--changed` ignora o estado em que está agora,
para usar logo depois de `send`. O código de saída é 0 quando aconteceu, 124 quando `--timeout` se esgotou, e 1 quando o
painel terminou antes.

Um servidor de desenvolvimento em um painel próprio, para um script:

```sh
P=$(ttb split --v)                 # mostra o painel novo, como %8
ttb send "$P" 'npm run dev' --enter
ttb capture "$P" --tail 20
ttb pane close "$P"
```
