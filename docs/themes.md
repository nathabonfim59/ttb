# Themes

*Change Theme…* in Search Everywhere shows each theme while you go through the list. Enter keeps it, Esc goes back to
the one before.

![The list of themes: Dark, Light, Harbor, Dracula, Nord, Gruvbox Dark and more.](assets/manual/themes-light.webp "Change Theme… lists the built-in ones, and yours with them.")

There are 15: Dark, Light, Harbor, Dracula, Nord, Gruvbox Dark, One Dark Pro, One Light, Catppuccin Mocha, Catppuccin
Latte, Rosé Pine, Rosé Pine Dawn, Tokyo Night, JetBrains Dark and JetBrains Light.

## Light by day, dark by night

Switch on *Follow the system's light and dark setting* in the settings, *Appearance*, and choose a theme for each. When
the desktop changes, ttb does too. While that is on, *Change Theme…* sets the one for how it is now.

## Your own theme

Put a file like this in `~/.config/ttb/themes/mine.yaml` and pick it with *Change Theme…*:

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

These are optional:

```yaml
background: { top: "#0d1117", bottom: "#161b22" }   # or left and right
selection: "#264f78"
frame: "#26282b"       # around the terminals
marked: "#43454a"      # the marked row of a list
lines: "#393b41"       # between things
# keywords, strings, comments, numbers, types, functions, properties
code: ["#cf8e6d", "#6aab73", "#7a7e85", "#2aacb8", "#a6bb77", "#6aa2d7", "#c77dbb"]
opacity: 0.95
background_image:
  path: "~/Pictures/wall.jpg"
  opacity: 0.25
```

*Edit Theme Colors…* changes a theme color by color and writes the file. It copies a built-in theme first. An
`.itermcolors` file in the folder is a theme too. Files that can't be used are at the end of the theme list, with the
reason. Gradients, pictures and the selection color show in the window, not in a terminal.

## Only a color or two

`ansi_colors` changes single ones of the sixteen colors, whatever the theme is:

```json
{ "ansi_colors": { "color1": "#ff5555", "color4": "#6ea3e0" } }
```

## The colors of programs

Programs name most colors by a number. The first sixteen are the theme's, and the other 240 are mixed from them, so that
prompts, diffs and full-screen programs fit the theme too. *Full colors* turns that off; then they are the usual ones.

*Keep colored text readable* makes text clearer that is too close to what is behind it, and keeps its hue. Lines and
blocks, and text for which a program gives both colors exactly, stay as they are.

Both are for the window. When ttb runs in another terminal, that one's own palette decides what the numbers look like, and
text isn't made clearer. It has to show 24-bit color, though. If it doesn't say so, ttb asks it once when the session
opens, and offers *Use Limited Colors* if the answer is no. That is kept for this terminal; *Colors in This Terminal…*
changes it.
