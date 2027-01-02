# Todas as configurações
{: #all-settings}

As chaves de `config.json`, nas páginas em que [as configurações](settings.md) as têm. O resto da linha diz o que mais
ela pode ser.

## Aparência
{: #appearance}

| Chave | Padrão | |
|---|---|---|
| `theme_preset` | `"dark"` | um tema embutido, ou o nome do seu |
| `theme_follow_system` | `false` | na janela; usa `theme_preset_light` e `theme_preset_dark` |
| `full_colors` | `true` | as 240 cores além das dezesseis também vêm do tema, e outros terminais em que o ttb roda recebem cor de 24 bits; `false` para as de costume, e 256 lá |
| `terminal_colors` | | para terminais em que o ttb roda, pelo nome: `{"Apple_Terminal": "limited"}` ou `"full"`; *Cores neste terminal…* define isso |
| `theme_legible_palette` | `true` | deixa mais claro o texto de programas próximo demais do que está atrás dele |
| `ansi_colors` | | cores avulsas por cima das do tema: `{"color1": "#ff5555"}`, de `color0` a `color15` |
| `font_family`, `font_size` | automático, `15` | a fonte da janela; Ctrl-+ e Ctrl-\- mudam o tamanho até Ctrl-0 ou até a janela fechar |
| `font_family_bold`, `font_family_italic` | as da própria família | |
| `font_fallbacks` | `[]` | fontes a tentar, em ordem, para caracteres que a primeira não tem; depois delas, qualquer fonte instalada que tenha o caractere. Os emoji são coloridos com a fonte que seu sistema usa para eles, como Noto Color Emoji, ou uma citada aqui |
| `line_height` | a da própria fonte | vezes o tamanho da fonte, de 0.5 a 4 |
| `font_ligatures` | `false` | desenha `->` ou `!=` como um só sinal, com uma fonte que os tenha |
| `font_thicken` | `false` | traços mais grossos, sobretudo para texto claro |
| `font_features` | | recursos OpenType pelas quatro letras, como `{"zero": 1, "ss01": true}`; citar qualquer um liga as ligaduras, a menos que `calt`, `liga` e `clig` sejam citados com `0` |
| `gui_language` | `"en"` | também `zh-CN`, `ja-JP`, `ru-RU` e `pt-BR`; algumas mensagens mais longas e a linha de comando continuam em inglês |
| `ui_style` | `"graphical"` | como a janela mostra o que está em volta dos terminais: `graphical` pinta com letras da fonte da interface, ou `cells`, como em um terminal |
| `terminal_frame` | `true` | na janela: terminais e arquivos ficam sobre uma folha de cantos arredondados; desligado, vão até o que está ao lado |
| `ui_font_family`, `ui_font_size` | a fonte de interface do seu sistema, um pouco menor que a dos terminais | a fonte de tudo em volta dos terminais; o tamanho, de 12 a 24. Arquivos abertos mantêm `font_family`. Linhas, botões e espaços crescem com o tamanho |
| `startup_mode` | `"normal"` | ou `maximized`, `fullscreen` |
| `remember_window_size` | `true` | |
| `window_opacity` | | de 0.2 a 1; o tema decide quando não está definida |
| `window_backdrop` | `"auto"` | O que aparece através de uma janela que não é opaca, no Windows e no macOS: `off` para só o que está atrás dela; fora isso, o macOS desfoca o fundo, e o Windows tem `mica`, `mica-alt`, `acrylic` e `blur` |

## Terminal
{: #terminal}

| Chave | Padrão | |
|---|---|---|
| `cursor_style` | `"block"` | ou `bar`, `underline` |
| `prompt_cursor_style` | `"follow"` | o cursor no prompt do shell: `block`, `bar`, `underline`, ou igual ao resto |
| `cursor_blink` | `true` | a menos que o programa no painel diga o contrário |
| `prompt_editor` | `true` | sugestões e cores no prompt |
| `tab_completion`, `history_search` | `true` | os menus de Tab e Ctrl-R |
| `per_pane_history` | `false` | bash, zsh e fish: cada novo painel começa com uma cópia do seu histórico, e o que há de novo nele volta quando o painel fecha |
| `copy_on_select` | `false` | |
| `smart_select` | `true` | um clique duplo pega um endereço inteiro, um caminho, ou o que está entre dois parênteses ou aspas |
| `word_separators` | parênteses, aspas, espaço, tab, e `,` `:` `\|` `│` | onde uma palavra termina com `smart_select` desligado |
| `copy_join_wrapped` | `false` | copiar do Claude Code junta linhas que ele quebrou na borda |
| `clipboard_trim_trailing_spaces` | `false` | ao copiar |
| `program_clipboard` | `true` | programas nesta máquina podem pôr texto (OSC 52) e imagens (OSC 5522) na área de transferência; para outra máquina, veja [lá](remote-files.md#copying-from-there) |
| `smooth_scroll` | `true` | na janela: um giro da roda se distribui por alguns instantes |
| `mouse_scroll_multiplier` | `1` | |
| `mouse_reporting` | `true` | desligado: os programas em um painel não recebem cliques nem a roda |
| `mouse_hide_while_typing` | `true` | na janela |
| `mouse_zoom_modifier` | `"none"` | a tecla que faz a roda mudar o tamanho da fonte: `ctrl`, `alt`, ou `platform` (Ctrl) |
| `link_url` | `true` | Ctrl-clique abre links |
| `link_file_open` | `"internal"` | com que Ctrl-clique abre um arquivo: `internal`, `system` ou `command` |
| `link_file_command` | | para `command`, como `code --goto {path}:{line}:{column}`; o que precisa de uma linha que o link não tinha é omitido |
| `scrollback_limit` | `10000` | linhas, para novos painéis |
| `install_cli_on_path` | `true` | programas em um painel encontram o `ttb` pelo nome; ele fica no fim do `PATH`, então um que você instalou vem antes |
| `macos_option_as_alt` | `false` | Option é Alt para programas em um Mac, em vez de digitar sinais |

O que começa em um painel novo só está no arquivo:

| Chave | Padrão | |
|---|---|---|
| `shell` | seu shell de login | `{"program": "fish", "args": ["-l"]}`; com `args`, inicia exatamente como está escrito, sem a integração com o shell |
| `working_directory` | `{"strategy": "inherit"}` | onde uma nova aba começa: `inherit`, `home`, ou `custom` com um `path` |
| `env` | `{}` | ambiente adicional para todos os painéis |
| `custom_shells` | `[]` | mais shells para *Buscar em tudo*: `[{"name": "Nix", "command": "nix develop"}]`; os de `/etc/shells` já estão lá |

## Abas e painéis
{: #tabs-and-panes}

| Chave | Padrão | |
|---|---|---|
| `tab_bar_position` | `"left"` | `top` põe as abas em uma faixa no topo, sem a barra lateral |
| `new_tab_position` | `"after-current"` | ou `end` |
| `new_tab_group_folder` | `true` | uma aba aberta a partir de outra que está em um grupo começa na pasta da última aba desse grupo, seja qual for o `working_directory` |
| `sidebar_auto_grouping` | `true` | desligado: as abas que não estão em um grupo fixado formam uma só lista |
| `tab_group_activation` | `"recent"` | a aba que um grupo mostra então: a última usada, ou `first` |
| `restore_session` | `true` | traz as abas de volta quando o servidor inicia |
| `restore_programs` | `true` | inicia de novo os programas que dizem como ([Program Resume Protocol](overview.md#programs-that-come-back)); para o root, só com `true` escrito no arquivo |
| `confirm_close` | `"when-busy"` | ou `never`, `always` |
| `dim_inactive_panes` | `false` | |
| `focus_follows_mouse` | `false` | na janela |
| `sidebar_collapsed`, `sidebar_columns` | `false`, `26` | |
| `right_panel_width`, `right_panel_visible`, `right_panel_tab` | `44`, `false`, `"info"` | o painel lateral como foi deixado; a página é `info`, `files`, `search`, `changes` ou `github` |
| `files_show_hidden` | `false` | arquivos cujos nomes começam com ponto, em Arquivos e Busca |
| `files_follow_open` | `true` | Arquivos abre as pastas acima do arquivo da frente e o mostra |
| `files_drag_downloads` | `false` | arquivos de outra máquina são baixados assim que são arrastados, para que outros programas possam recebê-los |
| `files_join_folders` | `true` | pastas com uma única pasta dividem a linha com ela, como `src/checkout` |
| `files_sticky_folders` | `true` | as pastas que contêm a primeira linha ficam no topo de *Arquivos* ao rolar, no máximo cinco |

## Agentes
{: #agents}

| Chave | Padrão | |
|---|---|---|
| `sidebar_agents_switch` | `true` | o seletor Terminal / Agentes abaixo da barra lateral |
| `sidebar_group_colors` | `true` | a cor do `◆` dos grupos fixados; as cores ficam guardadas enquanto está desligado |
| `sidebar_group_mark` | `"square"` | ou `bar`, `fill`, `underline`: como a cor de um grupo fixado aparece na linha do nome. Em um terminal sem cores de 24 bits, `fill` é o quadrado |
| `open_in_inbox` | `false` | começa pela caixa de entrada dos agentes |
| `restore_agent_sessions` | `true` | retoma os agentes depois de um reinício |
| `agent_launch` | | o comando que inicia um agente, como `{"claude": "claude --model opus"}`. **Usar argumentos de início atuais como padrão**, no menu de um painel, o copia do agente que roda ali |
| `agent_commands` | `{}` | seus próprios nomes para agentes: `{"cc": "claude"}` |
| `hidden_agent_sessions` | `[]` | IDs das sessões tiradas da lista |

## Editor
{: #editor}

| Chave | Padrão | |
|---|---|---|
| `document_layout`, `document_ratio` | `"dock"`, `0.5` | arquivos ao lado do terminal, ou `fill`; a parte da largura, de 0.2 a 0.8 |
| `editor_zoom` | `100` | tamanho do texto do editor em porcentagem do texto do terminal, de 50 a 300, na janela |
| `editor_soft_wrap` | `false` | quebra linhas longas no editor; Alt-Z alterna |
| `editor_markdown_preview` | `false` | abre Markdown formatado |
| `editor_previews` | `true` | um clique na árvore ou na busca só mostra o arquivo: o próximo toma o lugar dele, até que dois cliques, uma mudança ou *Manter aberto* o mantenham |
| `editor_git_gutter` | `true` | marca linhas que diferem do git |
| `editor_sticky_names` | `true` | as funções e classes que contêm a primeira linha ficam no topo do arquivo, no máximo três |
| `editor_neovim` | `false` | edita arquivos com o Neovim instalado aqui, 0.10 ou mais novo, com os modos dele e a sua configuração; veja [Neovim](neovim.md) |
| `diff_view` | `"split"` | ou `ribbons`, `unified` |
| `scm_tree_view` | `false` | arquivos alterados sob suas pastas |
| `scm_graph_expanded` | `false` | o histórico abaixo das alterações |

## Notificações
{: #notifications}

| Chave | Padrão | |
|---|---|---|
| `bell` | `"visual"` | ou `none`, `audible`, `both` |
| `notify_on_command_finish` | `"unfocused"` | ou `never`, `always` |
| `notify_threshold_secs` | `10` | comandos mais curtos não avisam |
| `show_tray_icon` | `true` | um ícone que diz quando um agente precisa de você, também depois que a última janela foi fechada |

## Máquinas remotas
{: #remote-machines}

| Chave | Padrão | |
|---|---|---|
| `verify_host_keys` | `true` | desligado: o `ssh` aceita qualquer chave que uma máquina mostre |
| `ssh_warn_on_close` | `false` | pergunta antes de fechar um painel que está em `ssh` |
| `ssh_loopback_forward` | `true` | encaminha portas de espaços de trabalho remotos |
| `remote_images` | `false` | programas atrás de `ssh` e em espaços de trabalho remotos também podem [mostrar imagens](agents.md#pictures-an-agent-shows); vale a partir do próximo início do programa |

## Atalhos
{: #shortcuts}

| Chave | Padrão | |
|---|---|---|
| `keybinding_preset` | `"default"` | `tmux` faz de Ctrl-B um prefixo na janela |
| `prefix` | `"ctrl-b"` | o prefixo, Ctrl e uma letra; também em um terminal |
| `tab_group_shortcuts` | `false` | Alt-1 a 9 contam dentro do grupo da frente, Alt-Shift-1 a 9 vão para um grupo; os números aparecem enquanto Alt está pressionado |
| `keybindings` | | veja [Teclas](keys.md#in-the-file) |

## Atualizações
{: #updates}

| Configuração | |
|---|---|
| `check_for_updates` | com `false`, nunca procura por conta própria |
| `auto_download_updates` | com `false`, só avisa, para conexões limitadas |
| `update_channel` | `stable`, ou `nightly` para builds do código mais recente, quando houver. Elas não são testadas como uma versão publicada |
| `http_proxy` | como `http://127.0.0.1:7890` ou `socks5://127.0.0.1:1080`, para atualizações e a página GitHub. Sem ele, vale o proxy definido no macOS ou no Windows, depois `HTTPS_PROXY` e `ALL_PROXY`. Os programas nos painéis seguem o próprio ambiente |

## Módulos
{: #modules}

| Chave | Padrão | |
|---|---|---|
| `module_github` | `true` | a aba [GitHub](github.md) no painel lateral |
| `module_worktrees` | `false` | a página [Worktrees](worktrees.md#the-page-of-all-worktrees) no painel |
| `worktrees_hint` | | `false` nunca oferece esse módulo; o ttb anota aqui quantas worktrees um repositório tinha em *Agora não* |
| `module_tailscale` | `false` | [celulares](phone.md#with-tailscale) e [máquinas](remote.md#machines-in-your-tailscale-network) na sua rede Tailscale |
| `module_lsp` | `false` | [servidores de linguagem](editor.md#language-servers) para arquivos no editor. O nome antigo, `editor_lsp`, vale enquanto este não está lá |

## Servidores de linguagem
{: #language-servers}

`language_servers` tem uma entrada para cada linguagem que não é como de costume, com o nome `rust`, `typescript`, `python`, `go`, `cpp`, `blood`:

```json
{
  "module_lsp": true,
  "language_servers": {
    "rust": { "settings": { "cargo": { "features": "all" } } },
    "python": { "server": "pylsp" },
    "go": { "on": false },
    "zig": { "command": "zls", "files": ["zig", "zon"] }
  }
}
```

| Chave | Padrão | |
|---|---|---|
| `server` | `""` | qual deles, onde há vários; sem isso, o primeiro instalado |
| `version` | `"installed"` | a do seu `PATH`, ou uma versão exata como `2026-12-21`, que [a página](editor.md#language-servers) instala |
| `command` | `""` | um comando com argumentos em vez do usual; nenhum shell o lê |
| `settings` | `{}` | enviadas ao servidor quando ele inicia e quando as pede |
| `on` | `true` | `false` deixa esta linguagem sem servidor |

Qualquer outro nome é um servidor seu. Ele precisa de `command` e de `files`, as extensões dos seus arquivos, e vem antes
dos que o ttb conhece.

## Variáveis
{: #variables}

| | |
|---|---|
| `TTB_CONFIG_DIR` | outra pasta para as configurações |
| `TTB_SOCKET` | outro servidor; o estado salvo dele fica ao lado do socket |
| `TTB_UPDATE_URL` | outro lugar para as versões, organizado como a API do GitHub |
| `TTB_STATE` | outra pasta para o layout e as telas salvas |
