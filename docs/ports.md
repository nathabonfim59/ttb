# Ports

A web server on another machine listens over there. A forward makes its port one of this computer, so that your browser
reaches it. It works the other way round too: programs on that machine can reach one that runs here.

## In a remote workspace

Start a server on `:3000` in a remote workspace (`ttb -m devbox attach`) and it is at `http://localhost:3000` here too,
or on another number when 3000 is taken. The status line says which. It is let go of when the program ends. The setting
*Forward ports of remote workspaces* switches this off.

![A remote workspace on devbox: python3 shop.py runs in the pane and answers requests. The Info page lists 3000 → localhost:3000, and the status line says where it is.](assets/manual/port-there-light.webp "The server runs on devbox. The status line says where it is here.")

## In an ssh tab

In a tab that runs `ssh`, nothing is forwarded by itself. The Info page of the panel (Ctrl-B `i`) lists what listens
over there. In both cases, these keys work on it:

| Key | |
|---|---|
| Enter | open the port in the browser, forwarding it first if needed |
| `f` | forward a port |
| `+` | add a port with a form |
| Space, `x` | switch off and on, remove |
| `s` | [save it to the machine](#ports-of-a-machine), or stop saving it |
| `m` | the menu, as with a right click |
| `y` | copy the address that works from here |

![The Info page of an ssh tab: ports 3000 and 5432 of devbox are forwarded, in green, and others that listen there are listed below.](assets/manual/port-ssh-light.webp "An ssh tab with two forwards, in green. The others only listen over there.")

*Add a Port…* on the same page opens a form. *Bring Here* is for what runs over there, *Take There* for what runs on this
computer, and *SOCKS Proxy* sends out through that machine what uses it. One port is enough, the other side has the same,
and the line below says what will happen. The first field takes the short forms as well: `8080:3000`, `8080:db:5432`,
`R 9000:3000` for a port over there that leads to 3000 here, `D 1080` for a proxy.

![The form New Port for devbox with Bring Here, port 15432 here, port 5432 there and the note database. Save to the Machine is at no.](assets/manual/port-form-light.webp "Port 5432 over there becomes 15432 here.")

Ctrl-click on a `localhost` address that a program over there printed forwards its port and opens it. All of these
listen on this machine only (`127.0.0.1`), unless you put another address first: `0.0.0.0:8080:localhost:3000` lets
others in your network use it. Two forwards can have the
same port here as long as only one of them is on.

## Ports of a machine

A port that is saved to a [machine](remote.md#save-a-machine) opens with every connection to it: that of a remote
workspace and that of an `ssh` tab. So a model that runs on your computer, or its browser, is there for the programs on
devbox as soon as you are.

Right-click a port on the Info page and choose *Save to devbox*. *Ports to devbox* lists what goes there, *Ports from
devbox* what comes from there.

![The Info page with 11434 → devbox:11434 under Ports to devbox and a menu on it: Stop Saving, Show in Settings, Edit…, Turn Off and Remove.](assets/manual/port-menu-light.webp "A port of this computer that devbox reaches, and its menu.")

*Remote machines* in the settings lists all machines, whether you are connected and whether one of their ports isn't open.
A click on one opens its page, where ports are added, changed and switched off without being removed:

![The page of devbox in the settings: ports 11434 and 9222 go from this computer to devbox, db:5432 and 8025 come from there. Below 8025 it says in red that the port is taken on this computer.](assets/manual/machine-light.webp "The ports of devbox. Something else has 8025 here, so that one waits.")

- The page *Every Machine* has ports that all saved machines get. One of them can be switched off for a single machine.
- A saved port keeps its number. When that is taken, the page and the panel say so, and ttb tries again every few seconds.
- When several windows or tabs are connected to a machine, one of them has the port. Another one takes over when it ends.
- What you change holds at once, in the connections that are there.
- The machine has to be a saved one. For another, *Save Machine and Port…* in the menu saves both.

## From the command line

```sh
ttb machine ports devbox                       # what is saved, and whether it is open
ttb machine ports devbox add R 11434           # 11434 of this computer for devbox
ttb machine ports devbox add 8080:80 --note Shop
ttb machine ports devbox off 11434             # also on, and rm to remove it
ttb machine ports --every add R 9222           # for every saved machine
```

`R` is for ports of this computer; without it they come from the machine. `R 9000:3000` makes 9000 over there lead to 3000
here.

`ttb machine forward devbox 3000 R 11434` forwards ports without saving them, until you press Ctrl-C.

## When the page doesn't open

- *port … is taken by the forward to …*: another forward has that number here. Switch that off with Space, or give this
  one another number, such as `8081:3000`.
- The program over there has to be running: the Info page lists what listens.
- A forward needs the connection of its tab. When that has ended, connect again and switch it on, or save it with `s`.
- *port … is taken on devbox, or not allowed there*: something over there has that number, or `AllowTcpForwarding` in the
  settings of its SSH server is off. After a lost connection it can take a moment until the server lets go of the port.
