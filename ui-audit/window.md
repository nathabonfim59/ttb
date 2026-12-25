# The window: polish audit

December 2026, after the redesign. 1280 x 800 and the smallest window, Dark and Light, all screens of
`scripts/looks.sh`. Contrast: 4.5:1 for text, 3:1 for parts that aren't text.

## Fixed

| | Was | Is |
|---|---|---|
| Diff | the marked line was a white and teal bar | 18 % to the accent behind it, its colors stay |
| Editor | comments in the theme's bright black, below 4.5:1 in some themes | steps towards the text until it is 4.5:1 |
| Header of a file | position and hints as bold as the name | muted, 12; only the name is bold |
| File tabs | a bold name ran over the line beside it | room for the wider letters |
| Header of the panel | actions had the same surface as the tab in use | small muted words without a surface |
| Inbox, Kanban | dots and times at the edge of the marked row, headings against the tabs | one more cell inside, a gap below the tabs |
| Kanban | "Idle 0", "Exited 0" | no count where there is nothing; counts at the end |
| Search Everywhere | *pane* gave *New Tab* first | names with a word that begins so come first |
| Message to an agent | five equal buttons, one in a smaller size | *Send* is the main one, all of one size |
| Settings | controls beside the name | in the middle of the row |
| Sizes | "4 M" | "4 MB" |

## Open

- The list of SSH machines has its actions (*Add a Machine…*) directly below the machines, without a gap. S
- Behind an open box, rows of the panel that it covers in part start a few pixels off. S
- "Other agents (1)" has its count in the text, unlike the headings above it. S
- The numbers of a process (share, memory, id) have no names. S

## Chosen, not to be "fixed"

- Marked rows, lines and the frame have the hue of the theme's accent, instead of neutral gray.
- Corners stay at 4 and 8.
