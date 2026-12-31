# Tabs and panes

`ttb` opens the workspace in this terminal, `ttb window` in a window of its own. A server in the background owns the
shells: closing either leaves them running.

With the tray icon on, closing the window by its frame leaves the icon: it still says which agents need you, and a click
opens the window again. *Close Window (shells keep running)*, Ctrl-Shift-Q, closes both.

A **workspace** has **tabs**, a tab has one or more **panes**, and each pane is a shell.

## Open and close tabs

**New Tab With…**, on a right click on the `+` or below the tabs, offers your other shells, saved machines and the
agents you used last. **Recently Closed Tabs…** lists what can be reopened.

Tabs are in the sidebar, or with `tab_bar_position` set to `top` in a strip above the panes. In both a middle click
closes a tab, a double click names it and a right click has the rest.

A new tab starts in the folder of the pane you were in; `working_directory` in the [settings](all-settings.md) changes
that. In a group it starts in the folder of the last tab of the group instead, unless *New tabs start in the folder of
their group* is off. Ctrl-Shift-T opens one, and **Reopen Closed Tab**, Alt-Shift-T, brings back the last one you closed, with its
splits and folders.

Closing asks only when something would be lost: a program that still runs, or a file with unsaved changes. The first
answer is *Keep it open*. *Ask before closing* in the settings makes it always ask, or never.

## Go to a tab by its number

Hold Alt in the window, Cmd on a Mac, and the first nine tabs show their numbers. Alt-1 to Alt-9 go there. While the
sidebar lists *Agents*, these are counted instead.

![The sidebar with Alt held: each of the first tabs has its number on a small key.](assets/manual/numbers-light.webp "While Alt is held, each tab shows its number.")

With many tabs in many projects, turn on *Alt-1 to 9 count within a group, Alt-Shift goes to groups* in the settings,
*Shortcuts*. It is `tab_group_shortcuts` in the [settings file](all-settings.md).

| With it on, the key | goes to |
|---|---|
| Alt-1 … Alt-9 | a tab of the group you are in |
| Alt-Shift-1 … Alt-Shift-9 | a group; its number shows at the end of its header while both are held |

![The sidebar with Alt and Shift held: the header of each group has its number on a small key.](assets/manual/numbers-groups-light.webp "With Alt and Shift held, the groups show theirs.")

## Split a tab

Ctrl-Shift-D puts a new shell to the right, Ctrl-Alt-Shift-D below. In a tab that is on another machine, or runs a shell
that you picked, the new pane has the same.

![A tab with three panes: a shell at the left, tests above a server's log at the right.](assets/manual/split-light.webp "One tab, three shells.")

- Alt and an arrow go to the pane on that side. Going left and then right again ends where you began.
- Ctrl-B and Shift with `H` `J` `K` `L`, or Ctrl and an arrow, move the edge. With the mouse, drag the line.
- *Swap Pane Next* and *Swap Pane Previous*, Ctrl-B `}` and `{`, trade places.
- *Zoom Pane*, Ctrl-Shift-Enter, lets one pane fill the tab. The others go on behind it.

## Scroll back

A scrollbar shows at a pane's right edge while you scroll; drag it to go anywhere in the scrollback. A zoomed pane says
so in its corner, and a click there brings the others back.

Shift-PageUp and Shift-PageDown go by pages. Typing goes back to the end. A pane keeps 10,000 lines, which
`scrollback_limit` changes for new panes, and *Clear Scrollback* empties. To look for something in it, see
[Find anything](search.md#in-the-scrollback).

## Dragging

- Drag the line between two panes to give one of them more room.
- In the window, a pane shows a small button with three dots in the middle of its top row when the pointer rests near there for half a second: drag the pane by it. Before that a press selects the text there. With
  Alt held, drag from anywhere in the pane, which works in a terminal too.
- What you drag goes with the pointer as a small card, and Escape puts it back. The place it would land is tinted. Beside a pane it joins that row or column; in a pane's middle the two trade places;
  at the outer edge it gets that whole side.
- Drag the edge of the sidebar, the panel or an open file to make it wider; the width is kept. A double click on the
  edge goes back to the usual width, and for a file from half to two thirds to a third.
- Drop a pane on the sidebar and it gets a tab of its own. Drag a tab from the sidebar over the panes and it becomes
  part of the tab you see. Nothing restarts.
- To put a tab or a pane into another tab, hold it over that tab's name in the sidebar, or in the strip on top, for
  three seconds. That tab opens and the place is tinted: let go to take it, or drag on to the side of a pane you want.
  Escape brings back the tab you were in.

![A pane is dragged: a small card goes with the pointer, and the lower half of the left pane is tinted.](assets/manual/drag-pane-light.webp "The pane would land in the tinted place, below the first one.")

![The tab Coupon rounding is dragged into the open tab Dev server, whose right half is tinted.](assets/manual/drag-tab-light.webp "Held over Dev server until it opened, the tab would become its right half.")

Without dragging, *Move Split to New Tab*, Ctrl-B `!`, *Move Split to Another Tab…* and *Move Tab into a Split…* in
Search Everywhere do the same. They are in the menus of a pane and of a tab too.

## Workspaces

**New Workspace…**, Ctrl-Shift-N, asks for a name and makes up one of two words if you give none. **Switch Workspace…**,
Ctrl-Shift-O, lists them, and those of [other machines](remote-workspaces.md) with them. *Rename Workspace…* and *Delete
Workspace…* are in Search Everywhere; deleting one ends its shells.

![The list of workspaces over the window: website, writing and New Workspace.](assets/manual/workspaces-light.webp "Switch Workspace… lists the others. The one you are in isn't there.")

A window shows one workspace. **New Window** in Search Everywhere opens another with a new workspace. **Open Workspace in Another Window** opens a second window, and so does Ctrl-Enter on
a row of *Switch Workspace…*, also for one on another machine, for a machine to connect to and for a new workspace. [Another key](keys.md#change-them) can do it: the action
is *Open the Workspace Picked in Another Window*. The same workspace is
[in use in one place at a time](remote-workspaces.md#one-workspace-two-computers).

## Hibernate

**Hibernate Tab** in Search Everywhere or a tab's menu ends the programs of a tab and keeps its place, folder and what
it showed. The sidebar marks it `z`; opening it, or typing into it with `ttb send`, starts its shells again, and an
agent goes on with its session. It asks first when something is running. **Stop Workspace…** does that to a whole
workspace.

This frees memory without losing your place. On the command line it is `ttb tab sleep @3` and `ttb ws stop NAME`.
