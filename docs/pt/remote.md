# Outras máquinas
{: #other-machines}

O ttb usa o seu próprio `ssh`, então chaves, agentes e `~/.ssh/config` funcionam como em qualquer outro lugar.

## Conectar
{: #connect}

Em *Buscar em tudo*, digite `me@host`, `me@host:2222` ou o nome de uma máquina que você salvou ou tem em `~/.ssh/config`. Isso
abre o `ssh` em uma nova aba.

```sh
ttb machine add devbox me@10.0.0.5:2222 -- -J jump   # o que vem depois de -- são opções do ssh
ttb machine ls
ttb machine rm devbox
```

Elas são guardadas em `~/.config/ttb/servers.json`.

**Máquinas SSH…** em *Buscar em tudo* ou nas configurações lista as máquinas salvas, com um formulário para cada uma: endereço,
chave, host intermediário, proxy, como autenticar e mais. *Padrões para todas as máquinas* tem o que não está definido ali. Ali
também se acrescentam e removem encaminhamentos de porta que abrem com a conexão, e se importa o que `~/.ssh/config` tem.
**Editar ou salvar esta máquina SSH…** no menu de uma aba de `ssh` abre o formulário da máquina em que você está. O formulário
começa pelo que a maioria das máquinas precisa, e *mais opções* (Ctrl-O) tem o resto. *testar* (Ctrl-T) no formulário
experimenta a máquina antes de você salvá-la, em uma conexão própria: diz quanto demorou a autenticação, ou o que a impediu.
Tudo é guardado como opções do `ssh` em `servers.json`; senhas nunca ficam nele.

![As máquinas salvas build, devbox e shop-server, e linhas para adicionar uma ou importá-las da configuração do ssh.](../assets/manual/machines-light.webp "Máquinas SSH…")

![O formulário de uma máquina: nome, host, usuário, porta, senha, chave, host intermediário e mais, com os botões testar e salvar.](../assets/manual/form-light.webp "O formulário de uma máquina.")

O `ssh` verifica as chaves das máquinas como sempre faz. `{"verify_host_keys": false}` desliga isso, o que permite que qualquer um
no caminho se passe pela máquina.

Quando a conexão de uma aba de `ssh` falha, a aba fica: Enter conecta de novo e Ctrl-D a fecha. Ctrl-Shift-R reconecta a
qualquer momento.

A chave pode ser escolhida de `~/.ssh` com as setas esquerda e direita no formulário. *Senha* e *Frase secreta da chave* ficam
ocultas enquanto você digita; Ctrl-R as mostra. Elas vão para o chaveiro, como descrito [abaixo](#passwords), e uma senha só é
entregue àquela máquina, nunca a um host intermediário. *testar* experimenta o que está na tela, antes de algo ser salvo.

### O shell de lá
{: #the-shell-there}

O ttb inicia lá o seu shell de login (bash, zsh ou fish) com os mesmos acréscimos daqui, então uma aba por `ssh` mostra a pasta e
os códigos de saída e tem os recursos do prompt. Os scripts vão para uma pasta temporária, que some assim que o shell os lê.
Um comando, um túnel ou um `RemoteCommand` seu fica como está. Para um aparelho cujo `ssh` só aceita um login simples, defina
*Integração com o shell* como `não` no formulário da máquina. *Executar após autenticar* é uma linha que o shell de lá roda
primeiro.

## Senhas
{: #passwords}

Quando o `ssh` precisa de uma senha ou da frase secreta de uma chave, o ttb a pede e oferece guardá-la no chaveiro da sua área de
trabalho (GNOME Keyring, KWallet, KeePassXC: o que oferecer o Secret Service). Daí em diante, ela é usada sem perguntar, também
por `ttb -m devbox …`. Se ela estiver errada, o ttb pergunta de novo. Códigos que só valem uma vez nunca são guardados, e nada é
gravado em um arquivo.

```sh
ttb machine forget devbox      # tira o que foi guardado para ela; `machine rm` também faz isso
```

Um `ssh` que você mesmo digita em um shell não é tocado. Isso precisa do OpenSSH 8.4 ou mais novo.

## Arquivos
{: #files}

Em um painel que está em `ssh`, a página Arquivos do painel lateral (Ctrl-Shift-E, ou Ctrl-B `e`) mostra a outra máquina. Enter
abre uma pasta, ou um arquivo de até 4 MB no editor; Ctrl-S o salva de volta.

| Tecla | |
|---|---|
| `d` / `u` | baixar para `~/Downloads` / enviar |
| `t` | transferências: em que ponto cada uma está, e Enter para cancelar uma |
| `m`, `o`, `x` | renomear, mudar permissões, excluir depois que você digita yes |
| `n`, `N` | novo arquivo, nova pasta |
| `y`, `Y` | copiar o caminho, ou `host:path` |
| `g`, `~` | a pasta em que o shell está, a pasta pessoal |
| `.`, `r` | arquivos ocultos, ler de novo |
| `,` ou o botão direito | tudo isso como um menu |

Tab completa arquivos e pastas de lá, quando o shell diz em que pasta está.

As transferências continuam em segundo plano, também quando você fecha a janela. Um envio só recebe seu nome quando está completo,
e um arquivo baixado nunca substitui outro.

Em um espaço de trabalho remoto, onde a página Arquivos já mostra a outra máquina, `d` baixa um arquivo ou uma pasta e `Y` copia
`host:path`.

Abas abertas por *Buscar em tudo* compartilham a conexão, então uma senha é pedida uma só vez. Para um `ssh` que você mesmo
digitou, a página Arquivos precisa de uma chave ou de um agente. Excluir uma pasta exclui tudo o que há nela, exceto aquilo a que
os links levam.

## Copiar de lá
{: #copying-from-there}

Quando um programa em outra máquina quer pôr texto (OSC 52, OSC 5522) ou uma imagem PNG, JPEG, GIF ou WebP (OSC 5522) de até
16 MiB na área de transferência daqui, um aviso no canto inferior direito diz qual é a máquina e o que seria copiado. *Permitir
nesta aba* copia isso e o que vier de lá depois, até a janela fechar. A seta ao lado tem mais:

- *Permitir uma vez* copia só isto.
- *Sempre permitir nesta máquina* fica guardado, também para uma máquina que não estava salva, que passa a estar.
- *Não perguntar de novo nesta aba* recusa sem perguntar.

![Um aviso no canto inferior direito: devbox quer copiar para a área de transferência, com a primeira linha do texto e os botões Permitir nesta aba, uma seta e Agora não.](../assets/manual/asking-light.webp "Um programa em devbox quer copiar duas linhas.")

O aviso não recebe teclas e some depois de 20 segundos. Em um terminal sem mouse, *Responder a um pedido de cópia…* na busca
abre as mesmas opções. Para voltar atrás, mude a permissão ao editar a máquina, ou use o comando:

```sh
ttb machine clipboard devbox off
```

Sem a sua resposta nada é copiado, porque qualquer coisa que escreva no terminal poderia então substituir o que você copiou. O
programa recebe `DONE`, `EPERM` enquanto não é permitido, também enquanto o aviso pergunta, `EINVAL` quando os dados não são o que dizem ser, e `ENOSYS` quando ninguém
mostra o painel, ou no caso de uma imagem em um terminal em vez de uma janela.
[copier.py](https://github.com/nathabonfim59/ttb/blob/main/scripts/copier.py) é um pequeno programa que faz isso. O que está na área
de transferência daqui não pode ser lido de lá.

## Portas
{: #ports}

Inicie um servidor em `:3000` em um espaço de trabalho remoto (`ttb -m devbox attach`) e ele estará também aqui em
`http://localhost:3000`, ou em outro número quando a 3000 está ocupada. A linha de status diz qual. A porta é liberada quando o
programa termina. A configuração *Encaminhar portas de espaços de trabalho remotos* desliga isso.

Em uma aba que roda `ssh`, nada é encaminhado sozinho. A página Info do painel lateral (Ctrl-B `i`) lista o que está escutando lá.
Nos dois casos, estas teclas funcionam nela:

| Tecla | |
|---|---|
| Enter | abrir a porta no navegador, encaminhando-a antes se preciso |
| `f` | encaminhar uma porta |
| `+` | qualquer outro encaminhamento: `8080:3000`, `8080:db:5432`, `R 9000:3000` de lá para cá, `D 1080` para um proxy SOCKS |
| Space, `x` | desligar e ligar, remover |
| `s` | mantê-lo: abre com toda conexão àquela máquina salva |
| `y` | copiar o endereço que funciona daqui |

Ctrl-clique em um endereço `localhost` escrito por um programa de lá encaminha a porta e o abre. Todos eles escutam só nesta
máquina (`127.0.0.1`), a menos que você ponha outro endereço na frente: `0.0.0.0:8080:localhost:3000` permite que outros na sua
rede o usem. O que vem depois de um `#` diz para que serve: `8080:3000 # the shop`. Dois encaminhamentos podem ter a mesma porta
aqui, desde que só um deles esteja ligado.

## O ttb na outra máquina
{: #ttb-on-the-other-machine}

Shells que sobrevivem à conexão precisam do ttb lá também:

```sh
ttb machine install devbox     # põe esta versão em ~/.local/bin lá
ttb -m devbox attach           # qualquer comando funciona com -m
ttb machine forward devbox 3000 8080:80
```

Se a outra máquina é do mesmo tipo, ela recebe uma cópia deste programa. Senão, a mesma versão publicada é baixada aqui, conferida
e enviada para lá; isso funciona para os sistemas que a versão cobre.

### Espaços de trabalho de lá
{: #workspaces-over-there}

O seletor (Ctrl-Shift-O, ou Ctrl-B `w`) lista os espaços de trabalho deste computador e de todas as máquinas onde você usou o ttb,
cada um com o nome da máquina. Enter o mostra na mesma janela; a linha de status diz onde você está. *Novo espaço de trabalho em
devbox* cria um lá. Em uma máquina vista pela primeira vez, você compara a chave dela antes, e onde falta o ttb ele pergunta se deve
instalá-lo: isso grava `~/.local/bin/ttb` e nada mais.

A linha no topo tem as máquinas, com um ponto que mostra como cada uma está. As setas esquerda e direita mostram uma de cada vez,
assim como o nome dela depois de um `@` e seguido de um espaço (`@devbox `); Backspace volta para todas. Uma máquina que não está
conectada tem uma linha para conectar. *Abrir espaço de trabalho na máquina…* em *Buscar em tudo* começa pela máquina.

*Abrir espaço de trabalho em outra janela* também funciona lá, pela conexão que já existe: ela termina quando a primeira janela a
solta, e a segunda então se conecta sozinha. *Buscar em tudo* encontra as sessões anteriores de agentes da máquina em que você está.

O menu de uma máquina em *Máquinas SSH…* mostra só os espaços de trabalho dela, e instala ou atualiza o ttb lá. *Info* diz quanto
demora uma mensagem de ida e volta até a máquina.

As máquinas são consultadas quando você abre o seletor, por no máximo 20 segundos e sem perguntas. O que uma máquina tinha da última
vez aparece até ela responder. Uma que não pode ser alcançada diz por quê.

#### Um espaço de trabalho, dois computadores
{: #one-workspace-two-computers}

Um espaço de trabalho está em uso em um lugar de cada vez: os terminais têm o tamanho que têm lá, e só o que é digitado lá chega a
eles. Abri-lo em outro lugar o assume. A janela ou o terminal que o tinha diz então onde ele está em uso, e *Retomar aqui* (um
clique, ou Enter) o traz de volta, na hora e no tamanho certo.

Nada mais o move, exceto que uma janela fechada na máquina do espaço de trabalho o deixa para a que está esperando.
Um computador que perdeu a conexão e a recupera só recebe o espaço de trabalho de volta se ninguém o assumiu nesse meio-tempo, então
dois computadores nunca ficam puxando-o de um lado para o outro. Isso precisa de um ttb posterior ao 0.2.2 nos dois computadores e na
máquina com o espaço de trabalho; um mais antigo ainda muda o tamanho sempre que a janela dele muda.

Quando a conexão se perde, `attach` e `window` continuam mostrando o que havia ali e tentam de novo até a máquina responder. Os shells
nela nunca foram interrompidos.
