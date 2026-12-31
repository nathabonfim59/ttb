# Temas
{: #themes}

*Mudar tema…* em Buscar em tudo mostra cada tema enquanto você percorre a lista. Enter fica com ele, Esc volta ao
anterior.

![A lista de temas: Dark, Light, Harbor, Dracula, Nord, Gruvbox Dark e mais.](../assets/manual/themes-light.webp "Mudar tema… lista os embutidos, e os seus junto com eles.")

São 15: Dark, Light, Harbor, Dracula, Nord, Gruvbox Dark, One Dark Pro, One Light, Catppuccin Mocha, Catppuccin Latte,
Rosé Pine, Rosé Pine Dawn, Tokyo Night, JetBrains Dark e JetBrains Light.

## Claro de dia, escuro de noite
{: #light-by-day-dark-by-night}

Ligue *Seguir o modo claro e escuro do sistema* nas configurações, *Aparência*, e escolha um tema para cada um. Quando o
ambiente muda, o ttb também muda. Enquanto isso está ligado, *Mudar tema…* define o do modo atual.

## Seu próprio tema
{: #your-own-theme}

Ponha um arquivo como este em `~/.config/ttb/themes/mine.yaml` e escolha-o com *Mudar tema…*:

```yaml
name: "Mine"
background: "#101418"
foreground: "#d8dee9"
accent: "#88c0d0"
cursor: "#88c0d0"
ansi:
  normal: ["#2e3440", "#bf616a", "#a3be8c", "#ebcb8b", "#81a1c1", "#b48ead", "#88c0d0", "#e5e9f0"]
  bright: ["#4c566a", "#d08770", "#b5d19c", "#f0d99b", "#93b3d3", "#c6a0bf", "#9ad2e2", "#eceff4"]
```

Estes são opcionais:

```yaml
background: { top: "#0d1117", bottom: "#161b22" }   # ou left e right
selection: "#264f78"
frame: "#26282b"       # em volta dos terminais
marked: "#43454a"      # a linha marcada de uma lista
lines: "#393b41"       # entre as partes
# palavras-chave, strings, comentários, números, tipos, funções, propriedades
code: ["#cf8e6d", "#6aab73", "#7a7e85", "#2aacb8", "#a6bb77", "#6aa2d7", "#c77dbb"]
opacity: 0.95
background_image:
  path: "~/Pictures/wall.jpg"
  opacity: 0.25
```

*Editar cores do tema…* muda um tema cor por cor e grava o arquivo. Um tema embutido é copiado antes. Um arquivo
`.itermcolors` na pasta também é um tema. Arquivos que não podem ser usados ficam no fim da lista de temas, com o
motivo. Gradientes, imagens e a cor de seleção aparecem na janela, não em um terminal.

## Só uma ou duas cores
{: #only-a-color-or-two}

`ansi_colors` muda algumas das dezesseis cores, seja qual for o tema:

```json
{ "ansi_colors": { "color1": "#ff5555", "color4": "#6ea3e0" } }
```

## As cores dos programas
{: #the-colors-of-programs}

Os programas indicam a maioria das cores por número. As dezesseis primeiras são do tema, e as outras 240 são misturadas a
partir delas, para que prompts, diffs e programas de tela cheia também combinem. *Cores completas* desliga isso; aí são as
de costume.

*Manter o texto colorido legível* deixa mais claro o texto próximo demais do que está atrás, sem mudar o matiz. Linhas e
blocos, e texto em que o programa dá as duas cores exatas, ficam como estão.

As duas coisas valem para a janela. Quando o ttb roda em outro terminal, é a paleta dele que decide como ficam as cores por
número, e o texto não é ajustado. Mas ele precisa mostrar cor de 24 bits. Se ele não diz isso, o ttb pergunta uma vez, ao
abrir a sessão, e oferece *Usar cores limitadas* se a resposta for não. Isso fica guardado para esse terminal; *Cores neste
terminal…* muda.
