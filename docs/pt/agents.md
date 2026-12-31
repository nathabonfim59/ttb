# Agentes
{: #agents}

Um agente de código como Claude Code ou Codex roda em um painel como qualquer outro programa. O ttb o reconhece, mostra
como ele está, avisa quando ele precisa de você e traz a sessão de volta depois de um reinício.

## Iniciar um
{: #start-one}

Digite o nome dele em um prompt, como sempre. Ou:

- **Nova aba de agente**, Ctrl-Alt-Shift-A, inicia em uma aba nova o que você usou por último.
- *Agente: claude* e semelhantes em Buscar em tudo iniciam um determinado. Os que estão instalados aparecem na lista.
- **Nova aba com worktree…** inicia um em [um checkout próprio](worktrees.md).

Para iniciá-lo sempre com opções, defina `agent_launch`, ou rode-o uma vez com elas e escolha *Usar argumentos de início
atuais como padrão* com um clique direito no painel dele.

## Ver como eles estão
{: #see-how-they-are-doing}

`ttb agents` lista os agentes em execução, e a barra lateral marca os que trabalham, os que esperam por você e os que
terminaram. A janela também tem um ícone na bandeja que fica âmbar quando um agente espera. O menu dele lista os
agentes, e um clique mostra um deles. No GNOME, a bandeja precisa da extensão AppIndicator.

Um agente está *trabalhando*, *aguardando* uma resposta sua, *concluído* com a vez dele, ou *ocioso*. **Agentes** na
parte de baixo da barra lateral lista só os agentes, e Ctrl-Shift-U vai ao próximo que precisa de você. A
[caixa de entrada e o kanban](inbox.md) servem para mais do que alguns.

Uma notificação chega quando um agente aguarda ou terminou enquanto a janela não está na frente. *Notificar quando um
comando ou agente termina* nas configurações, *Notificações*, muda isso para sempre ou nunca.

Sem [hooks](hooks.md), isso é lido da tela, o que é um palpite. Para o Claude Code e a maioria dos outros, instalá-los
custa um comando.

## Escrever uma mensagem mais longa
{: #writing-a-longer-message}

Ctrl-Shift-I, ou Ctrl-B `M`, abre uma caixa para escrever ao agente da frente. Enter envia; Ctrl-J, Alt-Enter ou
Shift-Enter começa uma nova linha. `@` indica um arquivo do projeto, e `/` no início, um comando: os do próprio agente e
os das pastas de comandos e skills do projeto e suas. Arquivos soltos na janela entram como caminhos, e imagens coladas,
como o caminho de um PNG. Desfazer, palavras e seleção funcionam como no editor. Esc guarda a caixa e mantém o texto
para aquele painel. Quando o agente pergunta algo, a caixa faz isso sozinha, para que suas teclas cheguem à pergunta.

![A caixa para uma mensagem ao claude, com um arquivo do projeto oferecido abaixo do texto.](../assets/manual/message-light.webp "Depois de um @, ela oferece arquivos do projeto.")

*Enviar seleção ao agente* cola o que você marcou no painel dele, e *Enviar diff do Git para revisão*, as alterações do
repositório.

## Imagens e arquivos
{: #pictures-and-files}

Na janela, colar uma imagem no painel de um agente a salva em uma pasta temporária e dá ao agente o caminho dela.
Bitmaps e TIFFs, o formato comum das telas copiadas, viram PNGs. Arquivos soltos em um painel também entram como
caminhos. Quando o painel está em ssh, tudo isso é copiado antes para aquela máquina, também pastas e arquivos grandes,
assim como arquivos cujos caminhos você cola. Eles vão para uma nova pasta em `~/.cache/ttb/pasted` lá, que só você pode
ler; o ttb remove as que têm mais de uma semana quando copia de novo.

## Imagens que um agente mostra
{: #pictures-an-agent-shows}

O Claude Code mostra versões pequenas das imagens que lê e recebe, na tela cheia dele, e um clique as aumenta. Ele só faz
isso em terminais que conhece pelo nome; por isso o ttb responde com um nome que ele conhece, seguido do seu próprio. É
preciso o Claude Code 2.1.353 ou mais novo; um que já estava rodando tem de ser iniciado de novo. Em um terminal, em vez
da janela, o ttb desenha as imagens como blocos coloridos.

![Um agente em um terminal leu checkout.png e mostra a imagem abaixo dessa linha, depois continua a resposta.](../assets/manual/agent-picture-light.webp "A imagem fica onde o agente a leu.")

Pela rede isso fica desligado: uma imagem gasta muito mais dados que texto e é enviada de novo quando muda de tamanho.
*Imagens de outras máquinas*, na página *Máquinas remotas* das configurações, liga isso para programas atrás de `ssh` e em
[espaços de trabalho em outra máquina](remote-workspaces.md#workspaces-over-there). O agente pergunta uma vez, ao
iniciar; então inicie-o de novo depois de mudar isso. Um que foi iniciado na própria máquina continua com as imagens
quando você o vê de outro lugar.

No `tmux`, o Claude Code precisa de `allow-passthrough` e `focus-events` ligados. Para não ter imagem nenhuma, defina
`CLAUDE_CODE_IMAGE_THUMBNAILS=0`.

## Continuar uma sessão
{: #go-on-with-a-session}

*Buscar em tudo* lista as sessões anteriores com o agente, a idade, a branch e a pasta, e Enter retoma uma delas. Ele lê
o que estes agentes guardam por conta própria: Claude Code, Codex, Gemini, Qwen, Qoder, CodeBuddy, Droid, Copilot, Kimi,
Pi, Oh My Pi, Cursor (as da pasta em que você está) e OpenCode.

A leitura foi testada com arquivos gravados pelos programas Pi e OpenCode reais; Gemini, Copilot e Kimi seguem
descrições dos arquivos deles, e o resto é em parte de memória: um que guarde as sessões em outro formato não mostra
nenhuma.

Para todos os outros agentes com hooks, as sessões aparecem depois que eles as informaram ao ttb. Agentes que informaram
uma sessão a retomam depois de um reinício do servidor ou do computador.

Depois de um reinício do servidor, um agente que disse em que sessão está começa de novo sozinho; *Retomar agentes após
reiniciar* desliga isso.

Se uma sessão falta na lista, o agente a guarda em uma forma que o ttb não lê, ou a pasta dela não existe mais.

## Bifurcar uma sessão
{: #fork-a-session}

Uma bifurcação é um segundo agente que sabe tudo o que o primeiro sabe e segue o próprio caminho a partir dali. É bom para
uma pergunta à parte, ou para tentar outra solução, enquanto a primeira conversa fica como está.

Clique com o botão direito na aba do agente e escolha **Bifurcar sessão do agente**. A bifurcação abre em uma aba nova
depois daquela.

![O menu da aba Currency column, cujo agente espera uma resposta, com Bifurcar sessão do agente escolhido.](../assets/manual/fork-menu-light.webp "O menu de uma aba com um agente.")

- O botão direito no painel do agente oferece o mesmo, e *Bifurcar sessão do agente à direita* ou *abaixo* para ver os
  dois. Buscar em tudo tem também *à esquerda* e *acima*.
- Para bifurcar uma sessão anterior, tecle Ctrl-E nela em [Buscar em tudo](search.md) e escolha *Bifurcar*.

![Dois agentes lado a lado com o mesmo começo. O da esquerda espera uma resposta, ao da direita foi feita outra pergunta.](../assets/manual/fork-light.webp "Bifurcada à direita: o primeiro agente ainda espera, o segundo responde a uma pergunta à parte.")

Enquanto o agente está no meio de um turno, o ttb pergunta antes, pois a bifurcação só tem o que veio antes desse turno.
Os dois agentes trabalham na mesma pasta; para alterações que não devem se misturar, dê a um deles
[um checkout próprio](worktrees.md).

Bifurcar precisa de [hooks](hooks.md), pelos quais o agente diz em que sessão está, e de um agente que saiba fazer isso:
Claude Code, Codex, Grok, OpenCode, Pi, Oh My Pi, Qoder ou Trae. Com outros, o ttb avisa que não dá.
