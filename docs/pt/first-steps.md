# Primeiros passos
{: #first-steps}

Esta página vai de uma instalação nova até um espaço de trabalho que você pode deixar e retomar. As teclas são as da
janela no Linux e no Windows. No Mac, use Cmd no lugar de Ctrl-Shift, ou veja [a tabela dele](macos.md#keys).

## 1. Abra
{: #1-open-it}

Vá até um projeto e abra a janela:

```sh
cd ~/code/shop
ttb window
```

Na primeira vez, isso cria um espaço de trabalho chamado `main` com um shell nessa pasta. Sem ambiente gráfico, ou se
você gosta do seu terminal, `ttb` sozinho mostra o mesmo no terminal em que você está. Ali, todo atalho é **Ctrl-B**,
solto, e depois uma tecla.

## 2. Abas e divisões
{: #2-tabs-and-splits}

| | Na janela | Em um terminal |
|---|---|---|
| Nova aba | Ctrl-Shift-T | Ctrl-B `c` |
| Dividir à direita, ou abaixo | Ctrl-Shift-D, Ctrl-Alt-Shift-D | Ctrl-B `%`, `"` |
| Ir para o painel ao lado deste | Alt e uma seta | Ctrl-B e uma seta |
| Deixar um painel ocupar a aba, e voltar | Ctrl-Shift-Enter | Ctrl-B `z` |
| Fechar o painel | Ctrl-Shift-W | Ctrl-B `x` |

Inicie em um deles algo que continue rodando, como `npm run dev` ou `top`. Se você fechar um painel em que um programa
ainda roda, o ttb diz qual é o programa e pergunta antes.

## 3. Feche e volte
{: #3-close-it-and-come-back}

Pressione Ctrl-Shift-Q (Ctrl-B `d` em um terminal). A janela some, o seu programa não:

```sh
ttb ls            # os espaços de trabalho, com suas abas e painéis
ttb window        # de volta para onde você estava
```

Fechar a janela pela moldura faz o mesmo, mas deixa um ícone na bandeja, se o seu ambiente tiver uma. Para encerrar tudo
de verdade, use *Sair e parar o servidor…* em Buscar em tudo ou `ttb server stop`.

## 4. Encontre qualquer coisa
{: #4-find-anything}

Ctrl-Shift-P (Ctrl-B e Space) abre **Buscar em tudo**. Digite uma parte do que você quer: uma ação como *dividir*, uma
aba, a sessão de um agente ou uma máquina. Cada ação mostra suas teclas, então essa é também a maneira de aprendê-las.
[Mais sobre a busca](search.md).

## 5. Veja os arquivos
{: #5-look-at-the-files}

Ctrl-Shift-E abre [o painel lateral](panel.md) com os arquivos do projeto, Ctrl-Shift-G com o que mudou no git. Enter
abre um arquivo no editor, Ctrl-S o salva, e Escape volta ao shell.

## 6. Deixe do seu jeito
{: #6-make-it-yours}

Ctrl-, abre as [configurações](settings.md). Tema, fonte e idioma estão na primeira página, e uma mudança aparece na
hora.

## Para onde ir depois
{: #where-to-go-next}

- Você trabalha com Claude Code, Codex ou outro agente: [Agentes](agents.md), depois [status e hooks](hooks.md).
- Você trabalha em servidores: [Conectar com SSH](remote.md), depois [espaços de trabalho de lá](remote-workspaces.md).
- Você conhece o tmux: [Teclas](keys.md) tem a tabela, e *Teclas* em `tmux` faz o Ctrl-B funcionar também na janela.
- Algo está estranho: [Quando não funciona](problems.md).
