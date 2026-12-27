# Все настройки
{: #all-settings}

Ключи `config.json` по тем страницам, где они стоят в [настройках](settings.md). Остальное в строке говорит, какими ещё
они могут быть.

## Внешний вид
{: #appearance}

| Ключ | По умолчанию | |
|---|---|---|
| `theme_preset` | `"dark"` | встроенная тема или имя вашей собственной |
| `theme_follow_system` | `false` | в окне; использует `theme_preset_light` и `theme_preset_dark` |
| `theme_legible_palette` | `true` | сдвигает яркие цвета, которые слились бы с фоном |
| `ansi_colors` | | отдельные цвета поверх цветов темы: `{"color1": "#ff5555"}`, от `color0` до `color15` |
| `font_family`, `font_size` | автоматически, `15` | шрифт окна; Ctrl-+ и Ctrl-\- меняют размер до Ctrl-0 или закрытия окна |
| `font_family_bold`, `font_family_italic` | из самого семейства | |
| `font_fallbacks` | `[]` | шрифты, которые пробовать по порядку для символов, которых нет в первом; после них — любой установленный шрифт с этим символом. Эмодзи цветные, шрифтом, который для них использует ваша система, например Noto Color Emoji, или указанным здесь |
| `line_height` | из шрифта | в размерах шрифта, от 0.5 до 4 |
| `font_ligatures` | `false` | рисовать `->` или `!=` одним знаком, если они есть в шрифте |
| `font_thicken` | `false` | более плотные штрихи, прежде всего для светлого текста |
| `font_features` | | возможности OpenType по их четырём буквам, например `{"zero": 1, "ss01": true}`; если указать любую, включаются лигатуры, если только `calt`, `liga` и `clig` не указаны как `0` |
| `gui_language` | `"en"` | также `zh-CN`, `ja-JP`, `ru-RU` и `pt-BR`; некоторые длинные сообщения и командная строка остаются на английском |
| `ui_style` | `"graphical"` | как окно показывает то, что вокруг терминалов: `graphical` рисует это буквами шрифта интерфейса, `cells` — ячейками, как в терминале |
| `terminal_frame` | `true` | в окне: терминалы и файлы лежат на листе со скруглёнными углами; если выключено, они доходят до того, что рядом |
| `ui_font_family`, `ui_font_size` | шрифт интерфейса вашей системы, чуть мельче, чем в терминалах | шрифт всего, что вокруг терминалов; размер от 12 до 24. У открытых файлов остаётся `font_family`. Строки, кнопки и промежутки растут вместе с размером |
| `startup_mode` | `"normal"` | или `maximized`, `fullscreen` |
| `remember_window_size` | `true` | |
| `window_opacity` | | от 0.2 до 1; если не задано, решает тема |
| `window_backdrop` | `"auto"` | что видно сквозь прозрачное окно на Windows и macOS: `off` — просто то, что за ним; иначе macOS это размывает, а у Windows есть `mica`, `mica-alt`, `acrylic` и `blur` |

## Терминал
{: #terminal}

| Ключ | По умолчанию | |
|---|---|---|
| `cursor_style` | `"block"` | или `bar`, `underline` |
| `prompt_cursor_style` | `"follow"` | курсор в строке ввода оболочки: `block`, `bar`, `underline` или как везде |
| `cursor_blink` | `true` | если программа в панели не просит иного |
| `prompt_editor` | `true` | подсказки и цвета в строке ввода |
| `tab_completion`, `history_search` | `true` | меню по Tab и Ctrl-R |
| `per_pane_history` | `false` | bash, zsh и fish: каждая новая панель начинает с копии вашей истории, а новое из неё возвращается при закрытии панели |
| `copy_on_select` | `false` | |
| `smart_select` | `true` | двойной щелчок берёт целиком адрес, путь или то, что между двумя скобками или кавычками |
| `word_separators` | скобки, кавычки, пробел, табуляция и `,` `:` `\|` `│` | где кончается слово при выключенном `smart_select` |
| `copy_join_wrapped` | `false` | при копировании из Claude Code склеиваются строки, которые он разбил по краю |
| `clipboard_trim_trailing_spaces` | `false` | при копировании |
| `program_clipboard` | `true` | программы на этой машине могут класть в буфер обмена текст (OSC 52) и картинки (OSC 5522); о другой машине см. [там](remote-files.md#copying-from-there) |
| `smooth_scroll` | `true` | в окне: поворот колеса растягивается на несколько мгновений |
| `mouse_scroll_multiplier` | `1` | |
| `mouse_reporting` | `true` | если выключено, программы в панели не получают ни щелчков, ни колеса |
| `mouse_hide_while_typing` | `true` | в окне |
| `mouse_zoom_modifier` | `"none"` | клавиша, с которой колесо меняет размер шрифта: `ctrl`, `alt` или `platform` (Ctrl) |
| `link_url` | `true` | Ctrl-щелчок открывает ссылки |
| `link_file_open` | `"internal"` | чем Ctrl-щелчок открывает файл: `internal`, `system` или `command` |
| `link_file_command` | | для `command`, например `code --goto {path}:{line}:{column}`; то, чему нужна строка, которой в ссылке не было, пропускается |
| `scrollback_limit` | `10000` | строк, для новых панелей |
| `install_cli_on_path` | `true` | программы в панели находят `ttb` по имени; он стоит в `PATH` последним, так что установленный вами будет первым |
| `macos_option_as_alt` | `false` | Option на Mac работает для программ как Alt, а не вводит знаки |

Что запускается в новой панели, задаётся только в файле:

| Ключ | По умолчанию | |
|---|---|---|
| `shell` | ваша оболочка входа | `{"program": "fish", "args": ["-l"]}`; с `args` запускается ровно так, как написано, без интеграции с оболочкой |
| `working_directory` | `{"strategy": "inherit"}` | где начинается новая вкладка: `inherit`, `home` или `custom` вместе с `path` |
| `env` | `{}` | дополнительные переменные окружения для каждой панели |
| `custom_shells` | `[]` | дополнительные оболочки для поиска «Искать везде»: `[{"name": "Nix", "command": "nix develop"}]`; те, что в `/etc/shells`, там уже есть |

## Вкладки и панели
{: #tabs-and-panes}

| Ключ | По умолчанию | |
|---|---|---|
| `tab_bar_position` | `"left"` | `top` ставит вкладки в полосу сверху, без боковой панели |
| `new_tab_position` | `"after-current"` | или `end` |
| `sidebar_auto_grouping` | `true` | если выключено, вкладки вне закреплённых групп идут одним плоским списком |
| `tab_group_activation` | `"recent"` | вкладка, которую группа тогда показывает: последняя использованная или `first` |
| `restore_session` | `true` | возвращать вкладки при запуске сервера |
| `confirm_close` | `"when-busy"` | или `never`, `always` |
| `dim_inactive_panes` | `false` | |
| `focus_follows_mouse` | `false` | в окне |
| `sidebar_collapsed`, `sidebar_columns` | `false`, `26` | |
| `right_panel_width`, `right_panel_visible`, `right_panel_tab` | `44`, `false`, `"info"` | правая панель, какой её оставили; страница — `info`, `files`, `search`, `changes` или `github` |
| `files_show_hidden` | `false` | файлы, имена которых начинаются с точки, на страницах «Файлы» и «Поиск» |
| `files_follow_open` | `true` | «Файлы» раскрывают папки над файлом, который впереди, и показывают его |
| `files_join_folders` | `true` | папки, где только одна папка, стоят в одной строке, например `src/checkout` |

## Агенты
{: #agents}

| Ключ | По умолчанию | |
|---|---|---|
| `sidebar_agents_switch` | `true` | переключатель «Терминал» / «Агенты» под боковой панелью |
| `sidebar_group_colors` | `true` | цвет `◆` закреплённых групп; пока настройка выключена, цвета сохраняются |
| `sidebar_group_mark` | `"square"` | или `bar`, `fill`, `underline`: как цвет закреплённой группы виден в строке с её именем. В терминале без 24-битного цвета `fill` — это квадрат |
| `open_in_inbox` | `false` | начинать со входящих от агентов |
| `restore_agent_sessions` | `true` | продолжать сеансы агентов после перезапуска |
| `agent_launch` | | команда, которая запускает агента, например `{"claude": "claude --model opus"}`. **Сделать текущие аргументы запуска стандартными** в меню панели берёт её у агента, который там работает |
| `agent_commands` | `{}` | ваши собственные имена для агентов: `{"cc": "claude"}` |
| `hidden_agent_sessions` | `[]` | номера сеансов, убранных из списка |

## Редактор
{: #editor}

| Ключ | По умолчанию | |
|---|---|---|
| `document_layout`, `document_ratio` | `"dock"`, `0.5` | файлы рядом с терминалом или `fill`; доля ширины, от 0.2 до 0.8 |
| `editor_zoom` | `100` | размер текста редактора в процентах от текста терминала, от 50 до 300, в окне |
| `editor_soft_wrap` | `false` | переносить длинные строки в редакторе; Alt-Z переключает |
| `editor_markdown_preview` | `false` | открывать Markdown оформленным |
| `editor_git_gutter` | `true` | отмечать строки, которые отличаются от git |
| `editor_neovim` | `false` | править файлы в установленном здесь Neovim, 0.10 или новее, с его режимами и вашей конфигурацией; см. [Neovim](neovim.md) |
| `diff_view` | `"split"` | или `unified` |
| `scm_tree_view` | `false` | изменённые файлы под своими папками |
| `scm_graph_expanded` | `false` | история под изменениями |

## Уведомления
{: #notifications}

| Ключ | По умолчанию | |
|---|---|---|
| `bell` | `"visual"` | или `none`, `audible`, `both` |
| `notify_on_command_finish` | `"unfocused"` | или `never`, `always` |
| `notify_threshold_secs` | `10` | о более коротких командах не сообщается |
| `show_tray_icon` | `true` | значок, который сообщает, что вы нужны агенту, даже после закрытия последнего окна |

## Удалённые машины
{: #remote-machines}

| Ключ | По умолчанию | |
|---|---|---|
| `verify_host_keys` | `true` | если выключено, `ssh` принимает любой ключ, который покажет машина |
| `ssh_warn_on_close` | `false` | спрашивать перед закрытием панели, которая находится в `ssh` |
| `ssh_loopback_forward` | `true` | пробрасывать порты удалённых рабочих пространств |

## Сочетания клавиш
{: #shortcuts}

| Ключ | По умолчанию | |
|---|---|---|
| `keybinding_preset` | `"default"` | `tmux` делает Ctrl-B префиксом в окне |
| `prefix` | `"ctrl-b"` | префикс, Ctrl и буква; также в терминале |
| `tab_group_shortcuts` | `false` | Alt-1…9 считают внутри текущей группы, Alt-Shift-1…9 ведут к группам; номера видны, пока удерживается Alt |
| `keybindings` | | см. [Клавиши](keys.md#in-the-file) |

## Обновления
{: #updates}

| Настройка | |
|---|---|
| `check_for_updates` | `false`: никогда не проверять самостоятельно |
| `auto_download_updates` | `false`: только сообщать, для соединений с оплатой за трафик |
| `update_channel` | `stable` или `nightly` — сборки самого свежего кода, когда они есть. Их не проверяют так, как выпуск |
| `http_proxy` | например, `http://127.0.0.1:7890` или `socks5://127.0.0.1:1080`, для обновлений и страницы GitHub. Без неё берётся прокси, заданный в macOS или Windows, затем `HTTPS_PROXY` и `ALL_PROXY`. Программы в панелях следуют своему окружению |

## Модули
{: #modules}

| Ключ | По умолчанию | |
|---|---|---|
| `module_github` | `true` | вкладка [GitHub](github.md) в правой панели |
| `module_tailscale` | `false` | [телефоны](phone.md#with-tailscale) и [машины](remote.md#machines-in-your-tailscale-network) в вашей сети Tailscale |
| `module_lsp` | `false` | [языковые серверы](editor.md#language-servers) для файлов в редакторе. Пока этого ключа нет, действует старое имя, `editor_lsp` |

## Языковые серверы
{: #language-servers}

В `language_servers` есть запись для каждого языка, у которого что-то не как обычно, под именем `rust`, `typescript`, `python`, `go`, `cpp`, `blood`:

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

| Ключ | По умолчанию | |
|---|---|---|
| `server` | `""` | какой из нескольких; без этого — первый из установленных |
| `version` | `"installed"` | та, что в `PATH`, или точная, например `2026-12-21`; её ставит [страница настроек](editor.md#language-servers) |
| `command` | `""` | команда с аргументами вместо обычной; оболочка её не читает |
| `settings` | `{}` | отправляются серверу при запуске и когда он их просит |
| `on` | `true` | `false` оставляет этот язык без сервера |

Любое другое имя — ваш собственный сервер. Ему нужны `command` и `files`, расширения его файлов, и он важнее тех, что знает
ttb.

## Переменные
{: #variables}

| | |
|---|---|
| `TTB_CONFIG_DIR` | другая папка для настроек |
| `TTB_SOCKET` | другой сервер; его сохранённое состояние лежит рядом с сокетом |
| `TTB_UPDATE_URL` | другое место для выпусков, устроенное как API GitHub |
| `TTB_STATE` | другая папка для раскладки и сохранённых экранов |
