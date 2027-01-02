# Changelog

## Unreleased

- A third look for diffs, *ribbons*: old and new beside each other, each without gaps, and ribbons between them that show what became of what. Both sides scroll together, and one stands still while the other passes lines that it doesn't have. In the window the ribbons are smooth, in a terminal they are drawn with characters. Ctrl-O or *Change Diff View* goes from one look to the next, and *Diffs* in the settings says which one a diff opens with; side by side stays the default.

## 0.3.9 (2027-01-01)

0.3.7 and 0.3.8 were never published; what they would have brought is here.

- `ttb phone` is an app now. Over HTTPS a phone, a tablet or a browser can install it, with its own icon and without the bars of the browser, and it opens without a connection too.
- Notifications on the phone when an agent needs you, and if you like when a turn is done, also while the app is closed. They are sent empty, and the phone asks your computer what happened, so nobody in between learns it.
- With Tailscale, `ttb phone --tailscale` and *Connect a Phone…* use its HTTPS where it is turned on, which installing and notifications need.
- On a tablet all panes of a tab show at once, with lines to drag, the list of tabs at the left, and files or changes beside them.
- An inbox and a board of the agents, where a question can be answered with a key or a message without leaving it.
- In a shell each letter goes as you type it. The row of keys can be ordered and has room for text of your own. Two fingers change the size of the text, and a finger scrolls in programs that fill the screen.
- Files can be edited, made, renamed, deleted, and carried to the phone and back. Changes can be staged, discarded, committed, pushed and pulled, with branches and the history. Pull requests, issues, worktrees, processes and ports are there as well.
- Tabs can be opened with an agent, in a worktree or on another machine, and grouped, put to sleep and reopened. A search finds tabs, actions, past sessions and files.
- A paired device can show a code for one more, and forget others.
- A module *Worktrees*, off at first, adds a page to the panel with every checkout of the repository: which agents are in it, what isn't committed, what is to push, and whether its work was merged, also when it was squashed. A click opens a row with its tabs, Enter shows its history. When a repository has five worktrees or more, ttb offers it once.
- *Clean Up…* removes the worktrees that are finished, after showing which and why, and *Undo* brings them back. What was removed stays on the page and can be restored with what wasn't committed.
- With the module, the history has rows for what isn't committed in each worktree, their names, and *Clean Up* where one was merged. *Changes* says when other worktrees have changes, and the menu of branches leads to the worktree that has one.
- `ttb worktree ls` says how far each is, `rm` takes any worktree, and `clean` and `restore` are new.
- Fixed: a notice at the lower right lost its edge and background in the window when an open page had text right above its corner.
- Fixed on Windows: removing a worktree that another program had open emptied its folder and then failed. Now it stays whole, and ttb says why.
- `ttb worktree rm` takes a folder however it is written: from here, through a link, or with `\` on Windows.
- Ports can be saved to a machine, and open with every connection to it, in both directions: a port of this computer for the programs over there, or one of that machine here. Right-click a port on the Info page and choose *Save to …*, or press `s`.
- *Remote machines* in the settings lists the saved machines, whether you are connected, and whether a port of theirs isn't open. The page of a machine has its ports, each with a switch. *Every Machine* has those that all of them get.
- A saved port keeps its number. When that is taken, ttb says so and tries again until it is free. With several connections to a machine, one has the port and another takes over when it ends.
- The form of a port asks for the port here and the port there, says below what will happen, and one of them is enough.
- `ttb machine ports` lists, adds, removes and switches them. `ttb machine forward` takes ports of this computer too, as in `R 11434`.
- Fixed: ports that were saved for a machine never opened in its remote workspaces, only in `ssh` tabs. When one was taken, nothing said so.
- On Windows a port of this computer reaches programs that listen on `127.0.0.1` too. Its `ssh` takes `localhost` for `::1` alone. A port that another program has open there is said to be taken, also when Windows would let both have it.
- Fixed: opening the settings in a very low window ended ttb.
- Fixed: `ttb machine add` for a machine that was there already forgot how it signs in and whether its shell gets the integration.
- Fixed: where git takes long, as on Windows with many worktrees, the page about worktrees showed only some of them or none. Now it says that it loads until it has all, and reads less often.
- Claude Code shows the pictures it reads and gets in a terminal of ttb (2.1.353 or newer, started anew). It asks for the name of the terminal and shows them only where it knows that; ttb gives one it knows now, with its own after it. Before, programs heard the name of a library.
- *Pictures from other machines* (`remote_images`) lets programs behind `ssh` and in remote workspaces do the same. It is off at first, as pictures take much more data than text.
- Fixed: a window that lost another machine took no keys and clicks until it was back, and didn't say why it stayed away. A box now has the reason of the last attempt, with *Try Now*, which can ask for a password, *Back to This Computer* and *Wait*. A short break still mends itself without it. It is the same in a terminal.
- When a machine has another key than the known one, *Replace Key…* shows both and replaces the known one after you confirm. Only the key that was shown is taken. This works for a machine you are opening, too.

## 0.3.6 (2026-12-31)

0.3.5 was never published; what it would have brought is here.

- Fixed on Windows: installing ttb, or `ttb setup`, started PowerShell for the entry in the Start menu. On a busy computer that could take minutes, and then it gave up halfway without saying why, so that ttb was missing in the Start menu and among the installed apps. It makes the entry itself now, at once, and says Windows' code if that fails.
- Files and folders can be copied, cut and pasted in the tree of *Files*, with Ctrl-C, Ctrl-X and Ctrl-V (Cmd on a Mac) or from the menu, which has *Duplicate* too. Pasted where its name is taken, a copy becomes `name copy.md`; nothing is ever replaced. In a remote workspace this happens on its machine, however long it takes, and nothing is downloaded.
- Fixed: a file that was open while it, or a folder it is in, got another name in the tree of *Files* was saved under its old name, which made that file again. It is saved where it is now, in Neovim too.
- Fixed: saving in the editor put a new file in place of the old one. A link became an ordinary file, other names of the same file (hard links) kept the old text, and programs that had it open didn't see the change. It writes into the same file now. Changes by other programs to a file opened through a link are noticed too. On another machine this needs the new version there too.
- What you drag goes with the pointer: a small card with its name, and with the name of the group or folder it would go into. A line in the accent color shows between which rows a tab or a group of the sidebar would land, and an edge goes around a group or a folder of the Files tab that would take it. Tabs on top, tabs of files and panes have the card too, and a terminal shows all of it in its cells. Escape puts back what is dragged.
- A tab dragged over the upper half of another one lands before it, over the lower half after it. Pinned groups and those of repositories land beside the group they are dropped on, wherever on it that is.
- A tab or a pane can be dragged into any other tab, not only the one in front: hold it over that tab in the sidebar, or in the strip on top, for three seconds. The tab opens and shows where it would land; let go there, or drag on to the side of a pane. Escape puts it back and brings back the tab you were in.
- *Move Split to New Tab*, *Move Split to Another Tab…* and *Move Tab into a Split…* in Search Everywhere, and in the menus of panes and tabs, do the same without dragging. In a terminal Ctrl-B `!` gives the split a tab of its own.
- The grip that a split is dragged by is a small button with three dots now, in the middle of its top row. It comes when the pointer rested near there for half a second, so that the text below it can still be selected, and no longer stays behind when the pointer leaves the window.
- Fixed: the line between two splits left a few dots at the top when a tab without a split came to the front.
- Fixed: a tab in no pinned group could be dropped on the group of another repository, where it can't go, and changed places among tabs that weren't in sight instead. Now nothing happens.
- Fixed: dragging the header of a repository's group past another repository's did nothing.
- Fixed: a header that was dragged away and back folded its group.
- Fixed: a folder of the Files tab could be dropped on a folder inside of it.
- Fixed on Windows: a file of the Files tab couldn't be dragged out to another program, and the path of a file dropped on a terminal had a slash before the drive.
- Fixed: in the window, scrolling a full-screen program such as Claude Code left small dots at the left edge of the terminal. They were the edges of `●` signs that had been there.
- The history draws branches as unbroken lines, with a commit in every row, where rows with nothing but strokes stood between them. The main branch keeps the first line. Below the changes, a commit has its message first and its age at the end instead of its SHA; on the page of all commits the message comes before author and date.
- The history below the changed files shows what a commit changed without leaving it: a click on a commit lists its files, and a click on a file opens its changes. What is to pull and to push comes first, branches and tags have their names in small frames, and resting on a commit in the window shows all of its message.
- *Commit History* is a page with a field to search all commits, by message, SHA, `author:`, `file:` or `code:`, and with the author, the whole message and the files of a commit beside the list. Closing a file's changes leads back to it, older commits come as one scrolls, and it follows when a branch moves. It works the same in the window and in a terminal.
- Branches that were squashed into the main branch are folded on that page, with a switch to show them.
- *File History* in the menu of a file shows the commits that changed it, also from before it was renamed.
- Everything that scrolls shows a faint scrollbar while it moves and for a moment after, so that one sees how far down one is: the panel's lists, the sidebar, menus and Search Everywhere, the settings, diffs and pages, the agents' views, long messages and the suggestions while typing. Before, only terminals and files had one.
- Every field takes the pointer in the same way: a click, two for a word, three for all of it, and a drag. The find bar and the search of the inbox took none of it, and others only a single click.
- Fixed: a drag after a double or triple click in a terminal, a file, a message or a field began anew at the pointer and lost the word or line. It goes on by whole words or lines now, up or down, and what the clicks took stays selected.
- Ctrl-click opens a path that a variable gets, as in `Run(S=/a/b.txt)` or `N=1;S=/a/b.txt;go`, and only the path is underlined.
- Ctrl-click on a folder outside the workspace shows it in *Files*, until one goes back to the terminal.
- Fixed: Ctrl-click on a folder froze ttb when the right panel hadn't been open since the start.
- Fixed: a path under the resting pointer was often marked only after up to a second. It takes about an eighth of one now.
- Fixed: the sign that shows and hides the right panel stood a little to the left of the signs above it.
- Fixed: in the window, fields, buttons and switches stood half a letter beside the text above and below them: on the page of all commits, in every view of the panel, in boxes with one line to type, in Search Everywhere and in the agents' views. Everything in a column begins and ends at the same place now, letters such as `M` for a changed file are in the middle of theirs, and the line above the details of a commit reaches the edge.
- Every form shows its choices beside each other, as *Port Forward* does: what a new worktree opens with, and those of a machine. Before, some stood between `‹` and `›`, and one had to go through them one by one. Where not all of them fit, as with many agents, *More…* or Space opens a list of them. A terminal shows them the same way.
- OpenCode comes third among the agents, after Claude and Codex, until you have used others more.
- The numbers of tabs, groups and agents that show while Alt is held (Cmd on a Mac) are key caps in the window, like all other keys, in place of blocks in the accent color.

## 0.3.4 (2026-12-30)

- *Port Forward* has a switch for the direction, *Bring Here*, *Take There* or *SOCKS Proxy*, in place of long sentences that one had to go through one by one.
- Fixed: turning the wheel over a full-screen program on another machine, such as Claude Code, waited for the answer of that machine at each step. A quick turn held up the window and went on for seconds afterwards.

## 0.3.3 (2026-12-29)

- Programs can come back after the server or the computer restarted, and after a tab slept: those that say how to start them again by the [Program Resume Protocol](https://www.superlogical.com/rex/docs/build/program-resume) (OSC 7577) are started that way in their pane, in the folder they were in. A pane's programs prove with a secret that they are the ones who said it, so a file that is shown or another machine can't have anything run. *Resume programs after a restart* (`restore_programs`) turns it off; as root it is off unless the settings file says otherwise.
- *New Window* in Search Everywhere opens another window with a new workspace, on the machine you are on.
- Fixed: Ctrl-Enter in *Switch Workspace…* did nothing on machines, on their row to connect and on *New Workspace*. All open in a new window now, as do *Connect to …* and the machines in Search Everywhere.
- Fixed: Ctrl-Enter on a workspace of another machine opened nothing, without a word, when the machine wanted a password or couldn't be reached. The window you are in asks and says why now, and the new one uses that login.
- Two more themes, *JetBrains Dark* and *JetBrains Light*, with the colors of [JetBrains Themes for Zed](https://github.com/artemevsevev/zed-theme-jetbrains).
- A theme file can say what is around the terminals (`frame`), what a marked row and the lines look like (`marked`, `lines`), and the colors of code (`code`). Themes without them look as before.
- In the window, programs get all 256 colors from the theme: the 240 beyond the sixteen, which most prompts, diffs and full-screen programs use, are mixed from it instead of being the same garish ones in every theme. *Full colors* (`full_colors`) turns that off.
- In the window, text of programs that is too close to what is behind it is made clearer and keeps its hue, on any background and also when it is faint. Before, only bright colors were moved, and only against the theme's background. *Keep colored text readable* (`theme_legible_palette`) turns it off.
- Programs that ask for the value of a color hear the theme's for all 256 numbers in the window, not only for the first sixteen. Colors that a program sets itself by their number (OSC 4) are painted, in the window and in other terminals; before, they did nothing.
- When ttb runs in a terminal that doesn't say whether it has 24-bit color, it asks once when the session opens. If it has it, as is often so over `ssh`, diffs get their tints; if not, a notice offers limited colors for that terminal. *Colors in This Terminal…* changes the answer.
- In a terminal the groups of the sidebar have an empty row between them, as they have space between them in the window. A list that would then be too long for the screen goes without.

## 0.3.2 (2026-12-29)

- What a window does with groups, tabs and panes also goes from the command line, so that a script or an agent can arrange the sidebar without a window: `ttb group` makes groups, names, colors, moves, folds and deletes them and sets their folder; `ttb tab` has `group`, `select`, `wake`, `closed` and `reopen`, and `ttb pane` has `focus`, `move`, `swap`, `resize`, `clear`, `restart` and `handled`. The skill for agents explains them: install it again with `ttb skill install`.
- `ttb use WS` or `ttb use %PANE` chooses what the next commands mean when they name nothing, with `-m` the machine too. It holds for the program that runs them, so an agent chooses once although each of its commands gets a new shell, and two agents don't get in each other's way. `ttb new`, `split` and `tab new` take `--use` to choose what they made, and `--export` prints the choice as variables for one shell.
- Fixed: in the bash that comes with macOS, `ttb exec` printed nothing of what the line put out, and a pane with a command running counted as free.
- `--group` takes the name of a group too, not only its id.
- Fixed: tabs in the folder of a group only joined it once a window or terminal showed the workspace. `ttb tab ls` and `ttb group ls` see to it now.
- Questions are boxes with buttons: what is asked, what comes of it, and the answers. Before, they were lists with a search field, and deleting or discarding wanted the word *yes* typed. The arrow keys or Tab go from one answer to the next, Enter gives the one with the ring, and Esc keeps things as they are.
- Enter no longer stops the server right after *Quit and Stop Server…*, nor restarts it when that ends programs. Where an answer loses something, Enter keeps things unless you go to that answer first.
- Boxes to type in and forms end with *Cancel* and a button that says what it does, such as *Rename* or *Create* instead of *Go*. In the form of a machine, *Test* and the other extras are at the left. Two or three short choices stand beside each other.
- A click beside a question or a form no longer closes it, which threw away what was typed.
- A new tab opened from one in a group, pinned or of a repository, starts in the folder of the last tab of that group. *New tabs start in the folder of their group* (`new_tab_group_folder`) turns that off. On another machine this needs the new version there too.
- A workspace on another machine opens in about half the time, and another tab there shows after one message to the machine and back instead of more than two: its terminals come along with the answer, and what the sidebar, the ports and the suggestions read is asked for together, after the window shows.
- Opening the switcher signs in to each machine once and keeps that connection for two minutes, so that going to one of its workspaces doesn't sign in again. Where `ssh` is configured to share connections, that is used as before. Not on Windows.
- While a program on another machine prints without end, no more is sent than the connection takes without a queue: keys are answered as fast as otherwise, and Ctrl-C takes hold at once. This needs the new version on both machines, as do the terminals that come along.
- The server packs the scrollback of terminals that have been quiet for a few seconds, and gives the memory back on Linux: 30 full ones take 39 MB instead of 232.
- A program that says when its picture isn't finished (synchronized output, as many full-screen programs do) is painted only when it is, which is up to half as often, and never shows half of one.
- The scrollback of another machine comes without holding up the window: the last 2000 rows once it is quiet, the rest when somebody scrolls back or searches. The shell's history is read once, and after a command only what was added.
- Windows that lost a machine no longer all try to connect again at the same moment.
- A window whose workspace is in use elsewhere is no longer sent what its terminals print.
- In a terminal client, the card with a tab's full name no longer stays on the screen after the menu of its row in the sidebar was closed, nor does the mark on that row. In the window they no longer stay until the pointer moves.
- Fixed: on Windows and macOS keys such as Enter, Backspace and the arrows could count twice after a short pause, or when the computer was busy. Enter in a list then also picked a row of the next one.

## 0.3.1 (2026-12-28)

- Files and pictures dropped on a terminal of a workspace on another machine are copied there, and their paths are typed once they have arrived. Before, ttb only said that they are on this computer. Any size goes, folders too, and when the pane is itself in `ssh`, they go on to that machine.
- A file or folder dragged from *Files* to a terminal is typed as its path, as the machine it is on has it, in a terminal client too. Before, one from another machine was fetched first and gave the path of that copy, and large ones and folders couldn't be dragged. The terminal that would get it is tinted.
- Dragging a file of another machine no longer downloads it; *Download* on a right click does. To drag such files to other programs as before, turn on *Drag remote files to other programs* under *Remote machines*.
- *Send Selection to Agent* finds the agent anywhere in the tab in front, not only in the pane the text was marked in, and so does *Send Git Diff for Review*. A right click on a file or folder in *Files* has *Give to Agent*, which types its path there.
- The window stays quick when much goes on. It writes only the rows that changed to the screen's memory (Wayland), paints nothing while it can't be seen, and doesn't wait for the sidebar, the open file or a diff to be read again, which held up the keys for as long as the way to another machine and back.
- A window gets only the output of the terminals that it shows. What a hidden one prints costs nothing here, and when its tab is opened only the rest of it is fetched.
- Going to another tab on another machine takes one question instead of two for each terminal, and only the last 200 rows come at once; the rest of the scrollback follows.
- After a flood of output from another machine the window goes on with the last screen instead of showing all that was on its way, so that Ctrl-C takes hold sooner.
- The counts of changed lines in the sidebar are made by the server, once for each folder however many windows there are, and less often where git takes long.
- What happens in another workspace doesn't make the windows of this one read everything again.
- The link to another machine is compressed.
- The switcher asks each machine for its workspaces every 30 seconds at most, instead of 10.
- Ctrl-Enter in *Switch Workspace…* opens the workspace or tab picked in a new window, also on another machine, and so it does on one that Search Everywhere found. The key can be changed: the action is *Open the Workspace Picked in Another Window*.
- Fixed: in the switcher the machine that was picked had larger text than the others, at the edge of a box that was too high.

## 0.3.0 (2026-12-28)

- Diffs are drawn, instead of showing git's text: a header for each file with its name and counts, the line numbers of both sides, highlighted code, a tint for changed lines and a stronger one for the words that changed. Lines that didn't change fold, and a click or Enter opens them. Each change has *Stage* and *Discard* (or *Unstage*), also as `s` and `x`, and `n` and `p` go from one to the next. New, renamed, deleted, binary and very large files say what they are, and copying gives the code alone.
- Language servers are a module now, and off: nothing starts and nothing is looked for until *Language servers* is turned on under *Modules*. Those who have `"editor_lsp": true` in their settings keep them.
- While they are on, the settings have a page for them: for each language its server, whether it runs, its memory and a switch, and for the one picked another server, a command of your own, settings sent to it, *Restart*, *Stop* and its log. *Add a Server…* takes one for a language that ttb doesn't know.
- A language server can have an exact version: the page installs `rust-analyzer`, `clangd`, `pyright`, `typescript-language-server` and `gopls` into a folder of ttb, only when asked, compares the checksum where the maker gives one, and removes those that aren't used.
- The sidebar moves to the tab in front whenever that is another one. A new tab below the end of a long list was opened out of sight.
- The tabs on top have a button at each end that hides some of them, and the one that is cut off there fades. A click on it or the wheel moves the row, and the tab in use always comes into view.
- The names of open files have the same buttons in place of `‹` and `+2`, which only said that there are more.
- Open files have tabs: the one in front is part of the page below it, and each has a button that closes it, as the middle mouse button does. It is a dot while there are unsaved changes, and then asks first, with *Save and Close* among the answers. *Close File* is in Search Everywhere as well.
- A file opened with one click in the tree, or picked in the results of a search, is a preview: its name is slanted, and the next one takes its place. Two clicks, a change or *Keep Open* keep it. `editor_previews` turns that off.
- Tabs of files can be dragged into another order. Between those in the back are thin lines, and when several are closed in a row the next button stays under the pointer.
- The line and column and the number of problems are in the status bar instead of the title of the file. A click on the first asks for a line, one on the second lists the problems, and the text of a problem appears beside its number without moving anything. An arrow in the header lists all open files.
- Notices in the status bar go by themselves after a few seconds. They wait while the pointer is on them or the window is in the back, as does the question of a program that wants to copy. *Loading…* appears only when something takes longer than 800 ms.
- Fixed: with a picture in front, a click on the tab of another file did nothing.
- Fixed: going to the previous file changed the order of the files, so that a second time led back again.
- Everything that can be clicked shows the pointer on it and shows being pressed: buttons, tabs, signs, words that act and the status bar. What loses work, such as *Discard*, is red, and a button that would do nothing now is dimmer.
- Fixed: resting on a long name in the sidebar dimmed the whole window behind the card with the rest of it.
- *Colors of groups* in the settings turns the colors of pinned groups off. They are on, and stay saved while this is off. *Mark of groups* says how the color shows: as a square before the name, as it was, as a bar at the left edge, as a light fill of the row, or as a line under it. The row with the name of a group shows the pointer and being pressed.
- Keys are drawn as caps everywhere in the window: in menus, lines of hints, empty pages and the settings, as they were in Search Everywhere. Menus say which keys do the same, and keys pressed one after the other have *then* between them.
- Resting the pointer on a sign without a word says what it does and which keys do the same.
- In the window the pages of the panel are signs down its right edge instead of a row of words: a click on the lit one hides the panel, and *Changes* shows how many files changed. The header has the name, the project or branch, and signs for what can be done there: in *Files* a new file or folder, folding all, and hidden files. A sign at the end of the status bar shows and hides the panel. In a terminal the words stay, and when they don't fit, buttons at the ends move them.
- *Files* is a tree to work in: lower rows, lines that show how deep a file is, names in the color of what git says, a dot on folders with changes in them, and *Empty* in a folder with nothing in it. The row picked stays marked while the keys are elsewhere, and only the keyboard draws a ring around it. The wheel moves the list and leaves that row.
- The tree goes along with the file in front: it opens the folders above it and scrolls to it, without taking the keys. *Files show where the open file is* turns that off.
- Folders that hold only one folder share a row, such as `src/checkout`. *Folders with only one folder in them share its row* turns that off.
- A new name is typed in the row of the file, with the name selected and not its ending, and a name that is taken or can't be used is told below it at once. Escape leaves everything as it was.
- Fixed: renaming a file could replace a link that leads nowhere, or a file that came there a moment before.
- Folding a folder reads only what is new, so a folder of 10,000 files folds about ten times as fast.
- Menus open without a search field when they are short; typing still filters, and the field appears then. Entries that belong together stand together, what deletes is red and last, the row that was clicked stays marked, Home and End work, and a menu near an edge stays inside the window.
- *Go to File* shows the name first and its folder after it, marks the letters that match, says what git thinks of each file, and has those used lately at the top. It is much quicker with many files, Alt-Enter opens a file beside the one in front, and an Enter pressed before the files are there waits for them instead of being lost.
- Fields have a clear edge, and a ring while they have the keys. A mistake, such as a name that is already there, is told below the field, which stays open.
- Finding in a file has the switches of the search in files inside its field: match case, whole words and regular expression. A wrong expression says what is wrong with it.
- The message of a commit is written in the *Changes* page, in a field of several lines above the files, and no box opens for it. Enter makes a new line, Ctrl-Enter commits (Cmd-Enter on macOS, Ctrl-S in a terminal), and Escape goes back to the files. Each repository keeps its own message until git has made the commit, also when a hook refuses it, and what git said is below the button and can be read in full.
- The button says how many files go into the commit, and why it can't be pressed. Its menu has *Commit and Push…*, *Commit and Sync…*, *Commit All…* and *Commit (Amend)…*. A slow hook no longer stops the window or is ended after 20 seconds, and a commit that git is at is finished when ttb is closed.
- Each changed file is one row with a box: empty, ticked, or with a dash when only a part of it is staged. A click stages or unstages it, and folders and headings have one for all files below them. The rows are as those of *Files*, a click shows the diff, and with a diff open the arrows go from one to the next.
- The menus of buttons in the panel open at their button, also with the key.
- The open diff of a changed file goes along when more or less of that file is staged, with the same line in view, and closes when nothing is left of the changes.
- Fixed: names of changed files with `*`, `[`, a colon in front, quotes or a new line in them are taken as they are, so nothing else is staged or discarded with them.
- Fixed: Ctrl-Enter pressed quickly while the window was busy counted as Enter.
- The folders that the first row of *Files* is in stay at the top while it scrolls, and a click on one goes to it. In a file the functions and classes around the first line do the same, at most three. Each has a setting.
- An open file has a bar at its right edge that shows where you are, with marks for what was found, for changes, as beside the line numbers, and for problems of a language server. Each kind has a place of its own, and in a terminal a sign, so that they can be told apart without colors.
- F6 and Shift-F6 move the keys between the sidebar, the terminal, the open file with each of its halves, and the panel, and a ring shows where they are. The sidebar can be used with the keyboard that way. Programs in a terminal and Neovim still get F6. It went only between the two halves of a file before.
- The methods of classes in JavaScript, TypeScript, Java, C# and C++ are among the names of a file.
- Fixed: with several cursors in a file, deleting or joining lines and then adding another cursor could end ttb.

## 0.2.7 (2026-12-26)

- Fixed: the wheel turned the list of tabs far past its end, until one row was left at the top of an empty sidebar. It stops when the last row is at the bottom.
- Fixed: with many sections in the sidebar, the last tab could be missing although there was room for it.

## 0.2.6 (2026-12-26)

- Fixed: a menu over the sidebar took the names of the tabs above it away, and a click there could pick something in the menu.
- In the GitHub tab, *Issues* and *Pulls* stand alone, and a sign on the right (or `f`) shows the filters: a switch between open and closed, and the label. An empty list says what there is none of.
- A panel that is too narrow for all its tabs has three dots with a menu for the rest, instead of cutting them off.

## 0.2.5 (2026-12-25)

- Modules, a page of the settings for what not everyone uses. *GitHub* is on; turned off, its tab leaves the panel and nothing asks GitHub for issues. *Tailscale* is off.
- With *Tailscale* on, the settings have a page for it. It helps to install it and to log in, and then shows the other machines of your network: those that answer `ssh` are also in *New Tab With…* and Search Everywhere, and are saved with the user name when you first go there.
- *Connect a Phone…* shows a QR code for the phone's camera, over Tailscale: encrypted on the way, and only reachable from your own network. It lasts as long as the window; `ttb phone --tailscale` does the same in a tab.
- An `.rpm` package for Fedora and openSUSE, on x86-64 and arm64.
- Intel Macs have a build of their own: `macos-x86_64`.
- The manual is made anew: 33 shorter pages in six groups, with first steps, a list of all commands and help for when something doesn't work. Old links lead to the right place.
- Fixed: the title of a box could be cut off although there was room.

## 0.2.4 (2026-12-25)

- The GitHub tab is made anew: search in issues and pull requests (titles, and if you want texts and comments), long titles on two lines, comments with who wrote them and when, and a menu on a right click. What couldn't be loaded says so where it is, with *Retry*.
- Issues and pull requests can be commented on, and sent to an agent, a pull request with its checkout. Work on an issue can start in a worktree.
- Fixed: the terminal showed through a picture or file that covered it.
- Fixed: pictures were narrower than they are.
- Fixed: dots of letters that reach into the row above stayed after the text was gone.
- Built with Blood 0.0.23.
- Fixed: on Wayland with a clipboard manager, no key did anything any more, or a paste elsewhere came out empty, after a program had asked for a copy that was replaced at that moment.
- The menu of Tab has *Search* on its lower edge when more fits the word than it shows, or Ctrl-F: the same list in the large box, where any part of a name finds it.

## 0.2.3 (2026-12-25)

0.2.2 was tagged and never released; what it fixed is in here too.

- The window is designed anew, after the [guidelines of Hex](https://github.com/anomalyco/hex/blob/HEAD/docs/design-system.md): the terminals and files lie on a raised sheet with round corners, and everything around them is a darker, quieter frame, made from the colors of any theme: its accent is in the frame, the lines, the marked row and the main button, and a theme with a `selection` has it on marked rows. [DESIGN.md](https://github.com/nathabonfim59/ttb/blob/main/DESIGN.md) has the rules.
- Settings that belong together stand on a card with a name. Two or three choices are beside each other and pressed directly; more of them, and themes, open a list, and Esc goes back to the setting. Values are words now, such as *When busy*, also in the other languages.
- The form of a machine begins with the seven fields that most machines need; *More options* has the rest.
- The marked line of a diff keeps its colors, comments can be read in every theme, and the headers of files and of the panel are quieter. The inbox and the Kanban have room around their rows and don't count empty columns.
- Search Everywhere puts names with the typed word first: *pane* finds *Close Pane* before *New Tab*.
- Text in the terminals and files has room to the edge. Only one button on a screen is filled, fields can be told from buttons, and switches show better what is on.
- A workspace that is open on two computers, or in two windows, is in use in one of them at a time. The other says where, with *Take Back*. Before, both gave the terminals their own size, and the one that connected again kept taking it; see [One workspace, two computers](https://nathabonfim59.github.io/ttb/remote-workspaces.html#one-workspace-two-computers).
- Fixed: with *Copy on select*, any later click copied the old selection again, over what Claude Code or another program had copied since. On macOS and Windows a plain click even emptied the clipboard.
- Fixed: what is marked got lost when a program cleared the screen, when the tabs changed or when the scrollback was full. It stays on its text now, and is copied as it was marked.
- Marking past the edge of a terminal scrolls it. Reading back in one isn't interrupted any more when something about the tabs changes.
- A program on another machine that wants to copy is no longer just refused: a notice in the corner shows what it would copy, with *Allow in This Tab* and, beside it, *Allow Once*, *Always Allow on This Machine* and *Don't Ask Again in This Tab*.
- Programs on this computer may copy (OSC 52) from the start, as in other terminals. *Programs may copy* turns it off.
- Tab at the prompt opens its menu right under the word instead of in a box in the middle. What all entries share is typed at once, Tab and the arrows go through them, typing narrows them, and Enter runs the line until one is marked.
- The interface speaks Portuguese: *Language* in Settings, Appearance. `"gui_language": "pt-BR"`.
- Fixed: buttons such as *Find* and *More* above files and in the panel were English in every language.
- The site and the manual are in Portuguese, Chinese, Japanese and Russian too, with a switch at the top.
- *Color…* in the menu of a pinned group gives it a color: one of the theme's, or any other.
- *Round frame around the terminals* in Settings, Appearance, takes the frame away, so that the terminals reach the edges. `terminal_frame`.
- Fixed: marks such as the sign of the page in the settings were always blue. They have the theme's accent.
- Fixed: in the window the cursor was a bar in every mode of Neovim. It is what the mode asks for, a block at first.
- Fixed: the terminals could keep the size of another computer until an edge was pulled.
- *Download* beside the name of an open file puts it into `~/Downloads`, now also for a file opened over ssh.
- A right click on the name of an open file has *Show in Files*, *Save to Downloads* and *Copy Path*. *Show in Files* also finds files in hidden folders and behind links.

## 0.2.2 (2026-12-24)

- Fixed: on Windows, forgetting a kept password could crash now and then.
- Fixed: with saved machines, the workspace switcher of the window drew the machines over the kinds of results.

## 0.2.1 (2026-12-24)

0.2.0 was tagged and never released: from Windows it couldn't open a workspace in WSL.

- ttb59 is ttb now, for Bloody Terminal Teletype. What you have moves along: see [From ttb59](https://nathabonfim59.github.io/ttb/update.html#from-ttb59).
- Files can be edited with your own Neovim, in the terminal and in the window: its modes, your configuration and plugins, for files on other machines too. *Edit files with your Neovim* in Settings, Editor. `editor_neovim`.
- Fixed: in the window a program with kitty's keyboard protocol could miss Shift, or a letter, of keys typed quickly.
- The window has a new look: higher rows and more room between groups, one set of line icons, smaller quiet text for details, and color only for what has a state. Everything around the terminals follows it, on dark and light themes.
- The pointer says what a click does: a hand over tabs, rows and buttons, arrows over an edge that can be pulled, a beam over text. Boxes have a small, faint shadow, and going through a long list in one takes less work.
- Every field takes the usual keys: Ctrl with the arrows, Backspace or Delete for words, Home and End, Shift to select, Ctrl-A, Ctrl-Z, copying, cutting and pasting, and in the window clicks and pulling with the pointer. That is Search Everywhere, forms, names, the find bar, the search in files and the one of the inbox. The editor and the message to an agent delete words too.
- The letter of Codex is X; C is Claude.
- Rows of the sidebar and the panel have a tint while the pointer is over them.
- A mistake in `config.json` is told in the status line, at the start and when it is made; until it is gone, what was set before stays.
- The Info page says what is what: names beside their values, numbers below each other. *Add a Forward…* there forwards any port by hand.
- Forms show which field is typed into and which button is the main one. Headings stand out from what is below them, and the lines between panes are quieter.
- Corners are less round. Fixed: the letter of an agent stuck out of its row with narrow fonts.
- A forward for a saved machine needs only a port; it leads to the same one unless told otherwise.
- Fixed: a long name in the sidebar ran into the letter of its agent. It ends with `…` where its room does.
- Fixed: sessions on another machine weren't found for a minute when `opencode` there was slow to answer.
- The settings in the window have pages, a line about each setting, and switches. Search Everywhere shows what it found by kind, and shortcuts as keys.
- The status line of the window says the branch and who needs you; it lists the tabs only while the sidebar is hidden and they aren't on top.
- The inbox groups agents by what they need. Fixed: without an agent it was full of vertical lines.
- The editor's text has a size of its own in the window: Ctrl-+, Ctrl-- and Ctrl-0 while the cursor is in it, or Ctrl and the wheel over it. `editor_zoom`.
- `d` or a double click on a Mermaid diagram shows it by itself, to zoom into and move around.
- Files that a tab had open come back after a restart. The title says which function you are in, a name shows its place while you choose it, and Go to File takes `name:12:5`.
- Search Everywhere finds past sessions of Gemini, Qwen, Qoder, CodeBuddy, Droid, Copilot, Kimi, Pi, Oh My Pi, Cursor and OpenCode, without hooks too.
- The form of a machine has its password and the passphrase of its key, hidden and kept in the keychain, and offers the keys in `~/.ssh`.
- The switcher can look at one machine at a time. *Open Workspace on Machine…*.
- Folders and files of any size can be dropped on or pasted into a pane in `ssh`.
- *New Tab With…* and *Recently Closed Tabs…*. New workspaces get a name. A card says in full what the sidebar shortened.
- Up at the prompt goes through the commands that begin with what you typed.
- A path or address that leads somewhere has faint dots below it when the pointer rests on it.
- `ttb` can be called by name in every pane (`install_cli_on_path`). `ttb scope` says where one is.
- `editor_git_gutter` switches off the marks for changed lines.
- The tray icon stays when the window is closed by its frame, goes on telling of agents, and opens the window again.
- `ansi_colors` changes single colors of any theme.
- An AppImage for Linux and a setup program for Windows.
- `ttb phone` lets a phone or tablet work in your panes from its browser: pair it with a code, see which agents need you, type, read files and changes. It listens on this computer alone unless you say otherwise.
- Screen readers are told what is in the window: tabs, panels, menus, forms, buttons, the open file and the text of the terminal, on Linux, macOS and Windows. They can press what can be clicked.
- Hooks for TraeCode, Empryo, Muse, jcode and Prime Agent (up to 0.9), and going on with their sessions.
- `ttb send --key` knows F1 to F12.
- Fixed: the agent inbox was full of stripes while no agent was picked.
- Fixed: in `ttb phone`, a tap was lost when the list of panes changed under the finger.
- On Windows with Git's `ssh`, which now and then stops while it signs in, `ttb machine install` and commands with `-m` start it again.
- Fixed: a keychain that is locked and doesn't answer held up the question for a password again and again. It is waited for once.
- Fixed: on a KDE that has no wallet yet, keeping a password in the keychain did nothing. Now KDE offers to make one.
- Input methods work on X11 too, through IBus or Fcitx.
- On GNOME, which leaves both to the program, the window has a title bar to move, resize, minimize, maximize and close it by, and the pointer is no longer invisible over it.
- Fixed: a notification with a title and a text (OSC 777) showed the `;` between them.
- Fixed: after a restart of the server, a new shell wrote over the old screen instead of below it.
- Fixed: a program that stops itself when its terminal goes away, as Muse can, stayed behind for good when its pane or the server ended.
- Fixed: started from Git's shell on Windows, ttb used the `ssh` that Git brings, which now and then hung. It prefers Windows' own.
- Fixed: on macOS a pane was no controlling terminal, so shells had no job control in it (Ctrl-Z, `fg`) and ttb didn't know which program was in front.
- Fixed: on macOS, ending a pane told its programs to suspend instead of to wake up and leave.
- Windows on arm64 has a build of its own.
- macOS: ttb.app can be the default terminal, and a click on a notification goes to its pane.
- The window has a graphical interface: the sidebar, tabs, panels, menus, forms and Search Everywhere are painted with your system's interface font, on surfaces of their own, with rounded selections, input fields and shadows. `"ui_style": "cells"` brings the old look back.
- What panels, open files and forms do with a key can be clicked as well: buttons in the window, the hints themselves in a terminal.
- Right-click menus open at the pointer and are as big as they need to be.
- Fixed: `ui_font_family` and `ui_font_size` did nothing until a setting was changed.
- Fixed: the window could end when tabs moved to the top while the terminals had a font size of their own.
- Fixed: a click on a row of a menu only closed the menu, so *Move to Group…* and the rest worked with the keyboard alone. Rows, tabs and fields of every menu and form can be clicked now, and the wheel scrolls them.
- A right click below the tabs makes a new tab or group.
- The editor keeps several files open in a tab, has several cursors, replaces, goes to lines, names and brackets, comments, moves, doubles, joins and sorts lines, saves under another name and has a menu.
- Fixed: the edges of the sidebar, panel and document jumped while they were dragged in the window. The programs in the panes hear of the new size once, when the edge is let go.
- Fixed: a bright strip in the shadow below menus, and a stray corner beside them.
- Changes can be filtered with `/` and shown as a tree with `t`. Files of a diff fold with Space, and an open diff keeps up with the files.
- The window: icons for files and folders, room between the sidebar and the terminal, lighter shadows on light themes, lists as high as what they have.
- Pasting a picture gives an agent the path of a file with it, over `ssh` too; files dropped on a pane in `ssh` are copied there.
- Fixed: a quick press and drag missed a thin edge, as the place counted where the pointer was a moment later.
- A box to write agents longer messages in, with files by `@` and commands by `/`: Ctrl-Shift-I.
- GitHub: checks, reviews and conflicts of pull requests in the list and on their page, the one of this branch on top, and several accounts of the GitHub CLI.
- What an agent waits for is shown with it: the command, the file or the question; `prompt` in `ttb agents --json`.
- Double, curly, dotted and dashed underlines, in their own colors.
- The editor marks the lines that differ from git, goes from one change to the next with F7, and puts back what was there.
- UTF-16, UTF-8 with BOM and Windows-1252 files can be edited and stay as they are. `.editorconfig` is followed.
- *Give to Agent* types the file and the selected lines for the agent in the tab.
- *Info* shows the processor and memory of each process.
- Tab completes files and folders in `ssh` panes whose shell says where it is.
- The form of a machine can be tried before it is saved, and stays open when something is wrong. Its menu shows its workspaces and updates ttb there; *Info* says how far away it is.
- Addresses that a table broke over several rows open whole.
- Fixed: on a busy machine the first command of a new tab could stay unsent in PowerShell.
- Fixed: `clear` left pictures on the screen.
- Kitty pictures that programs give by the name of a file or of shared memory (that on Linux only).
- Suggestions prefer what you ran in this folder and leave out commands that failed. Search Everywhere finds actions in every language of the interface.
- Forking a conversation while its agent is in the middle of a turn warns first.
- Fixed: an agent counted as working for as long as an earlier one's "esc to interrupt" was still on the screen.
- Ctrl-G in an open file goes to a line; F3 finds the next one.
- Windows: the window, the server and the command line, with PowerShell, Command Prompt, Git Bash and WSL, the tray, the Credential Manager, Mica and Acrylic, and a zip to install from. [What is different there](https://nathabonfim59.github.io/ttb/windows.html).
- A window on macOS 15 and newer (Apple silicon), with its menu bar, Cmd shortcuts, input methods, the login keychain and `ttb.app`. [What is different there](https://nathabonfim59.github.io/ttb/macos.html).
- Builds and packages for Linux on arm64.
- Tabs with an agent show its letter in its color.
- Pictures in rendered Markdown files, and in issues and pull requests when GitHub hosts them.
- Paths that an agent prints from another folder than the pane's are found and open.
- Ctrl-Shift-Enter in an open file lets it fill the window, and docks it again.
- `font_thicken` draws heavier letters. On macOS a window that isn't opaque blurs what is behind it.
- `ttb server restart` keeps every program in the panes running, on Linux and macOS: the server becomes the new version in place.
- Fixed: after a full-screen program ended, the cursor of a window that was opened meanwhile was on the wrong line.
- Paths are also found in quotes with spaces in them, behind `--option=` or `note:`, with `(10,2)`, `#L10` or `", line 10` after them, and with what `ls -F` adds.
- A click with Ctrl on a path in an `ssh` pane opens it from that machine, or shows the folder there.
- A right click on a path or address offers to open it, to show it in the file manager and to copy it.
- An agent that was stopped with Escape or Ctrl-C in the middle no longer counts as working.
- Ctrl and Shift with a click pick several tabs, to move them to a group or close them together, with one question about all their worktrees.
- Closing what still runs has *Keep it open* as the first answer. A click on the `◆` of a group no longer deletes it.
- Programs hear whether the theme is light or dark (DEC 2031), and its real colors when they ask.
- A split of a tab on another machine, or with a shell you picked, has the same in it; so has a tab that is reopened.
- Tab numbers, *Next Tab* and *Close Tabs Below* go by the order in the sidebar. Repositories with the same name show the folder they are in.
- *Wake Tab*, *Copy Pane Address*. Going left and then right again ends in the pane it began in.
- That an agent is done is told a moment later, and not at all when it goes on.
- Fixed: a worktree was offered for removal although a pane in the background was still in it.
- Fixed: a theme chosen while following the desktop was forgotten.
- Fixed: the settings opened at their last line.
- *Keyboard Shortcuts…* records a shortcut by pressing it, asks before taking it from another action, and gives back one default or all.
- *Settings…* marks what you changed, can show only that, finds settings by their key and shortcuts too, resets one with Ctrl-E, and lists the fonts.
- *Agent Hooks…* in the settings installs, updates and removes the hooks, also on another machine. `ttb hooks ls` shows which are outdated.
- `LaunchAgent:claude` and the like can have a shortcut. *New Agent Tab* knows every agent. A progress bar (OSC 9;4) counts as work.
- Emoji in color, from any of the usual kinds of font. Families, flags, skin tones and letters with several accents stay whole, also when copied.
- Tab completes the values of flags, and branches, `make` targets, `npm` scripts, `cargo` packages, containers, units and hosts.
- Copies to and from other machines run in the background, with a list to follow and cancel them. Files of a remote workspace can be downloaded, and have *Copy as host:path*.
- Files over `ssh` begins in the folder the shell there is in, and has a menu.
- Port forwards take an address to listen on and a note, and can be kept for a saved machine.
- Remote workspaces open in a window of their own. Past sessions show age and branch, and those of the other machine are found.
- `ttb machine install` fetches the right build for another kind of machine.
- `ttb PATH` opens a tab there in the window, or starts one. `ttb new --open`.
- `--group` for `tab new` and `worktree new`; `tab ls` shows the group. Every command that changes something answers with `--json`.
- `ttb ls` says who shows a workspace, `ttb agents` when an agent's hooks are missing, and `pane close` goes on after one that fails.
- `hooks`, `skill` and `server logs` work with `-m`. The skill has two more files, `ttb skill show commands` and `tasks`.
- The log has times, levels (`TTB_LOG`) and three older files.
- Fixed: an agent started after another one in the same pane showed the status of the first.
- The editor selects, copies and cuts, shows line and column, and notices when another program changes the file. Each tab has its own open file.
- The edges of the sidebar, the panel and an open file can be dragged. Widths, and whether the panel is open, are kept.
- Pictures can be looked at closely and moved around, and are known by their content.
- *Open All Changes*: one diff for everything, new files too. Enter on a diff opens the file at that line.
- Search looks in the repositories of every pane and marks what matched. Info has the shell and the changes, and copies.
- Closing names the programs that still run, and asks about files that aren't saved.
- *About*, *Maximize or Restore the Window*, *Cut*.
- At the prompt, a click places the caret, a selection can be replaced, deleted or cut, and Ctrl-Z takes back. fish has the prompt features too.
- Shells over `ssh` say their folder, prompts and exit codes. Saved machines have *Shell Integration* and *Run After Signing In*.
- Ctrl over a link underlines it. Paths broken over several lines open, and `file:12:5` opens at the column.
- A double click takes a wrapped address whole, and Japanese and Chinese by script.
- The folder of a pane is known without shell integration. Notifications by OSC 99.
- Fixed: scrollback over 10,000 lines didn't show, Ctrl-3 to Ctrl-8 sent nothing, Ctrl-0 forgot the configured font size.
- Files can be dragged into the window from other programs, and out of the Files tab.
- *Switch Repository…* on the Changes page, *Set Current Launch Args as Default* for agents.
- Fixed: restarting the server could now and then leave none running, or close the window.
- The GitHub tab works without `gh`, loads in the background, and has labels, more than 50 rows, stacks of pull requests, the files of one with their patches, and a choice of remote. Info links to the branch at GitHub.
- Ctrl-R shows when a command last ran and whether it failed, and puts first what you run often or in this folder. Enter now takes the command to the prompt; Alt-Enter runs it.
- Completions for 107 more programs.
- Search Everywhere finds the past sessions of every agent with hooks.
- *SSH Machines…*: saved machines with a form, defaults, port forwards, and an import from `~/.ssh/config`. `verify_host_keys`.
- *New Worktree Tab…* asks for name, branch and agent. Closing the last tab in a worktree offers to remove it.
- Tabs can hibernate and workspaces stop: their programs end, the rest stays. `ttb tab sleep`, `ttb ws stop`.
- *New Agent Tab*, and forks of an agent's session beside, above or below its pane.
- Search Everywhere puts first what you use most, lists other shells, and has a menu for workspaces and sessions (Ctrl-E).
- An `ssh` tab whose connection failed stays and connects again on Enter; Ctrl-Shift-R does it at any time.
- Ctrl-V pastes at the prompt. `copy_join_wrapped`, and *Copy as Shown* (Ctrl-Alt-C).
- `--config-dir`, `restore_session`. A `config.json` that can't be read is kept as `config.json.corrupt`.
- Changes: menus for files, groups and commits, stash, commit and push in one step, publishing a branch, solving conflicts, and going on with or aborting a merge or rebase.
- The history draws branches in color, filters by message and shows all branches or one. From a commit: cherry-pick, revert, reset, branch.
- Files shows what git says of each file, goes to a file by name, and makes, renames and deletes files. `files_show_hidden` keeps hidden files shown.
- Search looks as you type, with case, whole words and regular expressions, and folds by file.
- The window runs on X11 too.
- ttb updates itself: it finds, fetches and checks a new version, and installs it when you say so. Shells keep running. `ttb update` does it in a terminal.
- *Restart the Server…* in the palette, for the server to follow an update.
- Packages for Debian and Arch, and an entry in the desktop's menu.
- Fixed: a server couldn't be started from a window whose program had been replaced.
- Fixed: the window ended when the pointer was on the very first row while scrolling by pixels.
- The switcher shows the workspaces of other machines and goes there in the same window.
- Passwords for `ssh` can be kept in the keychain of the desktop; `ttb machine forget NAME` takes them out.
- `machine install` and `-m` work with a password too.
- Ligatures and other features of the font: `font_ligatures`, `font_features`.
- Everything around the terminals can have its own font and size: `ui_font_family`, `ui_font_size`.
- A touchpad scrolls by pixels, and a wheel glides.
- Fixed: turning the wheel back while it still glided lost some rows.
- Kitty pictures show in Unicode placeholder cells (as in tmux), beside other pictures, and as animations.
- Programs may copy text (OSC 52) and text or pictures (OSC 5522) once allowed: `program_clipboard` for this machine, `ttb machine clipboard NAME on` for another.
- Shift-Enter or Alt-Enter breaks the line at the prompt, and Enter runs all of it.
- `per_pane_history` gives each pane a history of its own, which goes back to the real one when the pane closes.
- Nushell and PowerShell report their folder, prompt and exit codes.
- Fixed: `wait --until free` could return before a new shell was ready.
- The interface in Chinese, Japanese and Russian (`gui_language`). Search finds the names in both languages.
- Themes can have a gradient or a picture as background, a selection color and an opacity. `.itermcolors` files work as
  themes, and Edit Theme Colors changes one color by color.
- An inbox with the agents that need you and their live terminals (Ctrl-Shift-Y), and a board (Ctrl-Alt-Shift-Y).
- Hooks for eleven more agents, among them OpenCode, Crush, Goose, Grok, Qoder and Pi, and resuming their sessions.
- The status of agents without hooks is read from what they show.
- `-m HOST attach` and `-m HOST window` keep their place when the connection is lost, and connect again.
- A pane that ends at the wrong moment no longer closes the client.
- Ports that programs of a remote workspace listen on come out on this machine by themselves. In an `ssh` tab, the
  Info page forwards them on a key press. Ctrl-click on a `localhost` address of another machine works.
- Files that aren't text can be edited byte by byte, and Ctrl-O shows any file that way.
- Mermaid sequences, states, classes, entities, pies, Gantt charts, mind maps and timelines are drawn too.
- Pictures and Mermaid flowcharts open as such, also inside rendered Markdown.
- Search Everywhere finds past Codex sessions too, and resumes them.
- Tabs can be dragged in the sidebar, and one where something happened while you were elsewhere is marked.
- Panes, and the lines between them, can be dragged; a tab dropped on the panes joins them, and a pane dropped on the
  sidebar gets a tab.
- Tabs can be in a strip on top. Ctrl-Tab shows the recent tabs while Ctrl is held.
- A scrollbar while scrolling, which can be dragged, and a wheel that eases.
- Shortcuts of several keys, like `ctrl-b n`, a prefix of your own, and Alt-1 to 9 within a group.
- A zoomed pane says so, and the zoom stays with its tab.
- Fixed: the window closed on the next key after a mouse was unplugged.
- Fixed: in a terminal, the last column of every line stayed empty.
- Long lines can wrap in the editor (Alt-Z), and a click puts the cursor on the letter.
- Ctrl-click can open files with the system's program or a command of your own.
- Folders of another machine can be deleted with what is in them.
- Pinned groups in the sidebar, by name or for a folder. Groups fold, and tabs and groups have a menu on right click.
- The sidebar can list the running agents instead of the tabs, and puts `ssh` tabs under their machine.
- A tray icon that turns amber when an agent waits for you. Its menu lists the agents, and a click leads to one.
- A click on a notification leads to its pane.
- The theme can follow the system's light and dark setting.
- Every agent tty59 knows is recognized, and your own names for them with `agent_commands`.
- A menu on right click in a pane. A double click takes whole addresses, paths and what is between brackets; Shift-click
  extends a selection; a double click on a tab names it.
- Copy, paste, font size and full screen work from Search Everywhere in the window too.
- Bold and italic text use the font's own bold and italic faces. `font_fallbacks` names further fonts.
- `hooks install` knows Copilot, Kimi and Vibe too, and Kimi and Hermes sessions resume after a restart.
- New settings: shell, starting folder and environment of new panes, the pointer and the wheel, readable bright colors,
  the window at startup, line height, window opacity, blinking cursor and bell. Edits to `config.json` apply at once.
- Go to Workspace 1 to 9, for keys of your own.
- `hooks install all` says so when it finds no agents.
- The editor speaks with language servers that are installed (rust-analyzer, TypeScript, pyright, gopls, clangd and others): errors and warnings, completion, definitions, uses, renaming in the whole project, remedies, formatting and what something is. `editor_lsp` turns it off.
- Ctrl-\ shows the editor in two halves, with one file or two; files in GB18030, GBK and GB2312 are read and written.
- Files of up to 4 GiB open as bytes, a part at a time; searching goes through all of it, and only the bytes you changed are written. The last row says what the bytes at the cursor are as numbers.
- A picture that is shown can be copied, and a file in front saved to the downloads.
- Links that programs write have a faint dotted line before the pointer is there.
- A branch that all tabs of a repository are on is said once, in its head. Workspaces in the switcher have numbers, and Alt-1 to Alt-9 take them.
- `ttb DIR DIR…` opens a tab for each folder. Updates and the GitHub page go through the proxy that macOS or Windows is set to.
- Info says when a shell's integration didn't start. Pi started with `--no-session` isn't resumed.

## 0.1.0 (2026-12-23)

The first release, for Linux.

- Shells, tabs and splits that outlive the window, and a layout that survives a reboot.
- A client for any terminal and a Wayland window, with kitty and sixel pictures and kitty's keyboard protocol.
- Search Everywhere; a sidebar by repository; a panel with processes, files, search, git changes and GitHub.
- A small editor with undo, diffs and rendered markdown.
- Suggestions, colors and completion at the prompt in bash and zsh.
- Commands for scripts and coding agents, live agent status, a skill, and a git worktree per task.
- Other machines over `ssh`: saved machines, port forwarding, files over SFTP, and ttb59 on the far side.

Not there yet: macOS, Windows and X11, reconnecting, languages other than English. The README has the list.
