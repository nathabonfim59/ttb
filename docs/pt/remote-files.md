# Arquivos por SSH
{: #files-over-ssh}

A página Arquivos do painel lateral funciona também em outra máquina, pelo seu próprio `ssh`. Nada precisa ser instalado
lá.

## Arquivos
{: #files}

Em um painel que está em `ssh`, a página Arquivos do painel lateral (Ctrl-Shift-E, ou Ctrl-B `e`) mostra a outra
máquina. Enter abre uma pasta, ou um arquivo de até 4 MB no editor; Ctrl-S o salva de volta.

| Tecla | |
|---|---|
| `d` / `u` | baixar para `~/Downloads` / enviar |
| `t` | transferências: em que ponto cada uma está, e Enter para cancelar uma |
| `m`, `o`, `x` | renomear, mudar permissões, excluir depois que você pressiona *Excluir* |
| `n`, `N` | novo arquivo, nova pasta |
| `y`, `Y` | copiar o caminho, ou `host:path` |
| `g`, `~` | a pasta em que o shell está, a pasta pessoal |
| `.`, `r` | arquivos ocultos, ler de novo |
| `,` ou o botão direito | tudo isso como um menu |

Tab completa arquivos e pastas de lá, quando o shell diz em que pasta está.

As transferências continuam em segundo plano, também quando você fecha a janela. Um envio só recebe seu nome quando está
completo, e um arquivo baixado nunca substitui outro.

Se uma transferência falha, a lista de transferências diz por quê. *this pane's connection can't be shared* quer dizer
que Arquivos não consegue entrar sozinho ali: use uma chave ou um agente, ou abra a máquina por Buscar em tudo.

Em um espaço de trabalho remoto, onde a página Arquivos já mostra a outra máquina, `d` baixa um arquivo ou uma pasta e
`Y` copia `host:path`.

Abas abertas por *Buscar em tudo* compartilham a conexão, então uma senha é pedida uma só vez. Para um `ssh` que você
mesmo digitou, a página Arquivos precisa de uma chave ou de um agente. Excluir uma pasta exclui tudo o que há nela,
exceto aquilo a que os links levam.

## Soltar e colar
{: #drop-and-paste}

Arquivos soltos ou colados em um painel que está em `ssh` são copiados para aquela máquina, e os caminhos deles são
digitados ali. [Agentes](agents.md#pictures-and-files) diz para onde vão.

## Copiar de lá
{: #copying-from-there}

Quando um programa em outra máquina quer pôr texto (OSC 52, OSC 5522) ou uma imagem PNG, JPEG, GIF ou WebP (OSC 5522) de
até 16 MiB na área de transferência daqui, um aviso no canto inferior direito diz qual é a máquina e o que seria
copiado. *Permitir nesta aba* copia isso e o que vier de lá depois, até a janela fechar. A seta ao lado tem mais:

- *Permitir uma vez* copia só isto.
- *Sempre permitir nesta máquina* fica guardado, também para uma máquina que não estava salva, que passa a estar.
- *Não perguntar de novo nesta aba* recusa sem perguntar.

![Um aviso no canto inferior direito: devbox quer copiar para a área de transferência, com a primeira linha do texto e os botões Permitir nesta aba, uma seta e Agora não.](../assets/manual/asking-light.webp "Um programa em devbox quer copiar duas linhas.")

O aviso não recebe teclas e some depois de 20 segundos. Em um terminal sem mouse, *Responder a um pedido de cópia…* na
busca abre as mesmas opções. Para voltar atrás, mude a permissão ao editar a máquina, ou use o comando:

```sh
ttb machine clipboard devbox off
```

Sem a sua resposta nada é copiado, porque qualquer coisa que escreva no terminal poderia então substituir o que você
copiou. O programa recebe `DONE`, `EPERM` enquanto não é permitido, também enquanto o aviso pergunta, `EINVAL` quando os
dados não são o que dizem ser, e `ENOSYS` quando ninguém mostra o painel, ou no caso de uma imagem em um terminal em vez
de uma janela. [copier.py](https://github.com/nathabonfim59/ttb/blob/main/scripts/copier.py) é um pequeno programa que
faz isso. O que está na área de transferência daqui não pode ser lido de lá.
