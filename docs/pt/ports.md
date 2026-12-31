# Portas
{: #ports}

Um servidor web em outra máquina escuta lá. Um encaminhamento faz da porta dele uma deste computador, para que o seu
navegador a alcance.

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
| `+` | qualquer outro encaminhamento: `8080:3000`, `8080:db:5432`, `R 9000:3000` de lá para cá, `D 1080` para um proxy SOCKS |
| Space, `x` | desligar e ligar, remover |
| `s` | mantê-lo: abre com toda conexão àquela máquina salva |
| `y` | copiar o endereço que funciona daqui |

![A página Info de uma aba de ssh: as portas 3000 e 5432 de devbox estão encaminhadas, em verde, e outras que escutam lá aparecem abaixo.](../assets/manual/port-ssh-light.webp "Uma aba de ssh com dois encaminhamentos, em verde. As outras portas só escutam lá.")

*Adicionar encaminhamento…* na mesma página abre um formulário para quem não conhece as formas curtas. Uma porta basta;
ela leva ao mesmo número lá.

![O formulário de encaminhamento com a porta 15432, o destino localhost:5432 e a nota database.](../assets/manual/port-form-light.webp "A porta 5432 de lá vira a 15432 daqui.")

Ctrl-clique em um endereço `localhost` escrito por um programa de lá encaminha a porta e o abre. Todos eles escutam só
nesta máquina (`127.0.0.1`), a menos que você ponha outro endereço na frente: `0.0.0.0:8080:localhost:3000` permite que
outros na sua rede o usem. O que vem depois de um `#` diz para que serve: `8080:3000 # the shop`. Dois encaminhamentos
podem ter a mesma porta aqui, desde que só um deles esteja ligado.

## Pela linha de comando
{: #from-the-command-line}

```sh
ttb machine forward devbox 3000 8080:80
```

Isso faz `localhost:3000` aqui levar a 3000 lá, e 8080 a 80. Roda até você pressionar Ctrl-C.

## Quando a página não abre
{: #when-the-page-doesnt-open}

- *port … is taken by the forward to …*: outro encaminhamento tem esse número aqui. Desligue-o com Space, ou dê a este
  outro número, como `8081:3000`.
- O programa de lá precisa estar rodando: a página Info lista o que escuta.
- Um encaminhamento precisa da conexão da aba dele. Quando ela terminou, conecte de novo e ligue-o, ou guarde-o com `s`.
