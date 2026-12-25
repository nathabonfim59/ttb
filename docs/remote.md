# Other machines

ttb uses your own `ssh`, so keys, agents and `~/.ssh/config` work as they do elsewhere.

## Connect

In Search Everywhere, type `me@host`, `me@host:2222` or the name of a machine you saved or have in
`~/.ssh/config`. This opens `ssh` in a new tab.

```sh
ttb machine add devbox me@10.0.0.5:2222 -- -J jump   # what follows -- are options for ssh
ttb machine ls
ttb machine rm devbox
```

They are kept in `~/.config/ttb/servers.json`.

**SSH Machines…** in Search Everywhere or the settings lists saved machines, with a form for each: address, key, jump
host, proxy, how to sign in and more. *Defaults for Every Machine* holds what isn't set there. It also adds and removes
port forwards that open with the connection, and imports what `~/.ssh/config` has. **Edit or Save This SSH Machine…** in
the menu of an `ssh` tab opens the form for where you are. The form begins with what most machines need, and *More
options* (Ctrl-O) has the rest. *Test* (Ctrl-T) in the form tries the machine before you save it, on a connection of its
own: it says how long signing in took, or what stopped it. Everything is kept as options for `ssh` in `servers.json`;
passwords are never in it.

![The saved machines build, devbox and shop-server, and rows to add one or to import them from the configuration of ssh.](assets/manual/machines-light.webp "SSH Machines…")

![The form of a machine: name, host, user, port, password, key, jump host and more, with the buttons Test and Save.](assets/manual/form-light.webp "The form of a machine.")

`ssh` checks the keys of machines as it always does. `{"verify_host_keys": false}` turns that off, which lets anyone in
between pretend to be the machine.

When the connection of an `ssh` tab fails, the tab stays: Enter connects again and Ctrl-D closes it. Ctrl-Shift-R connects
anew at any time.

