# Configurações
{: #settings}

*Configurações…* (Ctrl-, na janela, Ctrl-B `s` em um terminal) muda a maior parte delas. Na janela, elas ficam em páginas à
esquerda: um clique ou Tab e Shift-Tab vai para outra, e digitar busca em todas. Configurações que andam juntas ficam em um
mesmo cartão. Onde há duas ou três opções, pressione a que você quer, ou Enter para a próxima; onde há mais, Enter abre uma
lista e Esc volta. Elas são guardadas em `~/.config/ttb/config.json`; toda chave é opcional, e as edições valem na hora.

Um ponto marca o que você alterou. *Mostrar só o que foi alterado* esconde o resto, e Ctrl-E em uma linha a redefine. Digitar
encontra configurações pelo que fazem ou pela chave, e também atalhos de teclado. *Fonte* lista as fontes desta máquina que
servem para um terminal; *Outro nome…* aceita qualquer outra.

![As configurações: páginas à esquerda, e a página Aparência com tema, idioma e fonte.](../assets/manual/settings-light.webp "Ctrl-, abre as configurações.")

![As configurações com a palavra font digitada: tudo o que tem a ver com fontes, também atalhos de teclado.](../assets/manual/settings-typed-light.webp "Digitar busca em todas as páginas.")

| Chave | Padrão | |
|---|---|---|
| `theme_preset` | `"dark"` | um tema embutido, ou o nome do seu |
| `font_family`, `font_size` | automático, `15` | a fonte da janela; Ctrl-+ e Ctrl-\- mudam o tamanho até Ctrl-0 ou até a janela fechar |
| `cursor_style` | `"block"` | ou `bar`, `underline` |
| `gui_language` | `"en"` | também `zh-CN`, `ja-JP`, `ru-RU` e `pt-BR`; algumas mensagens mais longas e a linha de comando continuam em inglês |
| `theme_follow_system` | `false` | na janela; usa `theme_preset_light` e `theme_preset_dark` |
| `show_tray_icon` | `true` | um ícone que diz quando um agente precisa de você, também depois que a última janela foi fechada |
| `ansi_colors` | | cores avulsas por cima das do tema: `{"color1": "#ff5555"}`, de `color0` a `color15` |
| `prompt_cursor_style` | `"follow"` | o cursor no prompt do shell: `block`, `bar`, `underline`, ou igual ao resto |
| `shell` | seu shell de login | `{"program": "fish", "args": ["-l"]}`; com `args`, inicia exatamente como está escrito, sem a integração com o shell |
| `working_directory` | `{"strategy": "inherit"}` | onde uma nova aba começa: `inherit`, `home`, ou `custom` com um `path` |
| `env` | `{}` | ambiente adicional para todos os painéis |
| `focus_follows_mouse` | `false` | na janela |
| `mouse_reporting` | `true` | desligado: os programas em um painel não recebem cliques nem a roda |
| `mouse_hide_while_typing` | `true` | na janela |
| `mouse_zoom_modifier` | `"none"` | a tecla que faz a roda mudar o tamanho da fonte: `ctrl`, `alt`, ou `platform` (Ctrl) |
| `smart_select` | `true` | um clique duplo pega um endereço inteiro, um caminho, ou o que está entre dois parênteses ou aspas |
| `word_separators` | parênteses, aspas, espaço, tab, e `,` `:` `\|` `│` | onde uma palavra termina com `smart_select` desligado |
| `clipboard_trim_trailing_spaces` | `false` | ao copiar |
| `theme_legible_palette` | `true` | ajusta cores vivas que sumiriam no fundo |
| `startup_mode` | `"normal"` | ou `maximized`, `fullscreen` |
| `remember_window_size` | `true` | |
| `ssh_warn_on_close` | `false` | pergunta antes de fechar um painel que está em `ssh` |
| `agent_commands` | `{}` | seus próprios nomes para agentes: `{"cc": "claude"}` |
| `cursor_blink` | `true` | a menos que o programa no painel diga o contrário |
| `font_ligatures` | `false` | desenha `->` ou `!=` como um só sinal, com uma fonte que os tenha |
| `font_thicken` | `false` | traços mais grossos, sobretudo para texto claro |
| `font_features` | | recursos OpenType pelas quatro letras, como `{"zero": 1, "ss01": true}`; citar qualquer um liga as ligaduras, a menos que `calt`, `liga` e `clig` sejam citados com `0` |
| `ui_style` | `"graphical"` | como a janela mostra o que está em volta dos terminais: `graphical` pinta com letras da fonte da interface, ou `cells`, como em um terminal |
| `terminal_frame` | `true` | na janela: terminais e arquivos ficam sobre uma folha de cantos arredondados; desligado, vão até o que está ao lado |
| `ui_font_family`, `ui_font_size` | a fonte de interface do seu sistema, um pouco menor que a dos terminais | a fonte de tudo em volta dos terminais; o tamanho, de 12 a 24. Arquivos abertos mantêm `font_family`. Linhas, botões e espaços crescem com o tamanho |
| `font_family_bold`, `font_family_italic` | as da própria família | |
| `font_fallbacks` | `[]` | fontes a tentar, em ordem, para caracteres que a primeira não tem; depois delas, qualquer fonte instalada que tenha o caractere. Os emoji são coloridos com a fonte que seu sistema usa para eles, como Noto Color Emoji, ou uma citada aqui |
| `line_height` | a da própria fonte | vezes o tamanho da fonte, de 0.5 a 4 |
| `window_opacity` | | de 0.2 a 1; o tema decide quando não está definida |
| `bell` | `"visual"` | ou `none`, `audible`, `both` |
| `dim_inactive_panes` | `false` | |
| `sidebar_auto_grouping` | `true` | desligado: as abas que não estão em um grupo fixado formam uma só lista |
| `sidebar_agents_switch` | `true` | o seletor Terminal / Agentes abaixo da barra lateral |
| `tab_bar_position` | `"left"` | `top` põe as abas em uma faixa no topo, sem a barra lateral |
| `sidebar_collapsed`, `sidebar_columns` | `false`, `26` | |
| `right_panel_width`, `right_panel_visible`, `right_panel_tab` | `44`, `false`, `"info"` | o painel lateral como foi deixado; a página é `info`, `files`, `search`, `changes` ou `github` |
| `new_tab_position` | `"after-current"` | ou `end` |
| `diff_view` | `"split"` | ou `unified` |
| `document_layout`, `document_ratio` | `"dock"`, `0.5` | arquivos ao lado do terminal, ou `fill`; a parte da largura, de 0.2 a 0.8 |
| `files_show_hidden` | `false` | arquivos cujos nomes começam com ponto, em Arquivos e Busca |
| `scm_tree_view` | `false` | arquivos alterados sob suas pastas |
| `scm_graph_expanded` | `false` | o histórico abaixo das alterações |
| `copy_join_wrapped` | `false` | copiar do Claude Code junta linhas que ele quebrou na borda |
| `custom_shells` | `[]` | mais shells para *Buscar em tudo*: `[{"name": "Nix", "command": "nix develop"}]`; os de `/etc/shells` já estão lá |
| `hidden_agent_sessions` | `[]` | IDs das sessões tiradas da lista |
| `restore_session` | `true` | traz as abas de volta quando o servidor inicia |
| `editor_lsp` | `true` | inicia os servidores de linguagem instalados para arquivos no editor |
| `editor_neovim` | `false` | edita arquivos com o Neovim instalado aqui, 0.10 ou mais novo, com os modos dele e a sua configuração; veja [Neovim](using.md#neovim) |
| `editor_zoom` | `100` | tamanho do texto do editor em porcentagem do texto do terminal, de 50 a 300, na janela |
| `editor_git_gutter` | `true` | marca linhas que diferem do git |
| `install_cli_on_path` | `true` | programas em um painel encontram o `ttb` pelo nome; ele fica no fim do `PATH`, então um que você instalou vem antes |
| `editor_soft_wrap` | `false` | quebra linhas longas no editor; Alt-Z alterna |
| `editor_markdown_preview` | `false` | abre Markdown formatado |
| `confirm_close` | `"when-busy"` | ou `never`, `always` |
| `copy_on_select` | `false` | |
| `window_backdrop` | `"auto"` | O que aparece através de uma janela que não é opaca, no Windows e no macOS: `off` para só o que está atrás dela; fora isso, o macOS desfoca o fundo, e o Windows tem `mica`, `mica-alt`, `acrylic` e `blur` |
| `macos_option_as_alt` | `false` | Option é Alt para programas em um Mac, em vez de digitar sinais |
| `program_clipboard` | `false` | programas nesta máquina podem pôr texto (OSC 52) e imagens (OSC 5522) na área de transferência; para outra máquina, veja [lá](remote.md#copying-from-there) |
| `mouse_scroll_multiplier` | `1` | |
| `smooth_scroll` | `true` | na janela: um giro da roda se distribui por alguns instantes |
| `prompt_editor` | `true` | sugestões e cores no prompt |
| `per_pane_history` | `false` | bash, zsh e fish: cada novo painel começa com uma cópia do seu histórico, e o que há de novo nele volta quando o painel fecha |
| `tab_completion`, `history_search` | `true` | os menus de Tab e Ctrl-R |
| `link_url` | `true` | Ctrl-clique abre links |
| `link_file_open` | `"internal"` | com que Ctrl-clique abre um arquivo: `internal`, `system` ou `command` |
| `link_file_command` | | para `command`, como `code --goto {path}:{line}:{column}`; o que precisa de uma linha que o link não tinha é omitido |
| `verify_host_keys` | `true` | desligado: o `ssh` aceita qualquer chave que uma máquina mostre |
| `ssh_loopback_forward` | `true` | encaminha portas de espaços de trabalho remotos |
| `scrollback_limit` | `10000` | linhas, para novos painéis |
| `notify_on_command_finish` | `"unfocused"` | ou `never`, `always` |
| `notify_threshold_secs` | `10` | comandos mais curtos não avisam |
| `open_in_inbox` | `false` | começa pela caixa de entrada dos agentes |
| `restore_agent_sessions` | `true` | retoma os agentes depois de um reinício |
| `keybinding_preset` | `"default"` | `tmux` faz de Ctrl-B um prefixo na janela |
| `prefix` | `"ctrl-b"` | o prefixo, Ctrl e uma letra; também em um terminal |
| `tab_group_shortcuts` | `false` | Alt-1 a 9 contam dentro do grupo da frente, Alt-Shift-1 a 9 vão para um grupo; os números aparecem enquanto Alt está pressionado |
| `tab_group_activation` | `"recent"` | a aba que um grupo mostra então: a última usada, ou `first` |
| `keybindings` | | veja abaixo |
| `agent_launch` | | o comando que inicia um agente, como `{"claude": "claude --model opus"}`. **Usar argumentos de início atuais como padrão**, no menu de um painel, o copia do agente que roda ali |

As teclas de uma ação na janela são uma lista, que substitui as de costume; uma lista vazia as desliga. Um texto no lugar da
lista acrescenta teclas às de costume. Teclas a pressionar uma depois da outra têm um espaço entre si:

```json
{ "keybindings": { "NewTab": ["ctrl-shift-y"], "ScmSync": "ctrl-g s", "ToggleFullscreen": [] } }
```

## Seu próprio tema
{: #your-own-theme}

Ponha um arquivo como este em `~/.config/ttb/themes/mine.yaml` e escolha-o com *Mudar tema…*:

![A lista de temas: Dark, Light, Harbor, Dracula, Nord, Gruvbox Dark e mais.](../assets/manual/themes-light.webp "Mudar tema… lista os embutidos, e os seus junto com eles.")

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
opacity: 0.95
background_image:
  path: "~/Pictures/wall.jpg"
  opacity: 0.25
```

*Editar cores do tema…* muda um tema cor por cor e grava o arquivo. Um tema embutido é copiado antes.
Um arquivo `.itermcolors` na pasta também é um tema. Arquivos que não podem ser usados ficam no fim da lista de temas, com o
motivo. Gradientes, imagens e a cor de seleção aparecem na janela, não em um terminal.

## Variáveis
{: #variables}

| | |
|---|---|
| `TTB_CONFIG_DIR` | outra pasta para as configurações |
| `TTB_SOCKET` | outro servidor; o estado salvo dele fica ao lado do socket |
| `TTB_UPDATE_URL` | outro lugar para as versões, organizado como a API do GitHub |
| `TTB_STATE` | outra pasta para o layout e as telas salvas |
