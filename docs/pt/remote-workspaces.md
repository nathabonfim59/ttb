# O ttb na outra máquina
{: #ttb-on-the-other-machine}

Shells que sobrevivem à conexão precisam do ttb lá também:

```sh
ttb machine install devbox     # põe esta versão em ~/.local/bin lá
ttb -m devbox attach           # qualquer comando funciona com -m
ttb machine forward devbox 3000 8080:80
```

Se a outra máquina é do mesmo tipo, ela recebe uma cópia deste programa. Senão, a mesma versão publicada é baixada aqui,
conferida e enviada para lá; isso funciona para os sistemas que a versão cobre.

`~/.local/bin` não precisa estar no `PATH` de lá. Para atualizá-lo depois, rode `ttb machine install` de novo.

## Espaços de trabalho de lá
{: #workspaces-over-there}

O seletor (Ctrl-Shift-O, ou Ctrl-B `w`) lista os espaços de trabalho deste computador e de todas as máquinas onde você
usou o ttb, cada um com o nome da máquina. Enter o mostra na mesma janela; a linha de status diz onde você está. *Novo
espaço de trabalho em devbox* cria um lá. Em uma máquina vista pela primeira vez, você compara a chave dela antes, e
onde falta o ttb ele pergunta se deve instalá-lo: isso grava `~/.local/bin/ttb` e nada mais.

A linha no topo tem as máquinas, com um ponto que mostra como cada uma está. As setas esquerda e direita mostram uma de
cada vez, assim como o nome dela depois de um `@` e seguido de um espaço (`@devbox `); Backspace volta para todas. Uma
máquina que não está conectada tem uma linha para conectar. *Abrir espaço de trabalho na máquina…* em *Buscar em tudo*
começa pela máquina.

*Abrir espaço de trabalho em outra janela* também funciona lá, pela conexão que já existe: ela termina quando a primeira
janela a solta, e a segunda então se conecta sozinha. *Buscar em tudo* encontra as sessões anteriores de agentes da
máquina em que você está.

O menu de uma máquina em *Máquinas SSH…* mostra só os espaços de trabalho dela, e instala ou atualiza o ttb lá. *Info*
diz quanto demora uma mensagem de ida e volta até a máquina.

As máquinas são consultadas quando você abre o seletor, por no máximo 20 segundos e sem perguntas. O que uma máquina
tinha da última vez aparece até ela responder. Uma que não pode ser alcançada diz por quê. A conexão feita para isso
fica por dois minutos, então abrir um desses espaços de trabalho não faz login de novo; no Windows, o `ssh` não consegue
fazer isso. Se a sua configuração tem um `ControlPath`, é ele que é usado.

## Um espaço de trabalho, dois computadores
{: #one-workspace-two-computers}

Um espaço de trabalho está em uso em um lugar de cada vez: os terminais têm o tamanho que têm lá, e só o que é digitado
lá chega a eles. Abri-lo em outro lugar o assume. A janela ou o terminal que o tinha diz então onde ele está em uso, e
*Retomar aqui* (um clique, ou Enter) o traz de volta, na hora e no tamanho certo.

Nada mais o move, exceto que uma janela fechada na máquina do espaço de trabalho o deixa para a que está esperando. Um
computador que perdeu a conexão e a recupera só recebe o espaço de trabalho de volta se ninguém o assumiu nesse
meio-tempo, então dois computadores nunca ficam puxando-o de um lado para o outro. Isso precisa de um ttb posterior ao
0.2.2 nos dois computadores e na máquina com o espaço de trabalho; um mais antigo ainda muda o tamanho sempre que a
janela dele muda.

## Quando a conexão cai
{: #when-the-connection-is-lost}

Quando a conexão se perde, `attach` e `window` continuam mostrando o que havia ali e tentam de novo até a máquina
responder. Os shells nela nunca foram interrompidos.

Ele tenta na hora, o que basta quando só o servidor de lá foi reiniciado, depois de cerca de um segundo, dois, cinco, e
a cada quinze. Depois da primeira tentativa que falha, uma caixa diz por quê e mostra o que você pode fazer:

![Uma caixa sobre um espaço de trabalho remoto: a conexão com devbox caiu, com o motivo e as respostas Esperar, Voltar a este computador e Tentar agora.](../assets/manual/lost-light.webp "O que havia ali continua à vista.")

- *Tentar agora* não espera a próxima tentativa e pede uma senha se for preciso. As outras tentativas nunca pedem: usam
  suas chaves e o chaveiro.
- *Voltar a este computador* mostra os espaços de trabalho daqui.
- *Esperar* guarda a caixa, para ler o que havia ali. Qualquer tecla ou um clique a traz de volta.

Em um terminal, Ctrl-C sai.

## Quando uma máquina tem outra chave
{: #when-a-machine-has-another-key}

Uma máquina que foi reinstalada tem uma chave nova, e o `ssh` a recusa, pois não sabe distinguir isso de alguém no meio
do caminho. O ttb avisa e oferece *Substituir chave…*, que mostra a chave conhecida e a nova:

![Uma pergunta que mostra a chave conhecida e a nova chave de devbox, com as respostas Cancelar e Substituir chave.](../assets/manual/lost-replace-light.webp "As duas chaves, antes de qualquer mudança.")

Compare a nova com a da própria máquina, que `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub` mostra lá, e substitua a
chave só se forem iguais. O ttb então aceita essa chave e nenhuma outra. O arquivo de chaves conhecidas como era fica ao
lado, como `known_hosts.old`. A mesma pergunta aparece ao abrir um espaço de trabalho em uma máquina assim.

*a outra máquina tem um ttb mais antigo* aparece quando algo precisa de um mais novo lá: instale-o de novo e reinicie o
servidor dele com `ttb server restart` naquela máquina.
