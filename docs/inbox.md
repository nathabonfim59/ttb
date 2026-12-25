# Inbox and board

With several agents at work, the question is who needs you. The inbox answers it.

Ctrl-Shift-Y, or Ctrl-B `A`, shows the agents of the workspace instead of its tabs, with the live terminal of the one
picked. Those that wait for you come first, the longest wait on top, then finished turns you have not seen. **Other
agents** has the rest. Ctrl-Alt-Shift-Y, or Ctrl-B `B`, shows the same agents as a board with the columns Waiting,
Working, Done, Idle and Exited.

![The inbox: Currency column waits for a permission, Webhook retries is done. The question of the first is at the right.](assets/manual/inbox-light.webp "The inbox: one agent asks for a permission, one is done.")

## Work through it

1. Ctrl-Shift-Y opens it. The agent that has waited longest is on top, and its terminal is at the right.
2. Enter lets you type there. Answer its question.
3. Ctrl-Shift-U goes to the next one that needs you.
4. When nobody is left, Esc or Ctrl-Shift-Y goes back to the tabs.

An agent with hooks that waits for a permission shows what it asks for: the command, the file or the question.
`ttb agents --json` has it as `prompt`.

In a terminal of the inbox, Esc goes back to the list, so it does not reach the agent. Ctrl-Shift-U goes to the next
agent that needs you. In the inbox it also marks the one you leave as dealt with. The right end of the status line says
who needs you, or how many do; a click there opens the inbox. `open_in_inbox` in the settings starts with it.

## Keys

| Key | Does |
| --- | --- |
| Up, Down, `j`, `k` | another agent |
| Left, Right, `h`, `l` | another column of the board |
| Enter | type in its terminal; on the board, open it in the inbox |
| Esc | back to the list; from the list, back to the tabs |
| `[`, `]` | another project: the groups of the sidebar |
| `/` | search titles, agents, projects and questions |
| `m`, or Ctrl-Alt-Shift-U | you dealt with this one; it comes back when something new happens |
| `o` | show or fold the other agents |
| `b` | the board and back |

![The board with the columns Waiting, Working, Done, Idle and Exited.](assets/manual/board-light.webp "The same agents on the board.")

## An agent isn't there

- It shows only the agents of this workspace. Those of another one are in its own inbox.
- An agent that has to be started by a wrapper with another name isn't recognized. `agent_commands` in the settings
  gives such a name: `{"cc": "claude"}`.
- One that waits but isn't on top has no [hooks](hooks.md), and its screen didn't look like a question.
