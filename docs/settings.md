# Settings

*Settings…* (Ctrl-, in the window, Ctrl-B `s` in a terminal) changes most of these. In the window they are on pages at
the left: a click or Tab and Shift-Tab goes to another, and typing searches all of them.

![The settings: pages at the left, and the page Appearance with theme, language and font.](assets/manual/settings-light.webp "Ctrl-, opens the settings.")

Settings that belong together stand on a card. Where there are two or three choices, press the one you want, or Enter
for the next; where there are more, Enter opens a list of them and Esc goes back.

A dot marks what you changed. *Show Only What Was Changed* hides the rest, and Ctrl-E on a row resets it. Typing finds
settings by what they do or by their key, and keyboard shortcuts as well. *Font* lists the fonts of this machine that
suit a terminal; *Another Name…* takes any other.

![The settings with the word font typed: all that has to do with fonts, keyboard shortcuts too.](assets/manual/settings-typed-light.webp "Typing searches all pages.")

## The pages

| Page | What is there |
|---|---|
| Appearance | [theme](themes.md), font, language, the look of the window |
| Terminal | cursor, prompt, copying, mouse, links |
| Tabs and panes | where tabs are, what closing asks, the sidebar and the panel |
| Agents | the inbox, going on after a restart, [hooks](hooks.md) |
| Editor | how files open, language servers, [Neovim](neovim.md), diffs |
| Notifications | the bell, when to tell you, the tray icon |
| Remote machines | [saved machines](remote.md#save-a-machine) with their [ports](ports.md#ports-of-a-machine), and what holds for all connections |
| Shortcuts | [keys](keys.md) |
| Updates | [when and how](update.md) |
| Modules | what not everyone uses: [GitHub](github.md), [worktrees](worktrees.md#the-page-of-all-worktrees), [Tailscale](phone.md#with-tailscale) and [language servers](editor.md#language-servers) |
| Tailscale | there while its module is on: phones and [your other machines](remote.md#machines-in-your-tailscale-network) |
| Language servers | there while its module is on: a [server](editor.md#language-servers) for each language |

## Modules

Parts that not everyone needs can be switched on and off as a whole:

- **GitHub** is on. Turned off, its page leaves the panel and issues and pull requests are no longer loaded.
- **Worktrees** are off. Turned on, the panel has a [page](worktrees.md#the-page-of-all-worktrees) with what goes on in each, their
  history, and cleaning up.
- **Tailscale** is off. Turned on, it gets a page of its own in the settings, for [a phone](phone.md#with-tailscale) and for
  [your other machines](remote.md#machines-in-your-tailscale-network). Before that, ttb doesn't look whether Tailscale is there.
- **Language servers** are off. Turned on, the editor shows errors, offers names and goes to definitions, with
  [programs](editor.md#language-servers) that you have installed, and they get a page of their own in the settings.

## The file

They are kept in `~/.config/ttb/config.json`; every key is optional, and edits apply at once.

It is JSON, and you only write down what differs:

```json
{
  "theme_preset": "nord",
  "font_family": "JetBrains Mono",
  "font_size": 14,
  "confirm_close": "always"
}
```

On Windows it is `%APPDATA%\ttb\config.json`. [All settings](all-settings.md) lists the keys. Copy the file to another
computer to have the same there; [saved machines](remote.md) are beside it in `servers.json`, without passwords.

## When a setting does nothing

- A mistake in the file, such as a missing comma, is told in the status line. Until it is gone, what was set before
  stays, and a copy of the file is kept as `config.json.corrupt`.
- A value that isn't allowed counts as the default, and a number beyond its limits as the nearest one allowed.
- `shell`, `env` and `scrollback_limit` are for new panes. Those that are open stay as they are.
- Some are only for the window: a terminal has its own font, opacity and cursor.
