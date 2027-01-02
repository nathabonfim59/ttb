# How ttb looks and behaves

The rules for everything ttb paints around the terminals. They follow the
[design system of Hex](https://github.com/anomalyco/hex/blob/HEAD/docs/design-system.md) (MIT), fitted to a
terminal: ttb has themes of its own choosing, every list works from the keyboard, and the terminals come first.

All sizes, distances, corners and tints are in [`client/look.blood`](client/look.blood), and all colors are made from
the theme in `tint` of [`gui/skin.blood`](gui/skin.blood). A number that is needed anew gets a name there. No other
file has a color or a length of its own.

## Principles

1. **The terminals are the content.** Everything else is frame: darker, quieter, and gone when it isn't needed.
2. **Tone before lines.** What belongs together lies on one surface. A line only separates rows of one card, or two terminals.
3. **One main action.** At most one button on a screen is filled with the accent. States aren't actions.
4. **Color means something.** The accent marks focus, what is chosen or on, and the main action. Green, yellow and red are states, and always come
   with a sign, a letter or a word.
5. **See it, press it.** A few choices stand beside each other and are pressed directly. More of them open a list. Nothing
   has to be pressed again and again to go through its values.
6. **Keyboard and pointer are equal.** What can be pressed can be reached with the arrow keys and Enter. Esc goes back one
   step, never two.

## Surfaces

From the back to the front:

| Surface | Dark theme | Light theme | What is on it |
|---|---|---|---|
| Frame | background with 6 % of the accent, then 42 % to black | background, 6 % to tone | sidebar, panel, status row, tabs on top, pages of the settings |
| Sheet | background | background | terminals, open files |
| Box | 5 % to tone | background | Search Everywhere, menus, settings, forms |
| Card | 9 % to tone | 3 % to tone | groups of settings |

The sheet has round corners, a fine edge, and 6 px of frame at its free sides. *Round frame around the terminals* turns that
off: then a single line is all there is between the terminals and what is beside them. When a theme's background is black
already, nothing is deeper, so its frame is a little brighter instead. Only boxes have a shadow. What is behind a box
steps back, except behind a menu at the pointer.

## Color

Everything comes from the theme. *Tone* is its text color with 45 % of its accent: surfaces and lines are mixed with it, so
that they have the hue of the theme and aren't gray. A test holds every built-in theme to the contrasts below.

| Role | Made from | At least |
|---|---|---|
| Text | the theme's text | 4.5:1 |
| Muted: headings, details, signs | 76 % to text | 4.5:1 |
| Marked row | the theme's `selection`, or 24 % to the accent; weaker where text on it would be hard to read | 4.5:1 for the text on it |
| Button | 9 % to tone, edge 24 % | |
| Main button | accent, with the background or the text color on it, whichever reads better; the text color where neither does | 4.5:1 |
| Edge of a field, a switch that is off | 45 % to tone | 3:1 |
| Edge of the field in use, a switch that is on | accent, or 52 % to text where the accent is too weak | 3:1 |
| Marks: the sign of the page in use, a changed setting, news | accent, with some of the text color where it is too weak | 3:1 |
| Tile of a group | accent, or the color chosen for it, made clear the same way | 3:1 |
| Changed line of a diff / the words that changed in it | 14 % / 37 % to the theme's red or green | 4.5:1 for all code on it, which moves towards the text color where it has to |
| Lines between commits | the main branch muted, the branch in use the accent, others the theme's magenta and cyan in turn; red, green and yellow stay for states | 3:1 |
| Line between rows / between terminals | 13 % / 17 % to tone | |

## Text

The font of the system. Three sizes: 18 for what is typed into Search Everywhere, 14 for names, 12 for headings and
details. Headings are small, bold and muted: they name what follows and don't compete with it. Bold in a list means
"look here", such as an agent that waits. Text that doesn't fit ends with "…". Numbers and keys end at the same place in
every row.

## Rows

| Row | Height |
|---|---|
| List, tab, file | 32 |
| Result of a search | 36 |
| Setting with its explanation | 60 |
| Heading | 30 |
| Between groups | 10 |
| Field on top of a box | 52 |
| Buttons and switches | 26 and 16 |

What is below each other begins and ends at the same place: the edge of a field, button, switch or tab stands where the text
above and below it does, not the text inside of it. Only the mark of a row reaches further. A test holds the panel, the page
of all commits and the boxes to that.

A control stands in the middle of its row, also when the row has two lines. The mark of a row stays 6 px clear of its list, and 4 px clear of the edge of its card. Rows answer to the pointer at
once, without a fade.

In a list of commits the lines come first, two cells for each branch, and never break between rows. A dot is a commit,
a hollow one isn't on both sides yet. Names of branches and tags stand in a frame before the age; there is one at most,
with `+2` for the others, so that the message keeps its place.

The page of all commits is written like the panel and not like a file: rows of 32 px, the list first and what is known of
the commit picked beside it from 96 columns on, below it otherwise. A day stands above its commits when there are many a
day; else each has its own date. Lines take only as many lanes as the rows that show need.

## Corners

What lies inside something round is less round by its distance from the edge: a box or card has 8, a row or button in it
4, what slides in a switch 2, a key 4. Only dots are circles, and only the grip of a pane has ends like one.

## Controls

| For | Use |
|---|---|
| On or off | a switch, at the end of the row |
| Two or three choices, in a form any number | all of them beside each other; the one in use lies on top. In a form without room for all, the first ones and the one in use, and *More…* opens the list |
| More choices, a theme, a font | the value with an arrow; it opens a list that starts at the one in use. Esc goes back to where it was opened, as picking does |
| A number or text | the value as a button; Enter asks for a new one |
| Something to do | a button with a verb; in the header of a file a small muted word without a surface, in that of the panel a sign with a tooltip; words stay where something is saved, committed or lost |
| Files that are open | tabs: the one in front is part of the page, one that is only previewed is slanted; a line of 1 px between two in the back, one of 2 px in the accent where a dragged one lands |
| Something dragged | a card like the one at a sign beside the pointer, with its letter, tile or sign, its name, and after an arrow where it goes when that has another name; a line of 2 px in the accent between the rows or tabs where it lands, an edge of 2 px in the accent around a group or folder that takes it, and a tint on panes. Where nothing would happen there is only the card. A tab that something is held over for 3 seconds opens, has that edge around its name, and shows the tint on its panes |
| Taking hold of a pane | a plain button 18 px high with three dots and ends that are half circles, eight tenths opaque as it lies over text, in the middle of its top row, once the pointer rested near there for half a second, so that the text can be selected; it takes the states of a button and is gone once the pane is moved |
| What the status bar says | each in a place of its own, so that a problem's text beside its count moves nothing; a notice goes after 8 seconds, but waits while the pointer is on it or the window is in the back |
| Choosing files for a commit | a box of 15 px before the name: empty, ticked, or a dash for a part; those of folders and headings stand for all below them. The word for what a click does is on its card |
| A text of several lines | a field with an edge that grows from 3 rows to 10; Enter makes a new line and Ctrl-Enter sends it, with a button below that says what will happen |
| A question that has to be answered | a box with what is asked as its title, one line of what comes of it, and the answers as buttons, never a list to search or a word to type |
| A line to type, or several fields | *Cancel* and a button with the verb at the right end, what else can be done at the left; choices that fit stand beside each other |
| Something that failed | what was said, in red below the button that was pressed, 3 lines of it and a line that opens the rest; what was typed stays |
| Something that loads | nothing for 800 ms, then *Loading…* |
| Views of the panel | a strip of 42 px on the right edge with a sign for each in a box of 32 px; the one shown is lit, a number is a pill in its corner: in the accent for changed files, gray for worktrees that can go, as that is no call to do it |
| Agents of a worktree | one letter in a cap for each kind, at the end of the row, with how many as a small pill on its upper right corner when there are several |
| The rest of a word that is typed | a menu right under the word, in the font of the text; nothing is marked at first |
| A question that came by itself | a notice in the lower right corner: what it is about, one filled button, an arrow with the other answers, and *Not Now*. It takes no keys, dims nothing, takes no click in its first half second and goes away |
| Many fields | the ones that most people need, and *More options* |

## States

Whatever can be clicked shows that the pointer is on it, and that it is pressed: buttons, tabs, signs, words that act and
the status bar. Pressed lasts while the button is down and the pointer is still there. Each state is a step of at least
1.1 in contrast from the one before it, and its text keeps 4.5, in every theme; a test holds that.

| Button | At rest | For |
|---|---|---|
| Main | filled with the accent | what one most likely came to do, one in each place |
| Plain | a faint surface with an edge | everything else |
| Quiet | no box; the pointer brings one | headers, signs, words in a list |
| Loss | red text, more red under the pointer | what can't be undone: *Discard*, *Delete*, *Close anyway* |

Each key is a small cap of its own, 20 px high with a thicker lower edge, and what it does stands beside it: in menus at
the end of the row, in lines of hints, on empty pages and in the settings, where a dash says there is none. Keys pressed
one after the other have *then* between them. A terminal shows the letters alone.

While the key for it is held, the number that goes to a tab, a group or an agent is such a cap too. It stands where the dot,
the letter or the sign of its row was and leaves the mark of the row as it is. Only in a tab on top without a letter does
the name make room for it; no tab gets wider.

A sign without a word says its name and keys on a small card when the pointer has rested on it for half a second, and the
next one at once. It is 6 px below its sign, or above it where there is no room, and 8 px clear of the edges of the
window. A press or a key puts it away.

What the keys are on has a ring of 2 px a little off from it, and only after a key was used. It never looks like the
pointer. What would do nothing now is dimmer and doesn't answer; a main button has no
accent then, and its card says why.

In a question the ring is there from the start, as it shows what Enter does. That is the answer that keeps things as they
are whenever another one loses something, and Esc always gives that one. What loses something is red and stands apart from a
main button. Answers that don't fit beside each other are below each other. Letters do nothing, and a click beside a question
or a form neither answers it nor throws away what was typed.

Only what asks for an answer dims the window. A menu, a notice or a card at the pointer doesn't.

A value reads as words: "When busy", never `when-busy`; a language is written in itself.

## Settings

Settings are grouped by what someone wants to decide, not by how they are stored. A group is a card with its name
above. Each row has a name and one short line that says what changes. Typing searches all pages at once.

## Words

Sentences as people say them, without exclamation marks. Menus use "…" when they ask for more. An empty list says so and
what to do. A mistake says what went wrong and what is still safe.

## The site

The pages in `docs/` follow the same rules, so that the site and the program look like one thing: a frame with the sidebar
and a status bar, one round sheet with the text, muted small headings, caps for keys, cards, and one main action at a time.
`docs/assets/site.css` has the sizes and makes its colors the way `gui/skin.blood` does. The themes in the site's status
bar and its signs are those of the program: `.github/workflows/site.yml` brings them over when `client/theme.blood` or
`client/look.blood` changes on main.

Pictures are of the real program with made-up projects, each in dark and light: `scripts/site-pictures.sh`,
`scripts/far-pictures.sh`, `scripts/work-pictures.sh`,
`scripts/tab-pictures.sh`, `scripts/fork-pictures.sh`, `scripts/port-pictures.sh`, `scripts/diff-pictures.sh` and `scripts/docs-pictures.sh` take them. After a change to how something looks, take them again.

## Checking a change

Look at it: `scripts/looks.sh bin/ttb pictures dark` and `light` take a picture of every screen. Check the smallest
window, a long name, an empty list, the marked row, and the pointer over it.
