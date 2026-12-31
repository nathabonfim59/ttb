# The sidebar

Tabs are listed under the repository they are in, and `ssh` tabs under their machine. Tabs outside any repository come
last.

A tab with an agent has the first letter of its name, X for Codex: in the window in gray at the end, in a terminal in
front, always in the same color for the same agent.

Where a row had to shorten a name, a card beside the pointer says it in full. The row under the pointer has a faint
tint, and the pointer itself is a hand where a click does something and arrows over an edge that can be pulled.

![The menu of a tab: rename, move to group, copy the folder, split, close and more.](assets/manual/menu-light.webp "A right click on a tab.")

Ctrl-Shift-B, or Ctrl-B `b`, hides and shows the sidebar. Its width is changed at its edge. To have the tabs in a strip
on top instead, set *Tabs* to *top* in the settings, *Tabs and panes*.

## What the marks mean

| Mark | |
|---|---|
| a dot and a letter | a coding agent, and [how it is doing](agents.md#see-how-they-are-doing) |
| `•` | something happened there while you were elsewhere: a bell, a command that ended, an agent that is done or asks |
| `z` | the tab [hibernates](tabs.md#hibernate) |
| `+5 −1` | lines added and removed in its checkout since the last commit |
| `◆` | a [pinned group](#pinned-groups) |

*Mark as Unread* in the menu of a tab sets the `•` by hand, as a reminder.

## Work with several tabs

Ctrl and a click pick more tabs, Shift and a click all up to there; a right click on them moves or closes them together.

- Click a header to fold its group, and the `+` at its end to open a tab there.
- A click on the `+5 −1` of a tab shows all its changes in one diff. When all tabs of a group are on one branch, the
  window says it once below the group's name, and a click on it does the same.
- Drag a tab over the upper half of another to put it before that one, over the lower half to put it after. A line
  shows where it lands, and Escape puts it back. Held over a tab for three seconds, it goes [into a
  split](tabs.md#dragging) of that one. Middle click closes a tab.
- Right click on a tab or a header for the rest: rename, move to a group, copy the folder, mark as unread. Below the
  tabs a right click offers a new tab or group.
- **Terminal** and **Agents** at the bottom switch between all tabs and only the running agents. A click on an agent
  shows its pane alone; zoom (Ctrl-B z) brings the others back.

Menus open at the pointer. Rows of every menu can be clicked; a click beside a menu closes it. Hints like `^S save` can
be clicked too; the window draws each key as a cap. Menus there show which keys do the same.

Entries that belong together stand together in a menu, what deletes is red and last, and the row it is for stays
marked. A short menu has no field: just type, and it appears. Home and End go to the first and the last entry.

## Pinned groups

A pinned group has a `◆`, stands above the others and stays when it is empty. Every window onto the workspace shows the
same ones.

- **New Group…** in Search Everywhere makes one by name. Drag tabs onto it, or use **Move Tab to Group…**.
- **Open Folder as Group…** makes one for a folder, and so does **Pin as Group** in the menu of a repository's header.
  Tabs whose folder is inside join by themselves; with folders inside each other, the deepest one wins.
- A tab only leaves a group when you take it out: drag it onto a tab or header below the pinned groups.
- **Color…** in the menu of its header changes the color of the `◆`: one of the theme's, or any other, like `#7fb4ca`.
  *Colors of groups* in the settings turns the colors off and on.
  *Mark of groups* shows it as a square, a bar at the left edge, a fill of the row or a line under the name.
- Drag a header past another group to change the order. *Delete Group* in its menu keeps its tabs open.

*Move to Group…* in the menu of a tab has *No group* to take it out again. *Set Folder…* in the menu of a group changes
the folder whose tabs join it.

A script or an agent does all this with [`ttb group`](commands.md#arrange), also when no window is open:

```sh
ttb group new api --color blue --tab @7   # a group with a tab in it
ttb tab group @9 api                      # another tab goes in
```

## Screen readers

The window tells the screen reader of the system what is in it: Orca on Linux, VoiceOver on macOS, Narrator and NVDA on
Windows. Tabs, the rows of panels, menus and Search Everywhere, the fields of forms and the buttons have names and can
be pressed. Of an open file it hears the line with the cursor, of the terminal the whole screen. On Linux it also hears
what programs write as it comes. What is hidden in a form, like a password, is given as a number of characters.

Nothing of this is worked out until something asks for it. On Linux that is when the desktop says a reader is on; to see
it without one, `scripts/reader.py tree` prints what a reader finds.

In a terminal the terminal's own support counts, since ttb is text there.
