# Portas
{: #ports}

Um servidor web em outra máquina escuta lá. Um encaminhamento faz da porta dele uma deste computador, para que o seu
navegador a alcance. O contrário também funciona: programas naquela máquina alcançam um que roda aqui.

## Em um espaço de trabalho remoto
{: #in-a-remote-workspace}

Inicie um servidor em `:3000` em um espaço de trabalho remoto (`ttb -m devbox attach`) e ele estará também aqui em
`http://localhost:3000`, ou em outro número quando a 3000 está ocupada. A linha de status diz qual. A porta é liberada
quando o programa termina. A configuração *Encaminhar portas de espaços de trabalho remotos* desliga isso.

![Um espaço de trabalho remoto em devbox: python3 shop.py roda no painel e responde a pedidos. A página Info lista 3000 → localhost:3000, e a linha de status diz onde ele está.](../assets/manual/port-there-light.webp "O servidor roda em devbox. A linha de status diz onde ele está aqui.")

## Em uma aba de ssh
{: #in-an-ssh-tab}

Em uma aba que roda `ssh`, nada é encaminhado sozinho. A página Info do painel lateral (Ctrl-B `i`) lista o que está
escutando lá. Nos dois casos, estas teclas funcionam nela:

| Tecla | |
|---|---|
| Enter | abrir a porta no navegador, encaminhando-a antes se preciso |
| `f` | encaminhar uma porta |
| `+` | adicionar uma porta com um formulário |
| Space, `x` | desligar e ligar, remover |
| `s` | [salvá-la na máquina](#ports-of-a-machine), ou deixar de salvar |
| `m` | o menu, como com o botão direito |
| `y` | copiar o endereço que funciona daqui |

![A página Info de uma aba de ssh: as portas 3000 e 5432 de devbox estão encaminhadas, em verde, e outras que escutam lá aparecem abaixo.](../assets/manual/port-ssh-light.webp "Uma aba de ssh com dois encaminhamentos, em verde. As outras portas só escutam lá.")

*Adicionar porta…* na mesma página abre um formulário. *Trazer para cá* é para o que roda lá, *Levar para lá* para o que roda
neste computador, e *Proxy SOCKS* faz o que o usa sair por aquela máquina. Uma porta basta, o outro lado usa a mesma, e a
linha abaixo diz o que vai acontecer. O primeiro campo também aceita as formas curtas: `8080:3000`, `8080:db:5432`,
`R 9000:3000` para uma porta de lá que leva à 3000 daqui, `D 1080` para um proxy.

![O formulário de porta: porta aqui 15432, porta lá 5432, a nota database, e Salvar na máquina em não.](../assets/manual/port-form-light.webp "A porta 5432 de lá vira a 15432 daqui.")

Ctrl-clique em um endereço `localhost` escrito por um programa de lá encaminha a porta e o abre. Todos eles escutam só
nesta máquina (`127.0.0.1`), a menos que você ponha outro endereço na frente: `0.0.0.0:8080:localhost:3000` permite que
outros na sua rede o usem. Dois encaminhamentos podem ter a mesma porta aqui, desde que só um deles esteja ligado.

## Portas de uma máquina
{: #ports-of-a-machine}

Uma porta salva em uma [máquina](remote.md#save-a-machine) abre a cada conexão com ela: a de um espaço de trabalho remoto e
a de uma aba de `ssh`. Assim, um modelo que roda no seu computador, ou o navegador dele, está à disposição dos programas em
devbox assim que você conecta.

Clique com o botão direito em uma porta na página Info e escolha *Salvar em devbox*. *Portas para devbox* lista o que vai
para lá, *Portas de devbox* o que vem de lá.

![A página Info com 11434 → devbox:11434 em Portas para devbox e o menu dela: deixar de salvar, mostrar nas configurações, editar, desligar e remover.](../assets/manual/port-menu-light.webp "Uma porta deste computador que devbox alcança, e o menu dela.")

*Máquinas remotas* nas configurações lista todas as máquinas, se você está conectado e se alguma porta delas não está
aberta. Um clique em uma abre a página dela, onde se adicionam, mudam e desligam portas sem removê-las:

![A página de devbox nas configurações: as portas 11434 e 9222 vão deste computador para devbox, db:5432 e 8025 vêm de lá. Abaixo de 8025 está escrito em vermelho que a porta está em uso neste computador.](../assets/manual/machine-light.webp "As portas de devbox. Outra coisa usa a 8025 aqui, então essa espera.")

- A página *Todas as máquinas* tem portas que todas as máquinas salvas recebem. Uma delas pode ser desligada para uma só.
- Uma porta salva mantém o número. Quando ele está em uso, a página e o painel dizem isso, e o ttb tenta de novo a cada
  poucos segundos.
- Quando várias janelas ou abas estão conectadas a uma máquina, uma delas tem a porta. Outra assume quando ela termina.
- O que você muda vale na hora, nas conexões que já existem.
- A máquina precisa estar salva. Para outra, *Salvar máquina e porta…* no menu salva as duas.

## Pela linha de comando
{: #from-the-command-line}

```sh
ttb machine ports devbox                       # o que está salvo, e se está aberto
ttb machine ports devbox add R 11434           # a 11434 deste computador para devbox
ttb machine ports devbox add 8080:80 --note Shop
ttb machine ports devbox off 11434             # também on, e rm para remover
ttb machine ports --every add R 9222           # para todas as máquinas salvas
```

`R` é para portas deste computador; sem ele, elas vêm da máquina. `R 9000:3000` faz a 9000 de lá levar à 3000 daqui.

`ttb machine forward devbox 3000 R 11434` encaminha portas sem salvá-las, até você pressionar Ctrl-C.

## Quando a página não abre
{: #when-the-page-doesnt-open}

- *port … is taken by the forward to …*: outro encaminhamento tem esse número aqui. Desligue-o com Space, ou dê a este
  outro número, como `8081:3000`.
- O programa de lá precisa estar rodando: a página Info lista o que escuta.
- Um encaminhamento precisa da conexão da aba dele. Quando ela terminou, conecte de novo e ligue-o, ou guarde-o com `s`.
- *port … is taken on devbox, or not allowed there*: algo lá tem esse número, ou `AllowTcpForwarding` está desligado na
  configuração do servidor SSH. Depois de uma conexão perdida, o servidor pode demorar um pouco para soltar a porta.
