# Issues and pull requests: polish audit

December 2026. 1280 x 800, Dark and Light: the list, its search, the menus, a failure, the page of an
issue and of a pull request, a comment being written. Measured against GitHub's own list and Linear.
Contrast: 4.5:1 for text, 3:1 for parts that aren't text; the colors are those of the theme and their
test holds them to it.

![Before: 1 a cut title, 2 the sign against the field, 3 a third line apart from its row, 4 a description that runs into the checks, 5 a heading that looks like a link, 6 "1 files", 7 an action that is in the menu as well.](issues-before.jpg)

| | Before | After |
|---|---|---|
| Typography | 7 | 8 |
| Spacing | 6 | 8 |
| Consistency | 6 | 8 |
| Hierarchy | 6 | 8 |
| Words | 7 | 9 |

## Fixed

| | Was | Is |
|---|---|---|
| 1 Titles | cut on one line, while there was room below | two lines, parted between words; the second line is 19 high (`client/roomy.blood`, `MIDDLE_HIGH`) |
| 2 Search field | the sign outside and against its edge, a marked row sticking out behind | the sign inside, as on top of a box; an edge in the accent when it is picked (`client/issues.blood`) |
| 3 State of a pull request | a third line with a gap, its mark in two pieces | in the second line, in its color, before who and when (`client/github.blood`) |
| A failure | a third line, and *Retry* | in place of the second line, whole, and *Retry* |
| Details of a row | cut in the middle of a word: "1 comment ·…" | left out whole from the end |
| 4 Page of a pull request | the description went on in the list of checks | below a heading of its own |
| 5 Comments | headings underlined as links are | bold only |
| 6 Words | "1 files"; nothing where a description is missing | "1 file"; "No description" |
| 7 Header of the page | *Web* there and in the menu; *Next comment* without any | only in the menu; only with comments |
| Files of a pull request | no sign, another left edge | the sign of a file, its path cut in the middle |

## Chosen, not to be "fixed"

- *Issues / Pulls* and *Open / Closed* are both always there: two choices stand beside each other (DESIGN.md).
- The menu has a field on top like every other menu.
- The names of labels have no color: color is a state.

## Open

- Behind an open box, rows of the panel that it covers in part start a few pixels off. S (also in `window.md`)
- A page is text in cells, so its headings differ by weight and line, not by size. L
