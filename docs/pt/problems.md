# Quando não funciona
{: #when-it-doesnt-work}

Comece por isto; diz se um servidor roda, em que versão, onde estão as configurações e quais agentes têm hooks:

```sh
ttb doctor
```

## Não abre
{: #it-doesnt-open}

| Aparece | |
|---|---|
| *there is no display for a window here* | você está em um console simples ou em `ssh`. `ttb` mostra o espaço de trabalho no terminal |
| *already inside a ttb pane* | você já está em um. `ttb window` abre outra janela |
| *no server is running* | `ttb server start`, ou só `ttb` |
| *no TrueType monospace font found* | instale uma, ou indique um arquivo em `TTB_FONT` |
| *must be a directory only you can open* | a pasta do socket tem as permissões erradas: `chmod 700` nela |

## Algo parece errado
{: #something-looks-wrong}

- **Depois de uma atualização:** o servidor talvez ainda seja a versão antiga. Escolha *Reiniciar o servidor…*; no Linux
  e no macOS seus programas continuam.
- **As configurações sumiram:** veja [quando uma configuração não faz nada](settings.md#when-a-setting-does-nothing).
- **Os terminais têm o tamanho errado, ou não aceitam teclas:** o espaço de trabalho está
  [em uso em outro lugar](remote-workspaces.md#one-workspace-two-computers). *Retomar aqui* o traz de volta.
- **Sem ícone na bandeja no GNOME:** ele precisa da extensão AppIndicator.

## Procurar por assunto
{: #look-by-subject}

- [Faltam as sugestões e a conclusão](prompt.md#if-it-isnt-there)
- [Uma tecla não faz nada](keys.md#a-key-does-nothing)
- [O status de um agente está errado](hooks.md#check-that-it-works)
- [Uma máquina não conecta](remote.md#when-it-doesnt-connect)
- [Uma porta encaminhada não abre](ports.md#when-the-page-doesnt-open)
- [O git recusa algo](changes.md#when-something-is-in-the-way)
- [Uma atualização falha](update.md#when-it-doesnt-update)
- [O celular não entra](phone.md#when-it-doesnt-work)

## O log
{: #the-log}

`ttb server logs` mostra o fim do log do servidor e onde ele está, com a falha, se houve uma; três logs mais antigos
ficam ao lado.

`TTB_LOG=debug` antes de o servidor iniciar registra cada pedido pelo nome, `TTB_LOG=off` não registra nada. O que você
digita e o que os programas escrevem nunca está no log, mas as pastas estão: leia-o antes de passá-lo adiante.

## Relatar
{: #report-it}

*Relatar um problema* em Buscar em tudo abre a [lista de problemas](https://github.com/nathabonfim59/ttb/issues). Diga o
que você fez, o que aconteceu, e junte o que `ttb version` e `ttb doctor` mostram. *Sobre o ttb* copia a versão.

Para testar sem as suas configurações, comece com uma pasta vazia para elas, em um terminal fora do ttb. Os shells que
você tem continuam:

```sh
TTB_CONFIG_DIR=$(mktemp -d) TTB_SOCKET=$(mktemp -d)/s ttb
```
