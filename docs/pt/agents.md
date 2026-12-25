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

**Bifurcar sessão do agente** abre em uma aba nova um segundo agente que sabe tudo o que o primeiro sabe. *Bifurcar
sessão do agente à direita* e as ações parecidas o põem ao lado do painel. É bom para uma pergunta à parte. Precisa de
hooks, e de um agente que saiba bifurcar; o ttb avisa quando não dá.

Se uma sessão falta na lista, o agente a guarda em uma forma que o ttb não lê, ou a pasta dela não existe mais.
