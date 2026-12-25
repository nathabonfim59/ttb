# Neovim

*Edit files with your Neovim* in Settings, Editor (`editor_neovim`) puts your own Neovim where the editor's text is,
with your `init.lua`, plugins and keys, in the terminal and in the window. It needs Neovim 0.10 or newer on the computer
that shows ttb. It is looked for in `PATH`, then where package managers put it: Homebrew, MacPorts, Nix, Snap, `bob` and
`~/.local/bin`; on Windows `Program Files\Neovim`, `AppData\Local\Programs\Neovim`, Scoop and Chocolatey.

![Neovim in the window with two files side by side, three lines selected in one of them.](assets/manual/neovim-light.webp "Your own Neovim where the editor is, here with two files side by side.")

## Switch it on

1. Check the version: `nvim --version` has to say 0.10 or newer.
2. Open the settings, go to *Editor* and switch on *Edit files with your Neovim*.
3. Open a file from the panel. It is in Neovim now.

To have the editor of ttb back, switch it off again. Your files are the same in both.

## What is the same and what isn't

- **Files:** the names at the top stay, and `●` marks unsaved ones. A file opened from anywhere in ttb opens there at
  its line; `:e` adds a name and `:q`, `:wq` and `:bd` take one away. `:qa` closes all. `:q` won't lose unsaved text;
  `:q!` does.
- **Keys:** all of them are Neovim's, except the shortcuts of the window (*Shortcuts* in the settings shows and changes
  them) and Ctrl-B in the terminal: press it twice for Neovim's own. Ctrl-S saves unless you gave it a meaning. In the
  window it can tell keys apart that a terminal can't, such as Ctrl-I and Tab.
- **The rest of ttb** works on its text: Go to Line, Replace, comments, sorting and the other actions in Search
  Everywhere, giving a selection to an agent. `u` undoes them.
- **Clipboard:** `"+` and `"*` are the clipboard of the window. Neovim uses it for everything with
  `vim.o.clipboard = "unnamedplus"`.
- **Files on other machines** are read and saved by ttb, so they need no Neovim there. Language servers and other
  programs that Neovim starts don't see them.
- **Language servers** are those that you set up in Neovim. ttb starts none for it.
- **Unsaved text:** if Neovim ends by itself, what you typed is in ttb's own editor, unsaved; *Start Neovim Again* is in
  Search Everywhere. If ttb is closed or killed, Neovim's swap file has it, and opening the file asks whether to recover
  it. For files on other machines there is no swap file.
- **Not in Neovim:** pictures, bytes, changes and previews are shown by ttb as before. Several cursors and *Two halves*
  belong to our editor; Ctrl-\ there is Neovim's, which has windows of its own (`:vsplit`).

## When it doesn't start

ttb says why in the status line and opens the file in its own editor. The usual reasons are a Neovim older than 0.10, or
one that isn't where ttb looks: then put a link to it in `~/.local/bin`. If a plugin is the reason, `nvim --clean` in a
shell tells you whether Neovim itself works.
