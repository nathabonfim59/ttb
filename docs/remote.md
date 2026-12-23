# Other machines

ttb59 uses your own `ssh`, so keys, agents and `~/.ssh/config` work as they do elsewhere.

## Connect

In Search Everywhere, type `me@host`, `me@host:2222` or the name of a machine you saved or have in
`~/.ssh/config`. This opens `ssh` in a new tab.

```sh
ttb59 machine add devbox me@10.0.0.5:2222 -- -J jump   # what follows -- are options for ssh
ttb59 machine ls
ttb59 machine rm devbox
```

They are kept in `~/.config/ttb59/servers.json`. Passwords are never stored.

## Files

In a pane that is in `ssh`, the Files page of the panel (Ctrl-Shift-E, or Ctrl-B `e`) shows the other
machine. Enter opens a folder, or a file up to 4 MB in the editor; Ctrl-S saves it back.

| Key | |
|---|---|
| `d` / `u` | download to `~/Downloads` / upload; a tab shows how far it is, Ctrl-C ends it |
| `m`, `o`, `x` | rename, change permissions, delete after you type yes |
| `n`, `N` | new file, new folder |
| `y`, `Y` | copy the path, or `host:path` |
| `~`, `.`, `r` | home folder, hidden files, read again |

Tabs opened from Search Everywhere share their connection, so a password is asked once. For an `ssh` you
typed yourself, Files needs a key or an agent. Only empty folders can be deleted.

## ttb59 on the other machine

Shells that outlive the connection need ttb59 there too. It takes a key, because these commands can't ask
for a password:

```sh
ttb59 machine install devbox     # copies this binary; both must be the same kind of machine
ttb59 -m devbox attach           # any command works with -m
ttb59 machine forward devbox 3000 8080:80
```

When the connection is lost, `attach` and `window` keep showing what was there and try again until the
machine answers. The shells on it were never interrupted.
