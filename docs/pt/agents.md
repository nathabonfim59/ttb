# Agentes de código e scripts
{: #coding-agents-and-scripts}

Tudo o que o ttb faz é um comando, para que seus agentes possam fazer por você. Um deles pode abrir painéis, iniciar neles
servidores e builds, passar tarefas a outros agentes, esperar até que terminem ou tenham uma pergunta, ler as telas deles e
responder. Você vê tudo acontecer na janela e pode digitar em qualquer um dos painéis.

```sh
ttb skill install      # ensina os comandos ao seu agente
```

Depois, peça com suas próprias palavras: “Peça ao Codex para corrigir o redirecionamento do login em uma worktree própria e
me avise quando terminar.” O que o agente roda para isso:

```sh
ttb worktree new fix-login --agent codex --task "Fix the login redirect" --json
ttb wait %7 --until waiting,done --timeout 1800   # ele tem uma pergunta ou terminou
ttb capture %7 --tail 30                          # o que está na tela dele
ttb send %7 'Back to where they came from' --enter
```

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

## Status
{: #status}

`ttb agents` lista os agentes em execução, e a barra lateral marca os que trabalham, os que esperam por você e os que
terminaram. A janela também tem um ícone na bandeja que fica âmbar quando um agente espera. O menu dele lista os agentes, e um
clique mostra um deles. No GNOME, a bandeja precisa da extensão AppIndicator.

Sem nenhuma configuração, o status vem do que um agente mostra: o indicador de atividade, a linha “esc to interrupt” e os
menus com que ele pergunta. Uma barra de progresso que ele informa (OSC 9;4) conta como trabalho. É um bom palpite, não mais
que isso. Para um status exato, faça com que eles o informem:

```sh
ttb hooks install          # Claude Code
ttb hooks install codex    # um outro
ttb hooks install all      # todos os que ele encontrar
ttb hooks remove all
ttb hooks ls               # instalados, desatualizados ou ausentes
```

*Hooks de agentes…* nas configurações faz o mesmo. Em uma janela para outra máquina, e com `ttb -m HOST hooks`, trata-se dos
agentes de lá. *Desatualizados* quer dizer que esta versão do ttb grava hooks diferentes dos que estão no arquivo.

| Agentes | |
| --- | --- |
| Claude Code, Codex, Gemini, Qwen, Droid, Cursor, Copilot, Kimi, Vibe, Grok, Goose, Qoder, Qoder CN, CodeBuddy, Auggie, Crush, Antigravity, Pi, Oh My Pi, OpenCode 1, TraeCode, Empryo, Muse, jcode, Prime Agent até 0.9 | têm hooks |
| Aider, Amp, Hermes, Prime Agent a partir de 0.10 | status pela tela |

Os hooks do Claude Code, Codex, Gemini, Qwen, Copilot, Kimi, Vibe, Goose, CodeBuddy, Crush, Pi, OpenCode, jcode, Empryo, Muse
e Prime Agent 0.9 foram testados com os programas reais, assim como a retomada das sessões deles; os outros exigem uma conta e
foram escritos a partir da documentação. O OpenCode instala um pacote próprio na primeira vez em que tem um plugin, então o
início seguinte dele é lento.
*Buscar em tudo* lista as sessões anteriores com o agente, a idade, a branch e a pasta, e Enter retoma uma delas. Ele lê o que
estes agentes guardam por conta própria: Claude Code, Codex, Gemini, Qwen, Qoder, CodeBuddy, Droid, Copilot, Kimi, Pi, Oh My
Pi, Cursor (as da pasta em que você está) e OpenCode. A leitura foi testada com arquivos gravados pelos programas Pi e OpenCode
reais; Gemini, Copilot e Kimi seguem descrições dos arquivos deles, e o resto é em parte de memória: um que guarde as sessões
em outro formato não mostra nenhuma. Para todos os outros agentes com hooks, as sessões aparecem depois que eles as informaram
ao ttb. Agentes que informaram uma sessão a retomam depois de um reinício do servidor ou do computador.

Isso acrescenta entradas ao arquivo de configurações do próprio agente e deixa o que já está lá. Pi, Oh My Pi e OpenCode recebem
em vez disso um pequeno arquivo de extensão. Codex e TraeCode pedem que você confie nos novos hooks antes de rodá-los.

- **jcode** recebe uma linha para cada evento na tabela `[hooks]` do `config.toml` dele, ao lado dos comandos que você tem lá.
  Ele roda os hooks de todas as sessões a partir de um só servidor, que não diz em que terminal elas estão. O ttb encontra o
  painel pela sessão e pela pasta. Quando não dá para distinguir duas novas na mesma pasta, o status delas é lido da tela.
- **Muse** limpa o ambiente dos hooks dele, então eles procuram o painel no ambiente do próprio Muse.
- **Empryo** é instruído por `EMPRYO_HOOK_ENV` a passar adiante as variáveis do ttb. Ele também roda os hooks do Claude Code,
  do Codex e do Copilot; o que eles informam conta como sendo do Empryo.
- **Prime Agent** documenta extensões para a 0.9. Não há nada sobre elas na documentação da 0.10, que foi reescrita do zero.

## Escrever uma mensagem mais longa
{: #writing-a-longer-message}

Ctrl-Shift-I, ou Ctrl-B `M`, abre uma caixa para escrever ao agente da frente. Enter envia; Ctrl-J, Alt-Enter ou Shift-Enter
começa uma nova linha. `@` indica um arquivo do projeto, e `/` no início, um comando: os do próprio agente e os das pastas de
comandos e skills do projeto e suas. Arquivos soltos na janela entram como caminhos, e imagens coladas, como o caminho de um
PNG.
Desfazer, palavras e seleção funcionam como no editor. Esc guarda a caixa e mantém o texto para aquele painel. Quando o agente
pergunta algo, a caixa faz isso sozinha, para que suas teclas cheguem à pergunta.

![A caixa para uma mensagem ao claude, com um arquivo do projeto oferecido abaixo do texto.](../assets/manual/message-light.webp "Depois de um @, ela oferece arquivos do projeto.")

## Imagens e arquivos
{: #pictures-and-files}

Na janela, colar uma imagem no painel de um agente a salva em uma pasta temporária e dá ao agente o caminho dela. Bitmaps e
TIFFs, o formato comum das telas copiadas, viram PNGs. Arquivos soltos em um painel também entram como caminhos. Quando o painel
está em ssh, tudo isso é copiado antes para aquela máquina, também pastas e arquivos grandes, assim como arquivos cujos caminhos
você cola. Eles vão para uma nova pasta em `~/.cache/ttb/pasted` lá, que só você pode ler; o ttb remove as que têm mais de uma
semana quando copia de novo.

## A caixa de entrada e o kanban
{: #the-inbox-and-the-board}

Ctrl-Shift-Y, ou Ctrl-B `A`, mostra os agentes do espaço de trabalho em vez das abas, com o terminal ao vivo do que está
escolhido. Os que esperam por você vêm primeiro, com a espera mais longa no topo, depois os turnos concluídos que você ainda não
viu. **Outros agentes** tem o resto. Ctrl-Alt-Shift-Y, ou Ctrl-B `B`, mostra os mesmos agentes como um kanban com as colunas
Aguardando, Trabalhando, Concluído, Ocioso e Encerrado.

![A caixa de entrada: Currency column espera por uma permissão, Webhook retries terminou. A pergunta do primeiro está à direita.](../assets/manual/inbox-light.webp "A caixa de entrada: um agente pede uma permissão, outro terminou.")

![O kanban com as colunas Aguardando, Trabalhando, Concluído, Ocioso e Encerrado.](../assets/manual/board-light.webp "Os mesmos agentes no kanban.")

| Tecla | O que faz |
| --- | --- |
| Up, Down, `j`, `k` | outro agente |
| Left, Right, `h`, `l` | outra coluna do kanban |
| Enter | digitar no terminal dele; no kanban, abri-lo na caixa de entrada |
| Esc | voltar para a lista; da lista, voltar para as abas |
| `[`, `]` | outro projeto: os grupos da barra lateral |
| `/` | buscar títulos, agentes, projetos e perguntas |
| `m`, ou Ctrl-Alt-Shift-U | você já tratou deste; ele volta quando algo novo acontece |
| `o` | mostrar ou recolher os outros agentes |
| `b` | ir ao kanban e voltar |

Um agente com hooks que espera por uma permissão mostra o que está pedindo: o comando, o arquivo ou a pergunta.
`ttb agents --json` traz isso como `prompt`.

Em um terminal da caixa de entrada, Esc volta para a lista, então não chega ao agente.
Ctrl-Shift-U vai para o próximo agente que precisa de você. Na caixa de entrada, também marca o que você deixa como tratado.
O fim da linha de status, à direita, diz quem precisa de você, ou quantos; um clique ali abre a caixa de entrada.
`open_in_inbox` nas configurações começa por ela.

## A skill
{: #the-skill}

`ttb skill install` ensina estes comandos aos agentes. `ttb skill show` mostra o que eles leem; `ttb skill show commands` lista
todos os comandos com o JSON de cada um, `ttb skill show tasks` trata de repassar trabalho.

## Um checkout por tarefa
{: #a-checkout-per-task}

```sh
ttb worktree new fix-login --agent claude --task "Fix the login redirect"
ttb worktree ls
ttb worktree rm fix-login --close-panes
```

Na janela, **Nova aba com worktree…** faz o mesmo com um diálogo. **Nova aba de agente** (Ctrl-Alt-Shift-A) inicia o agente que
você usou por último, e **Bifurcar sessão do agente à direita** e as ações irmãs põem uma bifurcação ao lado do painel.

As worktrees são criadas em `.ttb/worktrees` do repositório. Arquivos ignorados citados em `.worktreeinclude` são copiados
junto, e um `.ttb/setup` executável roda antes, com `TTB_ROOT_PATH`, `TTB_WORKTREE_PATH`, `TTB_WORKTREE_NAME` e `TTB_PORT`
definidas.