The key can be picked from `~/.ssh` with Left and Right in the form. *Password* and *Passphrase of the Key* there are
hidden while you type; Ctrl-R shows them. They go to the keychain, as [below](#passwords), and a password is only ever
given to that machine, not to a jump host. *Test* tries what is on the screen, before anything is saved.

### The shell there

ttb starts your login shell there (bash, zsh or fish) with the same additions as here, so a tab over `ssh` shows its
folder and exit codes and has the prompt features. The scripts go into a temporary folder that is gone once the shell has read
them. A command, a tunnel or a `RemoteCommand` of your own stays as it is. For a device whose `ssh` only accepts a plain login,
set *Shell Integration* to `no` in the machine's form. *Run After Signing In* is a line that the shell there runs first.

## Passwords

When `ssh` needs a password or the passphrase of a key, ttb asks for it and offers to keep it in the
keychain of your desktop (GNOME Keyring, KWallet, KeePassXC: whatever provides the Secret Service). From then
on it is used without asking, also by `ttb -m devbox …`. If it turns out wrong, you are asked again. Codes that
work only once are never kept, and nothing is written to a file.

```sh
ttb machine forget devbox      # takes out what was kept for it; `machine rm` does that too
```

An `ssh` you type yourself in a shell is left alone. This needs OpenSSH 8.4 or newer.

## Files

In a pane that is in `ssh`, the Files page of the panel (Ctrl-Shift-E, or Ctrl-B `e`) shows the other
machine. Enter opens a folder, or a file up to 4 MB in the editor; Ctrl-S saves it back.

| Key | |
|---|---|
| `d` / `u` | download to `~/Downloads` / upload |
| `t` | transfers: how far each is, and Enter to cancel one |
| `m`, `o`, `x` | rename, change permissions, delete after you type yes |
| `n`, `N` | new file, new folder |
| `y`, `Y` | copy the path, or `host:path` |
| `g`, `~` | the folder the shell is in, the home folder |
| `.`, `r` | hidden files, read again |
| `,` or a right click | all of this as a menu |

Tab completes files and folders there, when the shell says which folder it is in.

Transfers go on in the background, also when you close the window. An upload gets its name only once it is complete, and a
download never replaces a file.

In a remote workspace, where Files shows the other machine anyway, `d` downloads a file or folder and `Y` copies `host:path`.

Tabs opened from Search Everywhere share their connection, so a password is asked once. For an `ssh` you
typed yourself, Files needs a key or an agent. Deleting a folder deletes everything in it, except what its links lead to.

## Copying from there

When a program on another machine wants to put text (OSC 52, OSC 5522) or a PNG, JPEG, GIF or WebP picture
(OSC 5522) of up to 16 MiB on the clipboard here, a notice in the lower right corner says which machine it is
and what it would copy. *Allow in This Tab* copies it, and what comes from there later, until the window closes.
The arrow beside it has more:

- *Allow Once* copies only this.
- *Always Allow on This Machine* is kept, also for a machine that wasn't saved, which it then is.
- *Don't Ask Again in This Tab* refuses without asking.

![A notice in the lower right corner: devbox wants to copy to your clipboard, with the first line of the text and the buttons Allow in This Tab, an arrow and Not Now.](assets/manual/asking-light.webp "A program on devbox wants to copy two lines.")

The notice takes no keys and goes away after 20 seconds. In a terminal without a mouse, *Answer a Request to
Copy…* in Search Everywhere opens the same choices. To take an answer back, set *Its Programs May Copy Here*
where you edit the machine, or use the command:

```sh
ttb machine clipboard devbox off
```

Without your answer nothing is copied, because anything that prints to the terminal could then replace what you
copied. The program hears `DONE`, `EPERM` when it isn't allowed yet, also while the notice asks, `EINVAL` when the data isn't what it
says, and `ENOSYS` when nobody shows the pane, or for a picture in a terminal instead of a window.
[copier.py](https://github.com/nathabonfim59/ttb/blob/main/scripts/copier.py) is a small program that
does this. What is on the clipboard here can't be read from there.

## Ports

Start a server on `:3000` in a remote workspace (`ttb -m devbox attach`) and it is at
`http://localhost:3000` here too, or on another number when 3000 is taken. The status line says which. It
is let go of when the program ends. The setting *Forward ports of remote workspaces* switches this off.

In a tab that runs `ssh`, nothing is forwarded by itself. The Info page of the panel (Ctrl-B `i`) lists what
listens over there. In both cases, these keys work on it:

| Key | |
|---|---|
| Enter | open the port in the browser, forwarding it first if needed |
| `f` | forward a port |
| `+` | any other forward: `8080:3000`, `8080:db:5432`, `R 9000:3000` from there to here, `D 1080` for a SOCKS proxy |
| Space, `x` | switch off and on, remove |
| `s` | keep it: opens with every connection to that saved machine |
| `y` | copy the address that works from here |

Ctrl-click on a `localhost` address that a program over there printed forwards its port and opens it. All
of these listen on this machine only (`127.0.0.1`), unless you put another address first: `0.0.0.0:8080:localhost:3000`
lets others in your network use it. What follows a `#` says what it is for: `8080:3000 # the shop`. Two forwards can
have the same port here as long as only one of them is on.

## ttb on the other machine

Shells that outlive the connection need ttb there too:

```sh
ttb machine install devbox     # puts this version in ~/.local/bin there
ttb -m devbox attach           # any command works with -m
ttb machine forward devbox 3000 8080:80
```

If the other machine is of the same kind, it gets a copy of this program. Otherwise the release of the same version is
fetched here, checked, and sent over; that works for the systems a release has.

### Workspaces over there

The switcher (Ctrl-Shift-O, or Ctrl-B `w`) lists the workspaces of this computer and of every machine where you
used ttb, each with the name of its machine. Enter shows it in the same window; the status line says where you
are. *New Workspace on devbox* makes one there. On a machine seen for the first time you compare its key first, and
where ttb is missing you are asked whether to install it: that writes `~/.local/bin/ttb` and nothing else.

The row on top has the machines, with a dot for how each is doing. Left and Right look at one at a time, as does its name
after an `@` and a space (`@devbox `); Backspace goes back to all. A machine that isn't connected has a row to connect.
*Open Workspace on Machine…* in Search Everywhere begins with the machine.

*Open Workspace in Another Window* works there too, on the connection that is there already: it ends when the first
window lets go of it, and the second then connects by itself. Search Everywhere finds the past agent sessions of the machine you are on.

A machine's menu in *SSH Machines…* shows only its workspaces, and installs or updates ttb there. *Info* says how long a
message to the machine and back takes.

The machines are asked when you open the switcher, for at most 20 seconds and without questions. What a machine had last time shows until it answers. One that can't be
reached says why.

#### One workspace, two computers

A workspace is in use in one place at a time: its terminals have the size they have there, and only what is typed there
reaches them. Opening it somewhere else takes it over. The window or terminal that had it then says where it is in use,
and *Take Back* (a click, or Enter) brings it back, at once in the right size.

Nothing else moves it, except that a window closed on the machine of the workspace leaves it to the one that waits.
A computer that lost its connection and finds it again gets its workspace back only if nobody took it in the meantime,
so two computers never pull it back and forth. This needs ttb after 0.2.2 on both computers and on the machine with the
workspace; an older one still changes the size whenever its own window does.

When the connection is lost, `attach` and `window` keep showing what was there and try again until the
machine answers. The shells on it were never interrupted.
