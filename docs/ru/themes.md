# Темы
{: #themes}

*Сменить тему…* в поиске *Искать везде* показывает каждую тему, пока вы идёте по списку. Enter оставляет её, Esc
возвращает прежнюю.

![Список тем: Dark, Light, Harbor, Dracula, Nord, Gruvbox Dark и другие.](../assets/manual/themes-light.webp "Сменить тему… показывает встроенные темы и ваши вместе с ними.")

Их 15: Dark, Light, Harbor, Dracula, Nord, Gruvbox Dark, One Dark Pro, One Light, Catppuccin Mocha, Catppuccin Latte,
Rosé Pine, Rosé Pine Dawn, Tokyo Night, JetBrains Dark и JetBrains Light.

## Днём светлая, ночью тёмная
{: #light-by-day-dark-by-night}

Включите *Следовать светлому и тёмному режиму системы* в настройках, *Внешний вид*, и выберите тему для каждого режима.
Когда переключается система, переключается и ttb. Пока это включено, *Сменить тему…* задаёт тему для текущего режима.

## Собственная тема
{: #your-own-theme}

Положите такой файл в `~/.config/ttb/themes/mine.yaml` и выберите его через *Сменить тему…*:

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

Это необязательно:

```yaml
background: { top: "#0d1117", bottom: "#161b22" }   # или left и right
selection: "#264f78"
opacity: 0.95
background_image:
  path: "~/Pictures/wall.jpg"
  opacity: 0.25
```

*Изменить цвета темы…* меняет тему цвет за цветом и записывает файл. Встроенная тема сначала копируется. Файл
`.itermcolors` в этой папке — тоже тема. Файлы, которые не удалось использовать, стоят в конце списка тем, с указанием
причины. Градиенты, картинки и цвет выделения видны в окне, но не в терминале.

## Только один-два цвета
{: #only-a-color-or-two}

`ansi_colors` меняет отдельные из шестнадцати цветов, какой бы ни была тема:

```json
{ "ansi_colors": { "color1": "#ff5555", "color4": "#6ea3e0" } }
```

Если яркий текст не читается на светлой теме, проверьте, включено ли *Следить за читаемостью ярких цветов*.
