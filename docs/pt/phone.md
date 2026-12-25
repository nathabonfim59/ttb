# No celular
{: #on-the-phone}

`ttb phone` permite que um celular ou tablet trabalhe nos painéis deste computador, pelo navegador. Não é preciso instalar
nada lá. Ele roda até você encerrá-lo com Ctrl-C.

```sh
ttb phone
```

Ele mostra um código QR e o endereço contido nele. O código no endereço pareia um aparelho, vale uma só vez e por dez
minutos; Enter mostra um novo.

![A página Pair this device com o código preenchido e um botão Pair.](../assets/manual/phone-pair-light.webp "O código vem com o endereço.")

![A lista de abas. A que tem um agente que precisa de você está no topo.](../assets/manual/phone-list-light.webp "Quem precisa de você fica no topo.")

![Um painel com a pergunta de um agente, uma fileira de teclas e uma linha para digitar.](../assets/manual/phone-pane-light.webp "Um painel, com teclas que faltam em um celular.")

## Como chegar lá
{: #getting-there}

Por padrão, a página só existe para os programas deste computador, então um celular precisa de um caminho até ela. Os bons
criptografam o que passa pela rede e só deixam entrar os seus aparelhos:

- **Uma VPN com proxy**, como o Tailscale: `tailscale serve --bg 5959`, depois
  `ttb phone --url https://NAME.YOUR-TAILNET.ts.net`, para que o código QR tenha esse endereço.
- **ssh**: com um app de ssh no celular, encaminhe a porta 5959 para `127.0.0.1:5959` e abra `http://127.0.0.1:5959` lá.
- **A rede de casa**: `ttb phone --listen 192.168.1.5`, com o endereço deste computador nela. Isso não é criptografado: quem
  puder escutar essa rede pode ler tudo e pegar a chave do aparelho, e com ela digitar nos seus terminais. Só faça isso em
  uma rede em que você confia em todos.

`--port N` usa outra porta em vez da 5959. `ttb -m HOST phone` mostra os espaços de trabalho de outra máquina.

## O que ele faz
{: #what-it-does}

A página no celular está em inglês.

- Todos os espaços de trabalho com suas abas, no topo as que têm um agente que precisa de você. *New tab* abre uma nova.
- Um painel como ele é, com suas cores, e o que havia acima quando você rola para cima. O texto pode ser selecionado como
  em qualquer outro lugar.
- Uma linha para digitar. Enter no teclado do celular envia; várias linhas são coladas de uma vez.
- Teclas que um celular não tem: Esc, Tab, setas, Ctrl para a próxima letra. *Edit keys* no fim da fileira escolhe outras.
- Um toque clica em programas que usam o mouse, como `htop` e `lazygit`.
- *Fit to this screen* dá ao painel o tamanho do celular, até você sair dele ou devolver o tamanho.
- *Files* e *Changes* da pasta do painel, para ler.

## Quem entra
{: #who-gets-in}

Um aparelho pareado pode fazer o que você pode fazer em um terminal aqui. Cada um tem sua própria chave; este computador
guarda só um hash dela, em `phones.json` na pasta de estado.

```sh
ttb phone ls
ttb phone rm "iPhone"
```

`rm` vale na hora, também com a página aberta. Depois de cinco códigos errados, o código deixa de valer.

Não há servidores nossos no meio, e a página não carrega nada de outro lugar. Notificações não chegam a um celular que está
com a página fechada.
