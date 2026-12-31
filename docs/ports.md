# Ports

A web server on another machine listens over there. A forward makes its port one of this computer, so that your browser
reaches it.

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
| `+` | any other forward: `8080:3000`, `8080:db:5432`, `R 9000:3000` from there to here, `D 1080` for a SOCKS proxy |
| Space, `x` | switch off and on, remove |
| `s` | keep it: opens with every connection to that saved machine |
| `y` | copy the address that works from here |

![The Info page of an ssh tab: ports 3000 and 5432 of devbox are forwarded, in green, and others that listen there are listed below.](assets/manual/port-ssh-light.webp "An ssh tab with two forwards, in green. The others only listen over there.")

*Add a Forward…* on the same page opens a form for those who don't know the short forms. A port is enough; it leads to
the same number there.

![The form Port Forward with Bring Here, port 15432, the target localhost:5432 and the note database.](assets/manual/port-form-light.webp "Port 5432 over there becomes 15432 here.")

Ctrl-click on a `localhost` address that a program over there printed forwards its port and opens it. All of these
listen on this machine only (`127.0.0.1`), unless you put another address first: `0.0.0.0:8080:localhost:3000` lets
others in your network use it. What follows a `#` says what it is for: `8080:3000 # the shop`. Two forwards can have the
same port here as long as only one of them is on.

## From the command line

```sh
ttb machine forward devbox 3000 8080:80
```

This makes `localhost:3000` here lead to 3000 there, and 8080 to 80. It runs until you press Ctrl-C.

## When the page doesn't open

- *port … is taken by the forward to …*: another forward has that number here. Switch that off with Space, or give this
  one another number, such as `8081:3000`.
- The program over there has to be running: the Info page lists what listens.
- A forward needs the connection of its tab. When that has ended, connect again and switch it on, or keep it with `s`.
