# No celular
{: #on-the-phone}

`ttb phone` permite que um celular ou tablet trabalhe nos painéis deste computador, pelo navegador. Não é preciso
instalar nada lá. Ele roda até você encerrá-lo com Ctrl-C.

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

Por padrão, a página só existe para os programas deste computador, então um celular precisa de um caminho até ela. Os
bons criptografam o que passa pela rede e só deixam entrar os seus aparelhos:

- **O Tailscale** une os seus aparelhos em uma rede privada e criptografa o que passa entre eles. Veja
  [abaixo](#with-tailscale).
- **Outra VPN com proxy**: informe o endereço pelo qual o celular a encontra, `ttb phone --url https://NAME.EXAMPLE`, para
  que o código QR o tenha.
- **ssh**: com um app de ssh no celular, encaminhe a porta 5959 para `127.0.0.1:5959` e abra `http://127.0.0.1:5959` lá.
- **A rede de casa**: `ttb phone --listen 192.168.1.5`, com o endereço deste computador nela. Isso não é criptografado:
  quem puder escutar essa rede pode ler tudo e pegar a chave do aparelho, e com ela digitar nos seus terminais. Só faça
  isso em uma rede em que você confia em todos.

`--port N` usa outra porta em vez da 5959. `ttb -m HOST phone` mostra os espaços de trabalho de outra máquina.

## Com o Tailscale
{: #with-tailscale}

1. Ligue *Tailscale* nas configurações, na página *Módulos*. Uma página *Tailscale* aparece à esquerda.
2. Se o Tailscale não estiver instalado ou conectado à sua conta, essa página tem o botão para isso. Instale-o também no
   celular e use a mesma conta nos dois.
3. *Conectar um celular…* mostra o código QR. Aponte a câmera do celular para ele.

Assim a página só existe para os aparelhos da sua rede Tailscale, não na rede de casa. Ela fica ligada até você desligá-la
ali ou fechar a janela. Para mantê-la sem uma janela, rode isto em uma aba:

```sh
ttb phone --tailscale
```

*Celulares pareados*, na mesma página, lista quem pode entrar; pressione um para esquecê-lo.

## O que ele faz
{: #what-it-does}

- Todos os espaços de trabalho com suas abas, no topo as que têm um agente que precisa de você. *New tab* abre uma nova.
- Um painel como ele é, com suas cores, e o que havia acima quando você rola para cima. O texto pode ser selecionado
  como em qualquer outro lugar.
- Uma linha para digitar. Enter no teclado do celular envia; várias linhas são coladas de uma vez.
- Teclas que um celular não tem: Esc, Tab, setas, Ctrl para a próxima letra. *Edit keys* no fim da fileira escolhe
  outras.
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

Não há servidores nossos no meio, e a página não carrega nada de outro lugar. Notificações não chegam a um celular que
está com a página fechada.

## Quando não funciona
{: #when-it-doesnt-work}

- **A página não abre:** sem `--listen` ou um dos caminhos acima, só este computador a alcança. Tente primeiro
  `http://127.0.0.1:5959` aqui.
- **O código não é aceito:** ele vale para um aparelho e por dez minutos. Pressione Enter no terminal para ter um novo.
- **O celular estava pareado e não está mais:** alguém rodou `ttb phone rm`, ou o navegador esqueceu a chave, como fazem
  as janelas privadas. Pareie-o de novo.
- **A página para:** ela existe enquanto `ttb phone` roda. Inicie-o em uma aba do ttb, e ele sobrevive à janela.
