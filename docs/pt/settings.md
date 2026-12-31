# Configurações
{: #settings}

*Configurações…* (Ctrl-, na janela, Ctrl-B `s` em um terminal) muda a maior parte delas. Na janela, elas ficam em
páginas à esquerda: um clique ou Tab e Shift-Tab vai para outra, e digitar busca em todas.

![As configurações: páginas à esquerda, e a página Aparência com tema, idioma e fonte.](../assets/manual/settings-light.webp "Ctrl-, abre as configurações.")

Configurações que andam juntas ficam em um mesmo cartão. Onde há duas ou três opções, pressione a que você quer, ou
Enter para a próxima; onde há mais, Enter abre uma lista e Esc volta.

Um ponto marca o que você alterou. *Mostrar só o que foi alterado* esconde o resto, e Ctrl-E em uma linha a redefine.
Digitar encontra configurações pelo que fazem ou pela chave, e também atalhos de teclado. *Fonte* lista as fontes desta
máquina que servem para um terminal; *Outro nome…* aceita qualquer outra.

![As configurações com a palavra font digitada: tudo o que tem a ver com fontes, também atalhos de teclado.](../assets/manual/settings-typed-light.webp "Digitar busca em todas as páginas.")

## As páginas
{: #the-pages}

| Página | O que há nela |
|---|---|
| Aparência | [tema](themes.md), fonte, idioma, a aparência da janela |
| Terminal | cursor, prompt, cópia, mouse, links |
| Abas e painéis | onde ficam as abas, o que é perguntado ao fechar, a barra lateral e o painel lateral |
| Agentes | a caixa de entrada, continuar depois de um reinício, [hooks](hooks.md) |
| Editor | como os arquivos abrem, servidores de linguagem, [Neovim](neovim.md), diffs |
| Notificações | o aviso sonoro, quando avisar você, o ícone na bandeja |
| Máquinas remotas | [máquinas salvas](remote.md#save-a-machine) com as suas [portas](ports.md#ports-of-a-machine), e o que vale para todas as conexões |
| Atalhos | [teclas](keys.md) |
| Atualizações | [quando e como](update.md) |
| Módulos | o que nem todos usam: [GitHub](github.md), [worktrees](worktrees.md#the-page-of-all-worktrees), [Tailscale](phone.md#with-tailscale) e [servidores de linguagem](editor.md#language-servers) |
| Tailscale | existe enquanto o módulo está ligado: celulares e [suas outras máquinas](remote.md#machines-in-your-tailscale-network) |
| Servidores de linguagem | existe enquanto o módulo está ligado: um [servidor](editor.md#language-servers) para cada linguagem |

## Módulos
{: #modules}

Partes de que nem todos precisam podem ser ligadas e desligadas por inteiro:

- **GitHub** vem ligado. Desligado, a página dele sai do painel lateral, e issues e pull requests não são mais carregados.
- **Worktrees** vem desligado. Ligado, o painel ganha uma [página](worktrees.md#the-page-of-all-worktrees) com o que acontece em
  cada uma, o histórico e a limpeza.
- **Tailscale** vem desligado. Ligado, ganha uma página própria nas configurações, para [um celular](phone.md#with-tailscale) e
  para [suas outras máquinas](remote.md#machines-in-your-tailscale-network). Antes disso, o ttb não verifica se o Tailscale existe.
- **Servidores de linguagem** vêm desligados. Ligados, o editor mostra erros, sugere nomes e vai para definições, com
  [programas](editor.md#language-servers) que você instalou, e eles ganham uma página própria nas configurações.

## O arquivo
{: #the-file}

Elas são guardadas em `~/.config/ttb/config.json`; toda chave é opcional, e as edições valem na hora.

É JSON, e você só escreve o que é diferente:

```json
{
  "theme_preset": "nord",
  "font_family": "JetBrains Mono",
  "font_size": 14,
  "confirm_close": "always"
}
```

No Windows é `%APPDATA%\ttb\config.json`. [Todas as configurações](all-settings.md) lista as chaves. Copie o arquivo
para outro computador para ter o mesmo lá; as [máquinas salvas](remote.md) ficam ao lado, em `servers.json`, sem senhas.

## Quando uma configuração não faz nada
{: #when-a-setting-does-nothing}

- Um erro no arquivo, como uma vírgula que falta, é avisado na linha de status. Até ele sumir, vale o que estava
  definido antes, e uma cópia do arquivo fica em `config.json.corrupt`.
- Um valor não permitido conta como o padrão, e um número além dos limites, como o mais próximo permitido.
- `shell`, `env` e `scrollback_limit` valem para painéis novos. Os que estão abertos ficam como estão.
- Algumas só valem para a janela: um terminal tem fonte, opacidade e cursor próprios.
