# Encontrar qualquer coisa
{: #find-anything}

O ttb tem uma busca para o que você pode fazer e para onde pode ir, e outras para texto: no histórico de rolagem, em
arquivos e no seu histórico de comandos.

| Procurar | Pressione | Em um terminal |
|---|---|---|
| uma ação, uma aba, a sessão de um agente, uma máquina | Ctrl-Shift-P | Ctrl-B Space |
| texto no histórico de rolagem de um painel | Ctrl-Shift-F | Ctrl-B `/` |
| texto nos arquivos do projeto | *Painel lateral: busca* | Ctrl-B `f` |
| um arquivo pelo nome | Ctrl-Shift-E, depois `/` | Ctrl-B `e`, depois `/` |
| um comando que você já rodou | Ctrl-R [no prompt](prompt.md#search-the-history) | Ctrl-R |
| uma configuração | Ctrl-, e digite | Ctrl-B `s` e digite |

## Buscar em tudo
{: #search-everywhere}

Digite qualquer parte das palavras, em qualquer ordem: *pai fech* encontra *Fechar painel*. Up e Down escolhem, Enter
aceita a linha marcada, Esc fecha. Tab passa para a próxima página no topo, que limita a lista a um tipo:

- **Ações:** tudo o que o programa sabe fazer, com as teclas.
- **Terminais:** as abas de todos os espaços de trabalho, os espaços de trabalho, e linhas que iniciam um agente ou
  outro shell em uma aba nova.
- **Sessões:** o que você já conversou com agentes de código. Enter
  [continua uma delas](agents.md#go-on-with-a-session).
- **Hosts:** máquinas salvas e as de `~/.ssh/config`. `me@host` digitado por inteiro conecta a uma máquina que não está
  na lista.

![Buscar em tudo com a palavra pane digitada: ações, terminais e sessões anteriores de agentes.](../assets/manual/search-light.webp "Buscar em tudo com “pane” digitado. As páginas no topo limitam a um só tipo.")

O que você mais usa vem primeiro em *Buscar em tudo*. Ctrl-E em um espaço de trabalho ali oferece renomeá-lo, pará-lo,
excluí-lo ou abri-lo em outra janela; em uma sessão anterior de agente, bifurcá-la, copiar o ID ou tirá-la da lista.

As ações também são encontradas pelos nomes em inglês, seja qual for o idioma da interface.

## No histórico de rolagem
{: #in-the-scrollback}

Ctrl-Shift-F abre uma linha para digitar. Os resultados são marcados enquanto você digita, a começar pelo mais novo.

- Enter ou Up vai para um mais antigo, Down para um mais novo. Na janela, F3 e Shift-F3 também fazem isso.
- Tab passa a distinguir maiúsculas de minúsculas, ou deixa de fazê-lo.
- `/err(or)?/`, entre barras, é uma expressão regular.
- Esc fecha.

A busca percorre o que o painel ainda tem. Se algo que estava ali não é encontrado, já saiu do histórico: aumente
`scrollback_limit` para a próxima vez.

## Em arquivos
{: #in-files}

Aqui o painel lateral procura nos arquivos.

Busca enquanto você digita, nos repositórios de todos os painéis, o deste primeiro.

- Alt-C diferencia maiúsculas, Alt-W busca palavras inteiras e Alt-R aceita uma expressão regular, assim como texto
  entre barras, como `/fn \w+/`.
- Uma expressão errada é explicada abaixo do campo. As mesmas três opções estão no campo de busca dentro de um arquivo.
- A seta para baixo vai para os resultados, e Enter em um arquivo o recolhe.
- Arquivos ocultos entram na busca quando a página Arquivos os mostra.
- São mostrados no máximo 2.000 resultados, e 100 por arquivo.

## Digitar em campos
{: #typing-in-fields}

Em todo campo, Ctrl e as setas andam por palavras, com Shift elas selecionam, Ctrl-Backspace e Ctrl-Delete apagam uma
palavra, Ctrl-A seleciona tudo, Ctrl-C, Ctrl-X e Ctrl-V copiam, recortam e colam, Ctrl-Z desfaz e Ctrl-Y refaz.
