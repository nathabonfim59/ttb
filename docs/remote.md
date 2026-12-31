# Connect with SSH

ttb uses your own `ssh`, so keys, agents and `~/.ssh/config` work as they do elsewhere.

## Connect

In Search Everywhere, type `me@host`, `me@host:2222` or the name of a machine you saved or have in `~/.ssh/config`. This
opens `ssh` in a new tab.

```sh
ttb machine add devbox me@10.0.0.5:2222 -- -J jump   # what follows -- are options for ssh
ttb machine ls
ttb machine rm devbox
```

They are kept in `~/.config/ttb/servers.json`.

## Machines in your Tailscale network

With the module *Tailscale* on, under *Modules* in the settings, its page lists the other machines of your network. Those where
an SSH server answers are also in *New Tab With…* and Search Everywhere. The first time, ttb asks for your user name there. It
then saves the machine and connects.

*no ssh* means that nothing answers on port 22: turn on the SSH server of that machine. One that is *offline* is switched off or
not connected to Tailscale.

## Save a machine

**SSH Machines…** in Search Everywhere opens *Remote machines* in the settings: the saved machines, and below them what
holds for all connections. A click on a machine opens its page with [its ports](ports.md#ports-of-a-machine). *Edit…* there
has the form: address, key, jump host, proxy, how to sign in and more. *More* connects, duplicates and deletes. *Every
Machine* holds the ports and options that all of them share, and *Import from ~/.ssh/config…* brings in what is there.

![Remote machines in the settings: devbox is connected and one of its ports isn't open; Every Machine has one port. Below are rows to add a machine or to import them, and the settings for all connections.](assets/manual/machines-light.webp "Remote machines")

**Edit or Save This SSH Machine…** in the menu of an `ssh` tab opens the form for where you are.

The form begins with what most machines need, and *More options* (Ctrl-O) has the rest. *Test* (Ctrl-T) in the form
tries the machine before you save it, on a connection of its own: it says how long signing in took, or what stopped it.
Everything is kept as options for `ssh` in `servers.json`; passwords are never in it.

The key can be picked from `~/.ssh` with Left and Right in the form. *Password* and *Passphrase of the Key* there are
hidden while you type; Ctrl-R shows them. They go to the keychain, as [below](#passwords), and a password is only ever
given to that machine, not to a jump host. *Test* tries what is on the screen, before anything is saved.

![The form of a machine: name, host, user, port, password, key, jump host and more, with the buttons Test and Save.](assets/manual/form-light.webp "The form of a machine.")

## The shell there

ttb starts your login shell there (bash, zsh or fish) with the same additions as here, so a tab over `ssh` shows its
folder and exit codes and has the prompt features. The scripts go into a temporary folder that is gone once the shell
has read them. A command, a tunnel or a `RemoteCommand` of your own stays as it is. For a device whose `ssh` only
accepts a plain login, set *Shell Integration* to `no` in the machine's form. *Run After Signing In* is a line that the
shell there runs first.

## Passwords

When `ssh` needs a password or the passphrase of a key, ttb asks for it and offers to keep it in the keychain of your
desktop (GNOME Keyring, KWallet, KeePassXC: whatever provides the Secret Service). From then on it is used without
asking, also by `ttb -m devbox …`. If it turns out wrong, you are asked again. Codes that work only once are never kept,
and nothing is written to a file.

```sh
ttb machine forget devbox      # takes out what was kept for it; `machine rm` does that too
```

An `ssh` you type yourself in a shell is left alone. This needs OpenSSH 8.4 or newer.

## When it doesn't connect

When the connection of an `ssh` tab fails, the tab stays: Enter connects again and Ctrl-D closes it. Ctrl-Shift-R
connects anew at any time.

- *Test* in the form shows what `ssh` said. If you see `Permission denied`, the key or the password is wrong; look at
  *User* too.
- If `ssh NAME` in a shell fails as well, the reason is in your `ssh` setup and not in ttb.
- *there is no keychain here*: your desktop has none that ttb can use. You are asked for the password each time, or use
  a key.

`ssh` checks the keys of machines as it always does. `{"verify_host_keys": false}` turns that off, which lets anyone in
between pretend to be the machine.
