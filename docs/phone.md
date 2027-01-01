# On the phone

`ttb phone` turns the browser of a phone or tablet into a client of this computer: your workspaces, panes and agents,
with files, changes and GitHub beside them. Nothing comes from an app store, but it can be
[installed like an app](#as-an-app), with notifications when an agent needs you. It runs until you end it with Ctrl-C. The
app is in English.

```sh
ttb phone
```

It shows a QR code and the address in it. The code in the address pairs one device, works once and for ten minutes;
Enter shows a new one.

![The page Pair this device with the code filled in and a button Pair.](assets/manual/phone-pair-light.webp "The code comes with the address.")

![The list of tabs. An agent that needs you is named on top.](assets/manual/phone-list-light.webp "Who needs you is on top.")

![A pane with the question of an agent, a row of keys and a box for a message.](assets/manual/phone-pane-light.webp "A pane, with keys that a phone lacks.")

## Getting there

By itself the page is only there for programs on this computer, so a phone needs a way in. Good ones encrypt what goes
over the network and let only your devices in:

- **Tailscale** joins your own devices into a private network, and encrypts what goes between them. With its HTTPS the
  page can be installed. See [below](#with-tailscale).
- **Another VPN with a proxy**: give the address that the phone finds it by, `ttb phone --url https://NAME.EXAMPLE`, so
  that the QR code has it.
- **ssh**: with an ssh app on the phone, forward port 5959 to `127.0.0.1:5959` and open `http://127.0.0.1:5959` there.
- **The network at home**: `ttb phone --listen 192.168.1.5`, with this computer's address there. This isn't encrypted:
  whoever can listen in that network can read along and take the device's key, and with that type in your terminals.
  Only do it in a network where you trust everybody.

`--port N` takes another port than 5959. `ttb -m HOST phone` shows the workspaces of another machine.

## With Tailscale

1. Turn on *Tailscale* in the settings, on the page *Modules*. A page *Tailscale* appears at the left.
2. If Tailscale isn't installed or not logged in, that page has the button for it. Install it on the phone as well, and use
   the same account on both.
3. To install the page as an app, turn on *MagicDNS* and *HTTPS Certificates* once, on the page *DNS* of Tailscale's admin
   console. Without them everything else works.
4. *Connect a Phone…* shows the QR code. Point the phone's camera at it.

The page is then only there for devices of your Tailscale network, not in the network at home. It stays on until you turn it
off there or close the window. To keep it on without a window, run this in a tab:

```sh
ttb phone --tailscale
```

With HTTPS on, `tailscale serve` hands the page out as `https://NAME.TAILNET.ts.net:5959` for as long as ttb runs it. The
certificate for that puts the name of this computer and of your Tailscale network into a public list, as every
certificate does; the page itself stays private.

*Paired phones* on the same page lists who can get in; press one to forget it.

## As an app

Over HTTPS the page can be installed. It then has its own icon and no bars of a browser, and it opens without a connection
too, to say that there is none.

- **Android, and Chrome or Edge anywhere:** *Settings*, then *Install as an App…*.
- **iPhone and iPad:** press *Share* in Safari and choose *Add to Home Screen*. Do that before you pair: an app on the Home
  Screen starts with nothing of what Safari knows, so type the code there. For a device that is paired in Safari already,
  *Settings* and *Add a Device…* show another code.

**Notifications** are off at first. *Settings* has a switch for when an agent needs you, another for when a turn is done, and
*Send One to Try*. They also come when the app is closed, as long as `ttb phone` runs and can reach the internet. One
waits eight seconds, so that what you answer at the computer stays quiet, and a device that has the app open gets none.

A notification travels through the service of the browser's maker, as all of them do. It is empty: the phone asks this
computer what happened, so nobody in between learns it. Without a way to this computer it only says that an agent has news.

On Android, *Share* in other apps offers ttb as well, and gives a text or a link to one of your agents.

## Agents

![The inbox with a card. In it the question, the end of the terminal, keys to answer and a box for a reply.](assets/manual/phone-inbox-light.webp "Answered without leaving the inbox.")

*Inbox* has the agents that need you first, then those that are done. Press a card to see the end of its terminal and answer
right there, with a key or a message. *Dealt With* puts it away. *Board* shows the same agents by status.

In the tab of an agent there is a box for a whole message, which stays until you send it, also when the app closes. `@`
offers files of the project and `/` the commands of the agent. The paper clip sends a picture or a file to this computer
and puts its path into the message. *⋯* has *Have It Review the Changes* and *Fork Agent Session*.

## Terminals

- A pane is shown in its colors, with what was above it when you scroll up. Text can be selected as anywhere else.
- In a shell each letter goes there as you type it, with the suggestions of the keyboard. The button at the left switches to a
  box for a whole line, and back.
- The row of keys has those a phone lacks. Ctrl, Alt and Shift count for the next key, arrows repeat while you hold
  them. *Edit keys* at its end picks and orders them, also with text of your own such as `git status`.
- A tap clicks in programs that take the mouse, such as `htop` and `lazygit`, and a finger scrolls in them. Two fingers change
  the size of the text.
- A pane takes the size of the screen when no window shows it. The button with the four corners does it in any case, until you
  leave the tab or press it again.
- *⋯* finds text in the scrollback, lists recent commands, splits, swaps and closes panes, and shows processes and ports.
- A swipe along the top goes to the next pane or tab.

Tabs can be opened with a shell or an agent, in a worktree, in another folder or on another machine, and can be renamed,
grouped, put to sleep, closed and reopened.

## Files, changes and GitHub

![The page Changes with a message, staged files and the others.](assets/manual/phone-changes-light.webp "Stage, commit and push.")

- **Files** shows the folder of the pane you were in. Text has colors, Markdown is laid out, pictures are shown. The pencil
  edits; when another program changed the file meanwhile, it asks before it writes. Files can be made, renamed, deleted,
  saved to the device and brought from it.
- **Changes** stages, unstages and discards files, commits, pushes and pulls, and switches branches. The clock opens the
  history.
- **GitHub** lists pull requests and issues, with their comments, checks and changes, through `gh` on this computer. It is in the
  menu *⋯*, and so are the worktrees.
- **Search everywhere**, the magnifier, finds tabs, actions, past sessions and files.

## On a tablet

![The tabs at the left, a terminal in the middle and the changes at the right.](assets/manual/phone-tablet-light.webp "Held sideways, all of it is there.")

From 760 pixels on, the list of tabs stays at the left and all panes of a tab are there at once; drag the line between them.
Files, changes and the other pages open beside the terminals when the tablet is held sideways, and in their place when it
is upright. A keyboard works as in a terminal, and Ctrl+Shift+P searches everywhere.

## Who gets in

A paired device can do what you can do in a terminal here. Each has a key of its own; this computer keeps only a hash of
it, in `phones.json` in the state folder.

```sh
ttb phone ls
ttb phone rm "iPhone"
```

*Settings* in the app lists the devices as well, forgets them, and shows a code for one more. Forgetting works at once, also
while the page is open. After five wrong codes the code is no longer good.

There are no servers of ours in between and the page loads nothing from elsewhere. What is in the terminals is never kept
on the device.

## When it doesn't work

- **The page doesn't open:** without `--listen` or a way in from above, only this computer reaches it. Try
  `http://127.0.0.1:5959` here first.
- **The code isn't taken:** it works for one device and for ten minutes. Press Enter in the terminal for a new one.
- **It can't be installed, and notifications can't be turned on:** the address has to begin with `https://`. With Tailscale,
  `ttb phone --tailscale` says what is missing. An iPhone has notifications only in the app on the Home Screen.
- **The phone was paired and isn't any more:** somebody ran `ttb phone rm`, or the browser forgot the key, as private
  windows do. Pair it again.
- **The page stops:** it is there as long as `ttb phone` runs. Start it in a tab of ttb, and it outlives the window.
