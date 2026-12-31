# ttb on the other machine

Shells that outlive the connection need ttb there too:

```sh
ttb machine install devbox     # puts this version in ~/.local/bin there
ttb -m devbox attach           # any command works with -m
ttb machine forward devbox 3000 8080:80
```

If the other machine is of the same kind, it gets a copy of this program. Otherwise the release of the same version is
fetched here, checked, and sent over; that works for the systems a release has.

`~/.local/bin` doesn't have to be in the `PATH` over there. To update it later, run `ttb machine install` again.

## Workspaces over there

The switcher (Ctrl-Shift-O, or Ctrl-B `w`) lists the workspaces of this computer and of every machine where you used
ttb, each with the name of its machine. Enter shows it in the same window; the status line says where you are. *New
Workspace on devbox* makes one there. On a machine seen for the first time you compare its key first, and where ttb is
missing you are asked whether to install it: that writes `~/.local/bin/ttb` and nothing else.

The row on top has the machines, with a dot for how each is doing. Left and Right look at one at a time, as does its
name after an `@` and a space (`@devbox `); Backspace goes back to all. A machine that isn't connected has a row to
connect. Ctrl-Enter instead of Enter does any of this in a new window, also on a machine in Search Everywhere; a password is asked for in the one you are in.
*Open Workspace on Machine…* in Search Everywhere begins with the machine.

*Open Workspace in Another Window* works there too, on the connection that is there already: it ends when the first
window lets go of it, and the second then connects by itself. Search Everywhere finds the past agent sessions of the
machine you are on.

A machine's menu in *SSH Machines…* shows only its workspaces, and installs or updates ttb there. *Info* says how long a
message to the machine and back takes.

The machines are asked when you open the switcher, for at most 20 seconds and without questions. What a machine had last
time shows until it answers. One that can't be reached says why. The connection made for this stays for two minutes, so
that opening one of these workspaces doesn't sign in again; on Windows, `ssh` can't do that. Where your configuration
has a `ControlPath`, that is used instead.

## One workspace, two computers

A workspace is in use in one place at a time: its terminals have the size they have there, and only what is typed there
reaches them. Opening it somewhere else takes it over. The window or terminal that had it then says where it is in use,
and *Take Back* (a click, or Enter) brings it back, at once in the right size.

Nothing else moves it, except that a window closed on the machine of the workspace leaves it to the one that waits. A
computer that lost its connection and finds it again gets its workspace back only if nobody took it in the meantime, so
two computers never pull it back and forth. This needs ttb after 0.2.2 on both computers and on the machine with the
workspace; an older one still changes the size whenever its own window does.

## When the connection is lost

When the connection is lost, `attach` and `window` keep showing what was there and try again until the machine answers.
The shells on it were never interrupted.

It tries at once, which is enough when only the server there was restarted, then after about one second, two, five, and
every fifteen. After the first attempt that fails, a box says why, and has what you can do:

![A box over a remote workspace: the connection to devbox is lost, with the reason and the answers Wait, Back to This Computer and Try Now.](assets/manual/lost-light.webp "What was there stays in sight.")

- *Try Now* doesn't wait for the next attempt, and asks for a password if one is needed. The attempts in between never
  ask: they use your keys and the keychain.
- *Back to This Computer* shows the workspaces here.
- *Wait* puts the box away, to read what was there. Any key or a click brings it back.

In a terminal, Ctrl-C leaves.

## When a machine has another key

A machine that was set up again has a new key, and `ssh` refuses it, since it can't tell that from someone who sits in
between. ttb says so and offers *Replace Key…*, which shows the known key and the new one:

![A question that shows the known key and the new key of devbox, with the answers Cancel and Replace Key.](assets/manual/lost-replace-light.webp "Both keys, before anything changes.")

Compare the new one with the machine's own, which `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub` prints there, and
replace the key only if they are the same. Then ttb takes that key and no other. The file of known keys as it was stays
beside it as `known_hosts.old`. The same question comes when you open a workspace on such a machine.

*the other machine has an older ttb* appears when something needs a newer one there: install it again and restart its
server with `ttb server restart` on that machine.
