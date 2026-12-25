# Atualizar e remover
{: #update-and-remove}

O ttb se atualiza sozinho. A partir da 0.1.0, ponha o novo binário no lugar à mão uma vez.

O ttb procura uma nova versão ao iniciar e a cada seis horas, baixa-a em segundo plano e a confere com a soma de
verificação. Nada é instalado até você mandar: *Instalar atualização e reiniciar a janela* em *Buscar em tudo*, ou
*Versão* no fim das configurações. A janela abre de novo já na nova versão e **seus shells continuam rodando**. Se a
nova versão não abrir a janela, a antiga é posta de volta.

Em um terminal:

```sh
ttb update --check   # só verifica
ttb update           # baixa, confere e instala
```

## O servidor continua
{: #the-server-goes-on}

O servidor continua na versão antiga até você escolher *Reiniciar o servidor…* ou rodar `ttb server restart`. No Linux e
no macOS, **tudo o que está nos painéis continua**, inclusive agentes e programas em tela cheia: o servidor se torna a
nova versão ali mesmo, e as janelas se reconectam sozinhas. Se o novo arquivo não puder rodar, o servidor antigo fica.
No Windows, e quando o servidor é o 0.1.0, os programas terminam: layout, pastas e telas voltam, com um shell novo em
cada painel.

Até lá, a janela e o servidor têm versões diferentes, o que funciona. `ttb doctor` avisa quando é assim.

## Configurações de atualização
{: #settings-for-updates}

| Configuração | |
|---|---|
| `check_for_updates` | com `false`, nunca procura por conta própria |
| `auto_download_updates` | com `false`, só avisa, para conexões limitadas |
| `update_channel` | `stable`, ou `nightly` para builds do código mais recente, quando houver. Elas não são testadas como uma versão publicada |
| `http_proxy` | como `http://127.0.0.1:7890` ou `socks5://127.0.0.1:1080`, para atualizações e a página GitHub. Sem ele, vale o proxy definido no macOS ou no Windows, depois `HTTPS_PROXY` e `ALL_PROXY`. Os programas nos painéis seguem o próprio ambiente |

A verificação pergunta ao GitHub qual é a versão mais recente e não envia mais nada. Ela precisa do `curl`. Um ttb vindo
de um pacote do sistema nunca é substituído: ele avisa da nova versão, e seu gerenciador de pacotes a traz.

## Quando não atualiza
{: #when-it-doesnt-update}

- *updates need curl, which isn't here*: instale o `curl`.
- *doesn't match its checksum, so it was thrown away*: o arquivo chegou danificado. Tente de novo.
- Atrás de um proxy, defina `http_proxy` como acima.
- *can't replace*: o programa está em uma pasta em que você não pode escrever. Instale-o em `~/.local/bin`, ou
  atualize-o do jeito que o instalou.

## Vindo do ttb59
{: #from-ttb59}

Até a 0.1.0, o ttb se chamava ttb59. Nada precisa ser feito à mão:

- Configurações, layout, telas salvas e máquinas vão para `~/.config/ttb` e `~/.local/state/ttb` quando o servidor
  inicia pela primeira vez. Links com os nomes antigos ficam no lugar.
- Um servidor do ttb59 em execução continua, e o ttb mostra os espaços de trabalho dele. `ttb server restart` o
  transforma na nova versão sem interromper o que está nos painéis, exceto no caso da própria 0.1.0, cujos programas
  terminam.
- Variáveis que começam com `TTB59_` ainda valem, `ttb59` funciona como comando dentro dos painéis, e os hooks dos
  agentes continuam. `ttb hooks install all` os grava de novo.
- As senhas no chaveiro são encontradas. O `.ttb59/setup` de um repositório e os checkouts em `.ttb59/worktrees`
  continuam funcionando.
- Outra máquina pode ainda ter o ttb59: o ttb o usa lá até um `ttb machine install`.

No macOS, o app é outro para o sistema, então é preciso conceder de novo as permissões e definir de novo o terminal
padrão.

## Remover
{: #remove}

`ttb hooks remove all`, `ttb server stop`, depois apague o binário, `~/.config/ttb` (configurações) e
`~/.local/state/ttb` (layout e telas salvas).
