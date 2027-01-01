# No celular
{: #on-the-phone}

`ttb phone` faz do navegador de um celular ou tablet um cliente deste computador: seus espaços de trabalho, painéis e
agentes, com arquivos, alterações e GitHub ao lado. Nada vem de uma loja de aplicativos, mas ele pode ser
[instalado como um aplicativo](#as-an-app), com notificações quando um agente precisa de você. Ele roda até você
encerrá-lo com Ctrl-C. O aplicativo está em inglês.

```sh
ttb phone
```

Ele mostra um código QR e o endereço contido nele. O código no endereço pareia um aparelho, vale uma só vez e por dez
minutos; Enter mostra um novo.

![A página Pair this device com o código preenchido e um botão Pair.](../assets/manual/phone-pair-light.webp "O código vem com o endereço.")

![A lista de abas. Um agente que precisa de você é citado no topo.](../assets/manual/phone-list-light.webp "Quem precisa de você fica no topo.")

![Um painel com a pergunta de um agente, uma fileira de teclas e uma caixa para uma mensagem.](../assets/manual/phone-pane-light.webp "Um painel, com teclas que faltam em um celular.")

## Como chegar lá
{: #getting-there}

Por padrão, a página só existe para os programas deste computador, então um celular precisa de um caminho até ela. Os
bons criptografam o que passa pela rede e só deixam entrar os seus aparelhos:

- **O Tailscale** une os seus aparelhos em uma rede privada e criptografa o que passa entre eles. Com o HTTPS
  dele, a página pode ser instalada. Veja [abaixo](#with-tailscale).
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
3. Para instalar a página como aplicativo, ligue uma vez *MagicDNS* e *HTTPS Certificates*, na página *DNS* do painel de
   administração do Tailscale. Sem eles, todo o resto funciona.
4. *Conectar um celular…* mostra o código QR. Aponte a câmera do celular para ele.

Assim a página só existe para os aparelhos da sua rede Tailscale, não na rede de casa. Ela fica ligada até você desligá-la
ali ou fechar a janela. Para mantê-la sem uma janela, rode isto em uma aba:

```sh
ttb phone --tailscale
```

Com o HTTPS ligado, `tailscale serve` entrega a página em `https://NAME.TAILNET.ts.net:5959` enquanto o ttb o mantiver
rodando. O certificado para isso coloca o nome deste computador e o da sua rede Tailscale em uma lista pública, como todo
certificado; a página em si continua privada.

*Celulares pareados*, na mesma página, lista quem pode entrar; pressione um para esquecê-lo.

## Como aplicativo
{: #as-an-app}

Com HTTPS, a página pode ser instalada. Ela ganha um ícone próprio, fica sem as barras do navegador e também abre sem
conexão, para dizer que não há nenhuma.

- **Android, e Chrome ou Edge em qualquer lugar:** *Settings* e depois *Install as an App…*.
- **iPhone e iPad:** pressione *Compartilhar* no Safari e escolha *Adicionar à Tela de Início*. Faça isso antes de parear:
  um aplicativo na Tela de Início começa sem nada do que o Safari sabe, então digite o código lá. Para um aparelho que já
  está pareado no Safari, *Settings* e *Add a Device…* mostram outro código.

As **notificações** começam desligadas. *Settings* tem uma chave para quando um agente precisa de você, outra para quando um
turno termina, e *Send One to Try*. Elas também chegam com o aplicativo fechado, enquanto `ttb phone` roda e alcança a
internet. Uma notificação espera oito segundos, para que o que você responde no computador fique em silêncio, e um aparelho
com o aplicativo aberto não recebe nenhuma.

Uma notificação passa pelo serviço do fabricante do navegador, como todas. Ela vai vazia: o celular pergunta a este
computador o que aconteceu, então ninguém no meio fica sabendo. Sem um caminho até este computador, ela só diz que um
agente tem novidades.

No Android, *Compartilhar* em outros aplicativos também oferece o ttb, e dá um texto ou um link a um dos seus agentes.

## Agentes
{: #agents}

![A caixa de entrada com um cartão. Nele, a pergunta, o fim do terminal, teclas para responder e uma caixa para a resposta.](../assets/manual/phone-inbox-light.webp "Respondido sem sair da caixa de entrada.")

*Inbox* mostra primeiro os agentes que precisam de você, depois os que terminaram. Pressione um cartão para ver o fim do
terminal dele e responder ali mesmo, com uma tecla ou uma mensagem. *Dealt With* o tira dali. *Board* mostra os mesmos
agentes por estado.

Na aba de um agente há uma caixa para uma mensagem inteira, que fica lá até você enviá-la, mesmo que o aplicativo feche. `@`
oferece arquivos do projeto e `/`, os comandos do agente. O clipe envia uma imagem ou um arquivo para este computador e
coloca o caminho na mensagem. *⋯* tem *Have It Review the Changes* e *Fork Agent Session*.

## Terminais
{: #terminals}

- Um painel aparece com suas cores, e com o que havia acima quando você rola para cima. O texto pode ser selecionado como
  em qualquer outro lugar.
- Em um shell, cada letra vai para lá enquanto você digita, com as sugestões do teclado. O botão à esquerda troca para uma
  caixa de linha inteira, e de volta.
- A fileira de teclas tem as que faltam em um celular. Ctrl, Alt e Shift valem para a próxima tecla, e as setas se repetem
  enquanto você as segura. *Edit keys*, no fim dela, escolhe e ordena as teclas, também com textos seus, como `git status`.
- Um toque clica em programas que usam o mouse, como `htop` e `lazygit`, e um dedo rola neles. Dois dedos mudam o tamanho
  do texto.
- Um painel toma o tamanho da tela quando nenhuma janela o mostra. O botão com os quatro cantos faz isso em qualquer caso,
  até você sair da aba ou pressioná-lo de novo.
- *⋯* procura texto no que já rolou, lista os comandos recentes, divide, troca e fecha painéis, e mostra processos e portas.
- Deslizar o dedo no topo leva ao próximo painel ou aba.

As abas podem ser abertas com um shell ou um agente, em uma worktree, em outra pasta ou em outra máquina, e podem ser
renomeadas, agrupadas, postas para dormir, fechadas e reabertas.

## Arquivos, alterações e GitHub
{: #files-changes-and-github}

![A página Changes com uma mensagem, arquivos preparados e os outros.](../assets/manual/phone-changes-light.webp "Preparar, fazer commit e enviar.")

- **Files** mostra a pasta do painel em que você estava. O texto tem cores, Markdown aparece formatado e imagens são
  mostradas. O lápis edita; se outro programa mudou o arquivo nesse meio-tempo, ele pergunta antes de gravar. Arquivos
  podem ser criados, renomeados, excluídos, salvos no aparelho e trazidos dele.
- **Changes** prepara, retira e descarta arquivos, faz commit, push e pull, e troca de branch. O relógio abre o histórico.
- **GitHub** lista pull requests e issues, com comentários, verificações e alterações, por meio do `gh` neste computador.
  Ele fica no menu *⋯*, assim como as worktrees.
- **Search everywhere**, a lupa, encontra abas, ações, sessões passadas e arquivos.

## Em um tablet
{: #on-a-tablet}

![As abas à esquerda, um terminal no meio e as alterações à direita.](../assets/manual/phone-tablet-light.webp "Deitado, tudo está à vista.")

A partir de 760 pixels, a lista de abas fica à esquerda e todos os painéis de uma aba aparecem juntos; arraste a linha entre
eles. Arquivos, alterações e as outras páginas abrem ao lado dos terminais com o tablet deitado, e no lugar deles com o
tablet em pé. Um teclado funciona como em um terminal, e Ctrl+Shift+P procura em tudo.

## Quem entra
{: #who-gets-in}

Um aparelho pareado pode fazer o que você pode fazer em um terminal aqui. Cada um tem sua própria chave; este computador
guarda só um hash dela, em `phones.json` na pasta de estado.

```sh
ttb phone ls
ttb phone rm "iPhone"
```

*Settings* no aplicativo também lista os aparelhos, esquece-os e mostra um código para mais um. Esquecer vale na hora,
também com a página aberta. Depois de cinco códigos errados, o código deixa de valer.

Não há servidores nossos no meio, e a página não carrega nada de outro lugar. O que está nos terminais nunca é
guardado no aparelho.

## Quando não funciona
{: #when-it-doesnt-work}

- **A página não abre:** sem `--listen` ou um dos caminhos acima, só este computador a alcança. Tente primeiro
  `http://127.0.0.1:5959` aqui.
- **O código não é aceito:** ele vale para um aparelho e por dez minutos. Pressione Enter no terminal para ter um novo.
- **Não dá para instalar nem ligar as notificações:** o endereço precisa começar com `https://`. Com o Tailscale,
  `ttb phone --tailscale` diz o que falta. Um iPhone só tem notificações no aplicativo da Tela de Início.
- **O celular estava pareado e não está mais:** alguém rodou `ttb phone rm`, ou o navegador esqueceu a chave, como fazem
  as janelas privadas. Pareie-o de novo.
- **A página para:** ela existe enquanto `ttb phone` roda. Inicie-o em uma aba do ttb, e ele sobrevive à janela.
