# Conectar com SSH
{: #connect-with-ssh}

O ttb usa o seu próprio `ssh`, então chaves, agentes e `~/.ssh/config` funcionam como em qualquer outro lugar.

## Conectar
{: #connect}

Em *Buscar em tudo*, digite `me@host`, `me@host:2222` ou o nome de uma máquina que você salvou ou tem em
`~/.ssh/config`. Isso abre o `ssh` em uma nova aba.

```sh
ttb machine add devbox me@10.0.0.5:2222 -- -J jump   # o que vem depois de -- são opções do ssh
ttb machine ls
ttb machine rm devbox
```

Elas são guardadas em `~/.config/ttb/servers.json`.

## Máquinas na sua rede Tailscale
{: #machines-in-your-tailscale-network}

Com o módulo *Tailscale* ligado, em *Módulos* nas configurações, a página dele lista as outras máquinas da sua rede. As que
respondem com um servidor SSH também estão em *Nova aba com…* e em *Buscar em tudo*. Na primeira vez, o ttb pergunta o seu nome
de usuário lá. Depois salva a máquina e conecta.

*sem ssh* significa que nada responde na porta 22: ligue o servidor SSH daquela máquina. Uma que está *offline* está desligada
ou não está conectada ao Tailscale.

## Salvar uma máquina
{: #save-a-machine}

**Máquinas SSH…** em *Buscar em tudo* abre *Máquinas remotas* nas configurações: as máquinas salvas e, abaixo delas, o que
vale para todas as conexões. Um clique em uma máquina abre a página dela, com [as suas portas](ports.md#ports-of-a-machine).
*Editar…* ali tem o formulário: endereço, chave, host intermediário, proxy, como autenticar e mais. *Mais* conecta, duplica
e exclui. *Todas as máquinas* tem as portas e opções que todas compartilham, e *Importar de ~/.ssh/config…* traz o que há lá.

![Máquinas remotas nas configurações: devbox está conectada e uma das portas dela não está aberta; Todas as máquinas tem uma porta. Abaixo há linhas para adicionar ou importar máquinas, e as configurações de todas as conexões.](../assets/manual/machines-light.webp "Máquinas remotas")

**Editar ou salvar esta máquina SSH…** no menu de uma aba de `ssh` abre o formulário da máquina em que você está.

O formulário começa pelo que a maioria das máquinas precisa, e *mais opções* (Ctrl-O) tem o resto. *testar* (Ctrl-T) no
formulário experimenta a máquina antes de você salvá-la, em uma conexão própria: diz quanto demorou a autenticação, ou o
que a impediu. Tudo é guardado como opções do `ssh` em `servers.json`; senhas nunca ficam nele.

A chave pode ser escolhida de `~/.ssh` com as setas esquerda e direita no formulário. *Senha* e *Frase secreta da chave*
ficam ocultas enquanto você digita; Ctrl-R as mostra. Elas vão para o chaveiro, como descrito [abaixo](#passwords), e
uma senha só é entregue àquela máquina, nunca a um host intermediário. *testar* experimenta o que está na tela, antes de
algo ser salvo.

![O formulário de uma máquina: nome, host, usuário, porta, senha, chave, host intermediário e mais, com os botões testar e salvar.](../assets/manual/form-light.webp "O formulário de uma máquina.")

## O shell de lá
{: #the-shell-there}

O ttb inicia lá o seu shell de login (bash, zsh ou fish) com os mesmos acréscimos daqui, então uma aba por `ssh` mostra
a pasta e os códigos de saída e tem os recursos do prompt. Os scripts vão para uma pasta temporária, que some assim que
o shell os lê. Um comando, um túnel ou um `RemoteCommand` seu fica como está. Para um aparelho cujo `ssh` só aceita um
login simples, defina *Integração com o shell* como `não` no formulário da máquina. *Executar após autenticar* é uma
linha que o shell de lá roda primeiro.

## Senhas
{: #passwords}

Quando o `ssh` precisa de uma senha ou da frase secreta de uma chave, o ttb a pede e oferece guardá-la no chaveiro da
sua área de trabalho (GNOME Keyring, KWallet, KeePassXC: o que oferecer o Secret Service). Daí em diante, ela é usada
sem perguntar, também por `ttb -m devbox …`. Se ela estiver errada, o ttb pergunta de novo. Códigos que só valem uma vez
nunca são guardados, e nada é gravado em um arquivo.

```sh
ttb machine forget devbox      # tira o que foi guardado para ela; `machine rm` também faz isso
```

Um `ssh` que você mesmo digita em um shell não é tocado. Isso precisa do OpenSSH 8.4 ou mais novo.

## Quando não conecta
{: #when-it-doesnt-connect}

Quando a conexão de uma aba de `ssh` falha, a aba fica: Enter conecta de novo e Ctrl-D a fecha. Ctrl-Shift-R reconecta a
qualquer momento.

- *testar* no formulário mostra o que o `ssh` disse. Se aparecer `Permission denied`, a chave ou a senha está errada;
  confira também *Usuário*.
- Se `ssh NAME` em um shell também falha, o motivo está na sua configuração do `ssh`, e não no ttb.
- *there is no keychain here*: o seu ambiente não tem um chaveiro que o ttb possa usar. A senha é pedida a cada vez, ou
  use uma chave.

O `ssh` verifica as chaves das máquinas como sempre faz. `{"verify_host_keys": false}` desliga isso, o que permite que
qualquer um no caminho se passe pela máquina.
