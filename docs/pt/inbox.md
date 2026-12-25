# Caixa de entrada e kanban
{: #inbox-and-board}

Com vários agentes trabalhando, a questão é quem precisa de você. A caixa de entrada responde.

Ctrl-Shift-Y, ou Ctrl-B `A`, mostra os agentes do espaço de trabalho em vez das abas, com o terminal ao vivo do que está
escolhido. Os que esperam por você vêm primeiro, com a espera mais longa no topo, depois os turnos concluídos que você
ainda não viu. **Outros agentes** tem o resto. Ctrl-Alt-Shift-Y, ou Ctrl-B `B`, mostra os mesmos agentes como um kanban
com as colunas Aguardando, Trabalhando, Concluído, Ocioso e Encerrado.

![A caixa de entrada: Currency column espera por uma permissão, Webhook retries terminou. A pergunta do primeiro está à direita.](../assets/manual/inbox-light.webp "A caixa de entrada: um agente pede uma permissão, outro terminou.")

## Dar conta da lista
{: #work-through-it}

1. Ctrl-Shift-Y a abre. O agente que espera há mais tempo está no topo, e o terminal dele fica à direita.
2. Enter permite digitar ali. Responda à pergunta.
3. Ctrl-Shift-U vai ao próximo que precisa de você.
4. Quando não sobra ninguém, Esc ou Ctrl-Shift-Y volta às abas.

Um agente com hooks que espera por uma permissão mostra o que está pedindo: o comando, o arquivo ou a pergunta.
`ttb agents --json` traz isso como `prompt`.

Em um terminal da caixa de entrada, Esc volta para a lista, então não chega ao agente. Ctrl-Shift-U vai para o próximo
agente que precisa de você. Na caixa de entrada, também marca o que você deixa como tratado. O fim da linha de status, à
direita, diz quem precisa de você, ou quantos; um clique ali abre a caixa de entrada. `open_in_inbox` nas configurações
começa por ela.

## Teclas
{: #keys}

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

![O kanban com as colunas Aguardando, Trabalhando, Concluído, Ocioso e Encerrado.](../assets/manual/board-light.webp "Os mesmos agentes no kanban.")

## Um agente não aparece
{: #an-agent-isnt-there}

- Ela só mostra os agentes deste espaço de trabalho. Os de outro estão na caixa de entrada dele.
- Um agente iniciado por um programa com outro nome não é reconhecido. `agent_commands` nas configurações diz esse nome:
  `{"cc": "claude"}`.
- Um que aguarda mas não está no topo não tem [hooks](hooks.md), e a tela dele não parecia uma pergunta.
