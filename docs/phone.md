# On the phone

`ttb phone` lets a phone or tablet work in the panes of this computer, in its browser. Nothing has to be installed
there. It runs until you end it with Ctrl-C. The page on the phone is in English.

```sh
ttb phone
```

It shows a QR code and the address in it. The code in the address pairs one device, works once and for ten minutes;
Enter shows a new one.

![The page Pair this device with the code filled in and a button Pair.](assets/manual/phone-pair-light.webp "The code comes with the address.")

![The list of tabs. The one whose agent needs you is on top.](assets/manual/phone-list-light.webp "Who needs you is on top.")

![A pane with the question of an agent, a row of keys and a line to type in.](assets/manual/phone-pane-light.webp "A pane, with keys that a phone lacks.")

## Getting there

By itself the page is only there for programs on this computer, so a phone needs a way in. Good ones encrypt what goes
over the network and let only your devices in:

- **Tailscale** joins your own devices into a private network, and encrypts what goes between them. See
  [below](#with-tailscale).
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
3. *Connect a Phone…* shows the QR code. Point the phone's camera at it.

The page is then only there for devices of your Tailscale network, not in the network at home. It stays on until you turn it
off there or close the window. To keep it on without a window, run this in a tab:

```sh
ttb phone --tailscale
```

*Paired phones* on the same page lists who can get in; press one to forget it.

## What it does

- All workspaces with their tabs, those whose agent needs you on top. *New tab* opens one.
- A pane as it is, in its colors, with what was above it when you scroll up. Text can be selected as anywhere else.
- A line to type in. Enter on its keyboard sends; several lines are pasted as one.
- Keys a phone doesn't have: Esc, Tab, arrows, Ctrl for the next letter. *Edit keys* at the end of the row picks others.
- A tap clicks in programs that take the mouse, such as `htop` and `lazygit`.
- *Fit to this screen* gives the pane the size of the phone, until you leave it or give the size back.
- *Files* and *Changes* of the pane's folder, to read.

## Who gets in

A paired device can do what you can do in a terminal here. Each has a key of its own; this computer keeps only a hash of
it, in `phones.json` in the state folder.

```sh
ttb phone ls
ttb phone rm "iPhone"
```

`rm` works at once, also while the page is open. After five wrong codes the code is no longer good.

There are no servers of ours in between and the page loads nothing from elsewhere. Notifications don't reach a phone
that has the page closed.

## When it doesn't work

- **The page doesn't open:** without `--listen` or a way in from above, only this computer reaches it. Try
  `http://127.0.0.1:5959` here first.
- **The code isn't taken:** it works for one device and for ten minutes. Press Enter in the terminal for a new one.
- **The phone was paired and isn't any more:** somebody ran `ttb phone rm`, or the browser forgot the key, as private
  windows do. Pair it again.
- **The page stops:** it is there as long as `ttb phone` runs. Start it in a tab of ttb, and it outlives the window.
