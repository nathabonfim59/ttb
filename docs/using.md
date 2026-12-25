# Using ttb

`ttb` opens the workspace in this terminal, `ttb window` in a window of its own. A server in the
background owns the shells: closing either leaves them running.

With the tray icon on, closing the window by its frame leaves the icon: it still says which agents need you, and a click
opens the window again. *Close Window (shells keep running)*, Ctrl-Shift-Q, closes both.

A **workspace** has **tabs**, a tab has one or more **panes**, and each pane is a shell.

![The window with tabs of two repositories in the sidebar and a shell at the right.](assets/manual/tabs-light.webp "Tabs stand under their repository. The dots and letters are agents, the right end of the status line says who needs you.")

## Keys

In a terminal, press **Ctrl-B**, let go, then the key. The window has shortcuts of its own; set *Keys* to
`tmux` in the settings to use Ctrl-B there too.

| | After Ctrl-B | In the window |
|---|---|---|
| Search Everywhere: every action, tab and host | `Space` | Ctrl-Shift-P |
| New tab, close pane | `c`, `x` | Ctrl-Shift-T, Ctrl-Shift-W |
| Reopen a closed tab | `T` | Alt-Shift-T |
| Next, previous tab | `n`, `p` | Ctrl-PageDown, Ctrl-PageUp |
| Recent tabs; in the window hold Ctrl to walk the list | | Ctrl-Tab, Ctrl-Shift-Tab |
| Tab 1 to 9 | `1` … `9` | Alt-1 … Alt-9 |
| Split right, down | `%`, `"` | Ctrl-Shift-D, Ctrl-Alt-Shift-D |
| Next, previous pane | `o`, `;` | Ctrl-Shift-], Ctrl-Shift-[ |
| Zoom a pane | `z` | Ctrl-Shift-Enter |
| Resize a pane | `H` `J` `K` `L`, or Ctrl and an arrow | |
| Switch workspace, also to [another machine](remote.md#workspaces-over-there); Alt-1 to Alt-9 take one by its number | `w` | Ctrl-Shift-O |
| Find in the scrollback | `/` | Ctrl-Shift-F |
| Panel: files, changes | `e`, `g` | Ctrl-Shift-E, Ctrl-Shift-G |
| Panel: info, search, GitHub | `i`, `f`, `G` | |
| Next agent that needs you | `a` | Ctrl-Shift-U |
| Agent inbox, agent board | `A`, `B` | Ctrl-Shift-Y, Ctrl-Alt-Shift-Y |
| [Write a longer message](agents.md#writing-a-longer-message) to the agent | `M` | Ctrl-Shift-I |
| Settings | `s` | Ctrl-, |
| Leave, shells keep running | `d` | Ctrl-Shift-Q |

A bare prefix reaches the program after a second in the window, and so does one with a key that means nothing here.

*Keyboard Shortcuts…* in Search Everywhere lists all of them and changes those of the window: Enter on one, then press
the new keys, up to four in a row. Esc keeps the old ones, Backspace takes them away. If something else has the keys, it
asks first. Ctrl-E on a row has the default again, and *Restore All Defaults…* is at the end of the list. An agent can
have one too, *Agent: claude* there or `"LaunchAgent:claude"` in `keybindings`.

![The list of actions, each with its keys or a dash.](assets/manual/keys-light.webp "Keyboard Shortcuts…: Enter on a row, then the new keys.")

## Tabs and scrolling

Tabs are in the sidebar, or with `tab_bar_position` set to `top` in a strip above the panes. In both a middle click
closes a tab, a double click names it and a right click has the rest.

A scrollbar shows at a pane's right edge while you scroll; drag it to go anywhere in the scrollback. A zoomed pane
says so in its corner, and a click there brings the others back.

**New Tab With…**, on a right click on the `+` or below the tabs, offers your other shells, saved machines and the agents
you used last. **Recently Closed Tabs…** lists what can be reopened. With Alt held, the tabs show their numbers. A new
workspace gets a name of two words, which you can change.

**Hibernate Tab** in Search Everywhere or a tab's menu ends the programs of a tab and keeps its place, folder and what it
showed. The sidebar marks it `z`; opening it, or typing into it with `ttb send`, starts its shells again, and an agent
goes on with its session. It asks first when something is running. **Stop Workspace…** does that to a whole workspace.

In every field, Ctrl and the arrows move by words, with Shift they select, Ctrl-Backspace and Ctrl-Delete take a word away,
Ctrl-A selects everything, Ctrl-C, Ctrl-X and Ctrl-V copy, cut and paste, Ctrl-Z takes back and Ctrl-Y does it again.

What you use most comes first in Search Everywhere. Ctrl-E on a workspace there offers to rename, stop or delete it, or to
open it in another window; on a past agent session, to fork it, copy its id, or take it out of the list.

![Search Everywhere with the word pane typed: actions, terminals and past agent sessions.](assets/manual/search-light.webp "Search Everywhere with “pane” typed. The pages on top narrow it to one kind.")

## A tab with a worktree

**New Worktree Tab…** gives a task its own checkout and branch. The dialog suggests a free name, the branch to start from
and the program to open it with, and an agent can get its first task there. Tab goes to the next field, Left and Right
choose, Enter makes it. [More about these checkouts](agents.md#a-checkout-per-task).

![A form with the fields worktree name, new branch, base branch, open with, first task and setup command.](assets/manual/worktree-light.webp "New Worktree Tab…, with the name it suggests.")

A repository can bring a script that readies a new checkout, `.ttb/setup`. It runs only after you agreed to it, and again
after it changed. Without one, the dialog suggests a command that fits the lock file.

Closing the last tab in such a checkout offers to remove it. What wasn't committed is kept under
`refs/ttb/trash/NAME`.

## Dragging

- Drag the line between two panes to give one of them more room.
- In the window, a pane shows a grip in the middle of its top row when the pointer is there: drag the pane by it.
  With Alt held, drag from anywhere in the pane, which works in a terminal too.
- The place it would land is tinted. Beside a pane it joins that row or column; in a pane's middle the two trade
  places; at the outer edge it gets that whole side.
- Drag the edge of the sidebar, the panel or an open file to make it wider; the width is kept. A double click on the
  edge goes back to the usual width, and for a file from half to two thirds to a third.
- Drop a pane on the sidebar and it gets a tab of its own. Drag a tab from the sidebar over the panes and it becomes
  part of the tab you see. Nothing restarts.

## The sidebar

Tabs are listed under the repository they are in, and `ssh` tabs under their machine. Tabs outside any repository come
last. A `•` marks a tab where something happened while you were elsewhere.
Where a row had to shorten a name, a card beside the pointer says it in full. The
row under the pointer has a faint tint, and the pointer itself is a hand where a click does something and arrows over an edge that can be pulled.
Ctrl and a click pick more tabs, Shift and a click all up to there; a right click on them moves or closes them together.
A tab with an agent has the first letter of its name, X for Codex: in the window in gray at the end, in a terminal in front, always in the
same color for the same agent.

- Click a header to fold its group, and the `+` at its end to open a tab there.
- Drop files from another program on a terminal to type their paths, or on a folder of the Files tab to copy them there;
  a name that is taken asks first. A folder dropped on the sidebar becomes a pinned group. In the window, a file or
  folder of the Files tab can be dragged out to another program. In a far workspace both copy between the machines, up
  to 12 MB.
- A click on the `+5 −1` of a tab shows all its changes in one diff. When all tabs of a group are on one branch, the window
  says it once below the group's name, and a click on it does the same.
- Drag a tab onto another to take its place. Middle click closes a tab.
- Right click on a tab or a header for the rest: rename, move to a group, copy the folder, mark as unread. Below the tabs
  a right click offers a new tab or group. Menus open at the pointer. Rows of every menu can be clicked; a click beside a menu closes it. Hints like `^S save` can be clicked too; the window shows them as buttons.
- **Terminal** and **Agents** at the bottom switch between all tabs and only the running agents. A click on an agent
  shows its pane alone; zoom (Ctrl-B z) brings the others back.

![The menu of a tab: rename, move to group, copy the folder, split, close and more.](assets/manual/menu-light.webp "A right click on a tab.")

### Pinned groups

A pinned group has a `◆`, stands above the others and stays when it is empty. Every window onto the workspace shows the
same ones.

- **New Group…** in Search Everywhere makes one by name. Drag tabs onto it, or use **Move Tab to Group…**.
- **Open Folder as Group…** makes one for a folder, and so does **Pin as Group** in the menu of a repository's header.
  Tabs whose folder is inside join by themselves; with folders inside each other, the deepest one wins.
- A tab only leaves a group when you take it out: drag it onto a tab or header below the pinned groups.
- **Color…** in the menu of its header changes the color of the `◆`: one of the theme's, or any other, like `#7fb4ca`.
- Drag headers to change the order of pinned groups. *Delete Group* in its menu keeps its tabs open.

## Addresses and paths

Underlines are drawn as programs ask for them: double, curly, dotted or dashed, and in a color of their own.

In the window, a path or address that leads somewhere gets faint dots below it when the pointer rests on it. Hold Ctrl to
see it underlined, and click to open it. A path that a program
broke over several lines opens too, if the joined path exists. `file:12:5` opens at that line and column.

A path is counted from the folder of the pane and from the top of its repository. Agents often work elsewhere, so one
with a folder in it that is in neither is looked for: in the folders above, then inside the folder and the repository,
then in the folders beside the repository. Where it was found is remembered for the pane. In WSL, `/mnt/c/…` and
`C:\…` are taken for the same place.

## Copy and paste

Ctrl-Shift-C copies and Ctrl-Shift-V pastes. Ctrl-V pastes too, except in programs that take the whole screen, which get
the key; `{"keybindings": {"AlternatePaste": ""}}` gives it to the shell as well. With `copy_join_wrapped`, copying from Claude Code
puts paragraphs together that it broke at the edge of the pane, and Ctrl-Alt-C copies them as shown.

## At the prompt

With something typed, Up or Ctrl-P goes through the commands that begin like it, and Down comes back to what you typed.
On an empty line they do what your shell does.

A click places the caret in the line you type. Select part of the line and type to replace it, or delete it with
Backspace or cut it with Ctrl-X. Ctrl-Z takes back the last change. This works in bash, zsh and fish, where ttb also
suggests the rest of the line instead of fish. If a prompt takes most of the row, what you type starts on the next one.

In bash, zsh and PowerShell, a gray suggestion from your history follows what you type: Right takes it. Tab opens
a menu of completions with descriptions under the word, and Ctrl-R searches the history. In the menu Tab and the arrows
go from one to the next, Enter or a click takes the marked one, and typing narrows it; while none is marked, Enter runs
the line. When there are more than it shows, *Search* on its lower edge, or Ctrl-F, opens them all
in a large box that finds any part of a name. Tab also knows the values many flags take, and looks up names
where the shell is: branches, `make` targets, `npm` scripts, `cargo` packages, containers, units and `ssh` hosts. Each can be switched off in the settings.

![A shell where git s is typed and the rest, tatus -s, stands behind it in gray.](assets/manual/suggest-light.webp "“git s” is typed, the rest is a suggestion. Right takes it.")

![A list of git's commands that begin with ch, each with a description.](assets/manual/complete-light.webp "Tab after “git ch”.")

Ctrl-R shows when a command last ran and, with `✗`, how it failed. What you ran often, lately or in this folder comes
first. Enter puts a command on the prompt; Alt-Enter, or Ctrl-Enter in the window, runs it. The history is your shell's own
file; when and how a command ended is kept beside it by ttb, which knows it only for commands run in ttb.

![The commands of the history, newest first. The first one ended with 2.](assets/manual/history-light.webp "Ctrl-R. “make lint” failed with exit code 2 just now.")

Shift-Enter or Alt-Enter starts another line instead of running the first (Alt-Enter in a terminal), and Enter runs them all.

## Screen readers

The window tells the screen reader of the system what is in it: Orca on Linux, VoiceOver on macOS, Narrator and NVDA on
Windows. Tabs, the rows of panels, menus and Search Everywhere, the fields of forms and the buttons have names and can be
pressed. Of an open file it hears the line with the cursor, of the terminal the whole screen. On Linux it also hears what
programs write as it comes. What is hidden in a form, like a password, is given as a number of characters.

Nothing of this is worked out until something asks for it. On Linux that is when the desktop says a reader is on; to see it
without one, `scripts/reader.py tree` prints what a reader finds.

In a terminal the terminal's own support counts, since ttb is text there.

## The panel

Tab moves between its pages, Enter opens a row, Escape goes back to the shell.

- **Files:** `.` shows hidden files, `/` goes to a file by name, and letters on the right are what git says.
  `m` or a right click offers new files and folders, renaming, deleting and copying the path. A file opens in a small editor: Ctrl-S saves, Ctrl-Z and Ctrl-Y undo and
  redo, Ctrl-F finds, Alt-Z wraps long lines. Shift with the arrows, a drag or a double click selects, with Ctrl by
  words, and Ctrl-A everything; Ctrl-C copies, Ctrl-X cuts and typing replaces it. The line and column are in the title.
  When another program changes the file it is read again; if you had typed something, you are told, and saving asks
  first. Each tab has its own open files, which come back after a restart, and fills or docks them by itself (*Document: Fill Window or Dock*). Ctrl-O renders Markdown and Mermaid files, and goes back.

  ![A TypeScript file in the editor, with its name and buttons to save, find and replace on top.](assets/manual/editor-light.webp "A file in the editor, with a mark at each changed line.")

  - *Several files:* a tab keeps the files you open; their names are at the top, `●` marks unsaved ones. Click one, or
    use Alt-PageUp and Alt-PageDown. Escape closes the one in front.
  - *At the name:* **Download** puts the file into `~/Downloads` of this computer, also from another machine. A right
    click on a name has *Show in Files*, which opens the tree with the file picked, whatever project it is in, *Copy
    Path* and more.
  - *Several cursors:* Ctrl-D selects the word, then the same again with each press; Ctrl-Alt-Up and Ctrl-Alt-Down add a
    cursor above or below. Typing, deleting and pasting happen at all of them. Escape leaves one.
  - *Size:* in the window, Ctrl-+, Ctrl-\- and Ctrl-0 change the text of the editor alone while the cursor is in it, and
    Ctrl with the wheel the one below the pointer, from 50 to 300 %. It is kept as `editor_zoom`.
  - *Going somewhere:* the title says which function or type you are in. Go to File takes `name:12` and `name:12:5` too. Ctrl-G to a line or `line:column`, Ctrl-T to a function, type or heading by name (found by how
    lines look, not by a language server; the place shows while you choose), Ctrl-] to the matching bracket. F3 and Shift-F3 find the next and the previous.
  - *Changing:* Ctrl-R replaces the next, all, or what is in the selection. Ctrl-/ comments lines, Alt-Up and Alt-Down
    move them, Alt-Shift-Down doubles them, Ctrl-K deletes them, Tab and Shift-Tab indent them. Joining, sorting, upper
    and lower case and removing spaces at line ends are in Search Everywhere.
  - *With a language server:* when the one for a language is installed, it starts with the first file of that language
    and ends a minute after the last is closed. What is wrong is underlined, counted in the title and said in the last
    row on its line; *Problems* (F8 in the editor) lists it for all open files. Names are offered while you type and
    with Ctrl-Space: Up and Down choose, Tab or Enter takes one, Escape puts them away. A call shows its arguments. F12 or a Ctrl-click goes to where something is defined, Shift-F12
    lists where it is used, F1 says what it is, F2 renames it in the whole project, Ctrl-. (or Alt-.) offers remedies,
    Shift-Alt-F lays out the file. Alt-Left goes back to where you were and Alt-Right forward again. *Go to Name in the
    Project…* is in Search Everywhere. This is for files of this computer; `editor_lsp` turns it off. ttb installs no
    servers. It looks for these:

    | Files | Server |
    |---|---|
    | Rust | `rust-analyzer` |
    | TypeScript, JavaScript | `typescript-language-server`, or `tsc` from TypeScript 7 on |
    | Python | `pyright-langserver`, or `pylsp` |
    | Go | `gopls` |
    | C, C++ | `clangd` |
    | Blood | `blood` |

  - *Two halves:* Ctrl-\ shows the same file twice, side by side; open another file and each half has its own. F6 or a
    click goes to the other half, the wheel scrolls the one below the pointer, Escape closes the half you are in and
    leaves its file open.
  - *How it is written:* UTF-8 with or without BOM, UTF-16, GB18030 (with it GBK and GB2312) and Windows-1252 are read and written back as they were, and
    so are line ends; *Encoding…* and *Line Ends* change them. An `.editorconfig` sets the indent, spaces at line ends
    and the last line end. *Save As…* (Alt-S) asks before it writes over a file.
  - *What you changed:* a mark beside the number is green for new lines, blue for changed ones and red where lines are
    gone, compared with what is staged in git. F7 and Shift-F7 go from one to the next. A click on a mark shows what was
    there and can put it back.
  - A right click has the most used of these, *Show in Files*, and *Give to Agent*, which types `@file#L3-9` for the
    agent in the tab.

  Mermaid diagrams inside Markdown are drawn: flowcharts, sequences, states, classes, entities, pies, Gantt charts, mind maps and timelines. Other kinds stay code. `d` or a double click shows a diagram by itself:
  `+`, `-` or Ctrl and the wheel change its size in the window, the arrows, the wheel or a drag move it, `0` or a double
  click fits it, and Escape goes back. A picture on a line of its own is shown there too; in issues and pull requests only when GitHub hosts it, so nobody else learns that you read them. Pictures (PNG, JPEG, GIF, WebP,
  BMP, ICO, SVG) open as pictures, whatever they are called, in a terminal as colored blocks. Ctrl and the wheel, or `+`
  and `-`, look closer; the wheel, a drag or the arrows move around. `0` fits the picture and `1` shows it at its own
  size, as do the words in the title and a double click.
  Ctrl-O on any other file shows its bytes, as files that aren't text always are. Type over the digits, or
  press Tab to type over the text beside them. There, Ctrl-F takes text, `x1f 8b` for bytes and `@1f0` for an
  offset. The last row says what the bytes at the cursor are as numbers. Files of up to 4 GiB open this way, a part at a
  time, and saving writes only the bytes you changed; on another machine reached with ssh alone the limit is 16 MB.
  *Save to Downloads* and *Copy the Picture* (in the window) are in the right-click menu.
- **Info:** the shell, folder, branch, changes, processes and ports of the pane, with the processor and memory each process takes. *Add a Forward…* below the ports (or `+`) opens a form: a port is enough. In a pane on this machine it asks which saved machine it is for. Enter copies a branch or host, opens
  the changes, or offers what can be done with the folder.

  ![The Info page with the pane, shell, folder, branch, changes, processes and ports.](assets/manual/info-light.webp "The Info page of a pane.")

- **Search:** searches as you type, in the repositories of every pane, this one's first. Alt-C matches case, Alt-W whole words and Alt-R takes a regular expression, as
  does text between slashes, like `/fn \w+/`. Down goes to the results, and Enter on a file folds it. Hidden files
  are searched when Files shows them. At most 2,000 matches are shown, and 100 for each file.
- **Changes:** `s` stages or unstages, `a` stages everything, `c` commits, `p` pushes, `h` shows the history. With panes in several
  repositories, the first row switches between them.
  `x` discards a change after you type yes. `m` or a right click offers more: for a file in conflict, to take
  your side or theirs; for a group, to commit, stash or discard all of it. A branch nobody else has can be
  published, and a merge, rebase, cherry-pick or revert that stopped can go on or be aborted.
  *Open All Changes*, on a group's menu and in Search Everywhere, shows everything in one diff, new files too. Files with
  over 400 changed lines are folded, and at most 300 files are shown. Enter on a line of a diff opens the file there, or
  unfolds it. Space folds and unfolds the file at the cursor, `z` all of them. An open diff keeps up with the files.
  `/` shows only files with some text in their path, and `t` puts the files under their folders, where `s` on a folder
  stages all of it.

  ![The Changes page: one staged file, two changed ones and one that git does not know.](assets/manual/changes-light.webp "The Changes page. M is changed, ? is new to git.")

- **History:** Enter shows a commit, `a` switches between all branches and this one, `/` filters by message.
  `m` offers a commit's menu: check it out, branch from it, cherry-pick, revert, reset the branch to it, or copy
  its SHA. A hard reset asks first, as it loses changes that aren't committed.
- **GitHub:** issues and pull requests of the repository, newest activity first, 50 at a time with *Load More*.
  `i` and `p` switch between them, `o` between open and closed, `l` shows only one label, `u` picks the remote (a fork
  starts with `upstream`), `d` shows a pull request's whole diff, `b` opens the row in the browser and `r` reads again.
  `/` or the field on top searches them: the titles, and with *Look in* the texts and comments too. A right click, or `m`, has
  what can be done with a row: open it in the browser, copy its link, comment, or send it to an agent. `c` writes a comment, which needs
  a login that may do so; Ctrl-S sends it, and one that is put away is kept while ttb is open. `a` sends it to the agent in front, or
  lets you choose one; you see the message before it goes. For a pull request the agent can be asked to check it out as well, and
  `w` starts work on an issue in a worktree of its own. What couldn't be loaded says why, with *Retry* below it.
  Enter opens a row as a page with its comments; `n` goes to the next one, and *Comment*, *Agent* and *More* are at its top right.
  A pull request then lists its files below it, and Enter on one opens its patch. Pull
  requests that build on each other stand together, joined by a line, and that of the branch checked out here is on
  top as well. Below each open one is how it is doing: `✓5` checks passed, `✗1/5` failed, `●3/5` passed and the rest still going, whether it
  is approved or changes are wanted, and conflicts. This is read every 20 seconds and takes a login. The page has every
  check, who reviewed it and whether it can be merged.
  With several accounts in the GitHub CLI, one that can see the repository is found and kept for its owner.
  The login is `GH_TOKEN`, `GITHUB_TOKEN` or that of the GitHub CLI; public repositories work without one, 60 requests
  an hour. ttb asks from your computer, also for a far workspace, and only while the tab is open. It needs `curl`.
  GitHub Enterprise isn't supported.

  ![The GitHub page with a list of open issues and their labels.](assets/manual/github-light.webp "The issues of the repository, newest activity first.")

  ![The page of an issue with its description and two comments.](assets/manual/issue-light.webp "The page of an issue. Comment, Agent and More are at its top right.")


When the pane is in `ssh`, Files shows [the other machine](remote.md#files).

## Neovim

*Edit files with your Neovim* in Settings, Editor (`editor_neovim`) puts your own Neovim where the editor's text is, with
your `init.lua`, plugins and keys, in the terminal and in the window. It needs Neovim 0.10 or newer on the computer that
shows ttb. It is looked for in `PATH`, then where package managers put it: Homebrew, MacPorts, Nix, Snap, `bob` and
`~/.local/bin`; on Windows `Program Files\Neovim`, `AppData\Local\Programs\Neovim`, Scoop and Chocolatey.

![Neovim in the window with two files side by side, three lines selected in one of them.](assets/manual/neovim-light.webp "Your own Neovim where the editor is, here with two files side by side.")

- **Files:** the names at the top stay, and `●` marks unsaved ones. A file opened from anywhere in ttb opens there at its
  line; `:e` adds a name and `:q`, `:wq` and `:bd` take one away. `:qa` closes all. `:q` won't lose unsaved text; `:q!` does.
- **Keys:** all of them are Neovim's, except the shortcuts of the window (*Shortcuts* in the settings shows and changes
  them) and Ctrl-B in the terminal: press it twice for Neovim's own. Ctrl-S saves unless you gave it a meaning.
  In the window it can tell keys apart that a terminal can't, such as Ctrl-I and Tab.
- **The rest of ttb** works on its text: Go to Line, Replace, comments, sorting and the other actions in Search
  Everywhere, giving a selection to an agent. `u` undoes them.
- **Clipboard:** `"+` and `"*` are the clipboard of the window. Neovim uses it for everything with
  `vim.o.clipboard = "unnamedplus"`.
- **Files on other machines** are read and saved by ttb, so they need no Neovim there. Language servers and other
  programs that Neovim starts don't see them.
- **Language servers** are those that you set up in Neovim. ttb starts none for it.
- **Unsaved text:** if Neovim ends by itself, what you typed is in ttb's own editor, unsaved; *Start Neovim Again* is in
  Search Everywhere. If ttb is closed or killed, Neovim's swap file has it, and opening the file asks whether to
  recover it. For files on other machines there is no swap file.
- **Not in Neovim:** pictures, bytes, changes and previews are shown by ttb as before. Several cursors and *Two halves*
  belong to our editor; Ctrl-\ there is Neovim's, which has windows of its own (`:vsplit`).
