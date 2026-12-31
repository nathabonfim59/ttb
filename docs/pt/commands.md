# Comandos
{: #commands}

`ttb` sozinho abre o espaço de trabalho neste terminal. `ttb help` mostra esta lista resumida.

- **Nomes:** um painel é `%4`, uma aba `@7`, um espaço de trabalho o seu número ou nome. Dentro de um painel, sem o
  nome, vale o painel em que você está.
- **Para scripts:** `--json` mostra um objeto, `-q` nada. `ttb skill show commands` diz o que há em cada objeto.
- **Em outro lugar:** `-m MACHINE` roda qualquer um deles em [outra máquina](remote-workspaces.md), `--config-dir DIR`
  com outras configurações.
- **Códigos de saída:** 0 é pronto, 1 falhou, 2 um comando que não faz sentido, 124 o tempo acabou. `run` e `exec`
  repassam o do que rodaram.

## Abrir e mostrar
{: #open-and-show}

| Comando | |
|---|---|
| `ttb PATH...` | uma aba em cada pasta, na janela; abre uma se não houver |
| `ttb attach [WS]` | um espaço de trabalho neste terminal |
| `ttb window [WS]` | um espaço de trabalho em uma janela |
| `ttb ls` | os espaços de trabalho e quem os mostra |
| `ttb new [PATH] [--name NAME] [--open]` | um espaço de trabalho com um shell |
| `ttb scope` | o espaço de trabalho, o grupo, a aba e o painel em que isto roda |
| `ttb use [WS ou %PANE]` | [escolhe](scripts.md#choose-once) a que os próximos comandos se referem; `none` esquece |

## Rodar e ler
{: #run-and-read}

| Comando | |
|---|---|
| `ttb run [--keep] [--cwd DIR] -- CMD...` | um comando em um terminal próprio |
| `ttb exec [%PANE] [--timeout SECS] -- LINE` | uma linha em um prompt aberto |
| `ttb send [%PANE] TEXT [--enter] [--key KEY]` | digita texto ou teclas, como `C-c`, `Escape` ou `F5` |
| `ttb send [%PANE] --stdin`, `--from-file PATH` | digita o que vem de um pipe ou de um arquivo |
| `ttb capture [%PANE] [--tail N] [--scrollback] [--ansi]` | o que está na tela |
| `ttb wait [%PANE] [--until STATE,...] [--changed] [--timeout SECS]` | [espera](scripts.md#wait-for-something) |
| `ttb procs [%PANE]` | seus processos e as portas em que escutam |
| `ttb events` | o que acontece, um objeto JSON por linha |

## Organizar
{: #arrange}

| Comando | |
|---|---|
| `ttb split [%PANE] --v` ou `--h` | um painel abaixo, ou à direita; `--ratio 0.3` para a parte dele |
| `ttb ws tree`, `new`, `rename`, `stop`, `rm`, `detach` | espaços de trabalho; `stop` faz um hibernar, `rm` encerra os shells |
| `ttb tab ls`, `new`, `rename`, `move`, `sleep`, `close` | abas |
| `ttb tab group @TAB... GROUP` | põe abas em um grupo; `none` as tira |
| `ttb tab select`, `wake`, `closed`, `reopen` | traz uma aba para a frente, acorda, lista as fechadas, reabre uma |
| `ttb group ls`, `new`, `rename`, `move`, `fold`, `unfold`, `rm` | os grupos da [barra lateral](sidebar.md#pinned-groups), pelo nome ou id |
| `ttb group color GROUP COLOR` | `red`, `yellow`, `green`, `cyan`, `blue`, `magenta`, uma como `7fb4ca`, ou `none` |
| `ttb group folder GROUP DIR` | as abas dessa pasta entram sozinhas; `none` acaba com isso |
| `ttb pane ls`, `state`, `close` | painéis |
| `ttb pane focus`, `swap`, `resize`, `clear`, `restart`, `handled` | o que uma janela faz com painéis |
| `ttb pane move %PANE [--to %PANE --side SIDE]` | para o lado `left`, `right`, `up` ou `down` de outro painel, ou para uma aba própria |

## Agentes e worktrees
{: #agents-and-worktrees}

| Comando | |
|---|---|
| `ttb agents` | os agentes em execução e o que estão fazendo |
| `ttb hooks ls`, `install`, `remove` | [status exato](hooks.md) |
| `ttb skill install`, `show` | [ensina aos agentes](scripts.md#the-skill) estes comandos |
| `ttb worktree new`, `ls`, `rm`, `clean`, `restore` | [um checkout por tarefa](worktrees.md#on-the-command-line) |

## Máquinas e o celular
{: #machines-and-the-phone}

| Comando | |
|---|---|
| `ttb machine ls`, `add`, `rm` | [máquinas salvas](remote.md) |
| `ttb machine install HOST` | põe o ttb lá |
| `ttb machine ports [HOST]`, depois `add`, `rm`, `on` ou `off` | [portas que abrem a cada conexão](ports.md#ports-of-a-machine) |
| `ttb machine forward HOST PORT...` | [portas](ports.md) |
| `ttb machine forget NAME` | tira as senhas dela do chaveiro |
| `ttb machine clipboard NAME on` ou `off` | se os programas dela podem copiar para cá |
| `ttb phone [--tailscale]`, `phone ls`, `phone rm NAME` | [o celular](phone.md) |

## O próprio programa
{: #the-program-itself}

| Comando | |
|---|---|
| `ttb doctor` | verifica a instalação |
| `ttb server start`, `stop`, `restart`, `status`, `logs` | o servidor; `stop` encerra todos os shells |
| `ttb update [--check]` | [a versão mais nova](update.md) |
| `ttb setup` | no [Windows](windows.md#install): menu Iniciar e `PATH` |
| `ttb version`, `ttb help` | |
