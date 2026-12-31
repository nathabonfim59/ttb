# O editor
{: #the-editor}

O editor é pequeno e está sempre ali: o bastante para corrigir uma linha sem sair da janela. Se você prefere o seu, o
ttb pode mostrar [o seu Neovim](neovim.md) no lugar dele.

![Um arquivo TypeScript no editor, com o nome e botões para salvar, buscar e substituir no topo.](../assets/manual/editor-light.webp "Um arquivo no editor, com uma marca em cada linha alterada.")

## O básico
{: #the-basics}

Um arquivo abre em um pequeno editor: Ctrl-S salva, Ctrl-Z e Ctrl-Y desfazem e refazem, Ctrl-F busca, Alt-Z quebra
linhas longas. Shift com as setas, arrastar ou um clique duplo seleciona, com Ctrl por palavras, e Ctrl-A seleciona
tudo; Ctrl-C copia, Ctrl-X recorta e digitar substitui. Segure o último de dois ou três cliques e arraste, e a seleção
segue por palavras ou linhas.

Quando outro programa muda o arquivo, ele é lido de novo; se você tinha digitado algo, é avisado, e salvar pergunta
antes.

Se você pressionar Escape com algo não salvo, o ttb avisa e fica; Escape de novo descarta. Tudo o que vem abaixo também
está em Buscar em tudo pelo nome, e o mais usado em um clique direito.

## Mover-se
{: #get-around}

A barra de status diz em que função ou tipo você está, e a linha e a coluna; um clique ali pede outra. *Ir para o arquivo…* também aceita `name:12` e `name:12:5`. Ctrl-G vai
para uma linha ou `line:column`, Ctrl-T para uma função, um tipo ou um título pelo nome (encontrado pela aparência das
linhas, não por um servidor de linguagem; o lugar aparece enquanto você escolhe), Ctrl-] para o parêntese
correspondente. F3 e Shift-F3 encontram o próximo e o anterior.

Na janela, Ctrl-+, Ctrl-\- e Ctrl-0 mudam só o texto do editor enquanto o cursor está nele, e Ctrl com a roda, o que
está sob o ponteiro, de 50 a 300 %. Isso fica guardado em `editor_zoom`.

## Mudar o texto
{: #change-text}

Ctrl-R substitui o próximo, todos ou o que está na seleção. Ctrl-/ comenta linhas, Alt-Up e Alt-Down as movem,
Alt-Shift-Down as duplica, Ctrl-K as exclui, Tab e Shift-Tab mudam o recuo. Juntar, ordenar, maiúsculas e minúsculas e
remover espaços no fim das linhas estão em *Buscar em tudo*.

Ctrl-D seleciona a palavra, depois a próxima igual a cada toque; Ctrl-Alt-Up e Ctrl-Alt-Down acrescentam um cursor acima
ou abaixo. Digitar, apagar e colar acontecem em todos. Escape deixa um só.

## Ver o que você mudou
{: #see-what-you-changed}

Uma marca ao lado do número é verde para linhas novas, azul para alteradas e vermelha onde linhas sumiram, em comparação
com o que está preparado no git. F7 e Shift-F7 vão de uma à outra. Um clique em uma marca mostra o que havia ali e pode
trazê-lo de volta.

As funções e classes que contêm a primeira linha ficam no topo, no máximo três; um clique em uma delas vai até ela.
*Funções e classes ficam no topo do arquivo* nas configurações desliga isso.

A barra na borda direita mostra em que parte do arquivo você está, e tem marcas: o que a busca achou no meio, as mudanças
à esquerda e os problemas à direita. Em um terminal são sinais: `━` achado, `▎` novo ou mudado, `▔` removido, `!` e `✗`
um problema. Um clique vai até a marca ou até aquele lugar. Ctrl-F sem nada escrito tira as marcas da busca.

## Dois arquivos lado a lado
{: #two-files-side-by-side}

Ctrl-\ mostra o mesmo arquivo duas vezes, lado a lado; abra outro arquivo e cada metade tem o seu. F6, Shift-F6 ou um clique vai
para a outra metade, a roda rola a que está sob o ponteiro, Escape fecha a metade em que você está e deixa o arquivo
dela aberto.

## Servidores de linguagem
{: #language-servers}

São um [módulo](settings.md#modules) que vem desligado: alguns usam muita memória. Ligue *Servidores de linguagem* nas
configurações, em *Módulos*. Cores, busca, Ctrl-T e as marcas de mudanças não precisam deles.

Quando o servidor de uma linguagem está instalado, ele então inicia com o primeiro arquivo dela e termina um minuto depois que
o último é fechado. O que está errado é sublinhado, contado na barra de status, onde um clique mostra a lista, e dito ao lado da
contagem quando o cursor está ali; *Problemas* (F8 no editor) lista tudo isso para todos os arquivos abertos. Nomes são oferecidos enquanto você
digita e com Ctrl-Space: as setas para cima e para baixo escolhem, Tab ou Enter aceita, Escape dispensa. Uma chamada
mostra seus argumentos. F12 ou Ctrl-clique vai para onde algo é definido, Shift-F12 lista onde é usado, F1 diz o que é,
F2 renomeia no projeto inteiro, Ctrl-. (ou Alt-.) oferece correções, Shift-Alt-F formata o arquivo. Alt-Left volta para
onde você estava e Alt-Right avança de novo. *Ir para o nome no projeto…* está em *Buscar em tudo*. Isso vale para
arquivos deste computador. O ttb procura estes servidores:

| Arquivos | Servidor |
|---|---|
| Rust | `rust-analyzer` |
| TypeScript, JavaScript | `typescript-language-server`, ou `tsc` a partir do TypeScript 7 |
| Python | `pyright-langserver`, ou `pylsp` |
| Go | `gopls` |
| C, C++ | `clangd` |
| Blood | `blood` |

Enquanto o módulo está ligado, as configurações têm uma página *Servidores de linguagem*. Ela diz, para cada linguagem,
qual é o servidor, se ele roda e quanta memória usa com tudo o que iniciou, e tem um interruptor. Escolha uma linguagem
para usar outro servidor, um comando seu ou configurações, que são enviadas ao servidor como estão, e para reiniciá-lo,
pará-lo ou ler o registro dele. *Adicionar servidor…* é para uma linguagem que não está na lista: um nome, as extensões
dos arquivos e o comando. Tudo isso está também no [arquivo de configurações](all-settings.md#language-servers). Um comando
só vem dali, nunca dos arquivos de um projeto.

*Versão* é a do servidor no seu `PATH`, ou uma exata que fica até você mudar. O ttb só baixa uma quando você aperta
*Instalar*, e só procura versões novas quando você aperta *Procurar a mais nova*. `rust-analyzer` e `clangd` vêm das versões
publicadas pelos autores no GitHub, `pyright` e `typescript-language-server` com o `npm`, e `gopls` com o `go`, que precisam
estar instalados para isso. Elas ficam em `~/.local/state/ttb/language-servers`; *Remover* apaga uma que não é usada.

Se nada acontece, olhe a barra de status: *No language server for …* quer dizer que o programa não está no
`PATH` com que o ttb foi iniciado. Instale-o e abra o arquivo de novo. *Problemas* conta só o que está errado em
arquivos abertos.

## Codificação e fins de linha
{: #encoding-and-line-ends}

UTF-8 com ou sem BOM, UTF-16, GB18030 (e com ele GBK e GB2312) e Windows-1252 são lidos e gravados como eram, e os fins
de linha também; *Codificação…* e *Fins de linha: LF ou CRLF* os mudam. Um `.editorconfig` define o recuo, os espaços no
fim das linhas e o último fim de linha. *Salvar como…* (Alt-S) pergunta antes de gravar por cima de um arquivo.

## Passar para um agente
{: #hand-it-to-an-agent}

O botão direito tem as mais usadas destas ações, *Mostrar em Arquivos* e *Passar ao agente*, que digita `@file#L3-9`
para o agente da aba.
