# When it doesn't work

Start with this; it says whether a server runs, which version, where the settings are, and which agents have hooks:

```sh
ttb doctor
```

## It doesn't open

| It says | |
|---|---|
| *there is no display for a window here* | you are in a plain console or in `ssh`. `ttb` shows the workspace in the terminal |
| *already inside a ttb pane* | you are in one already. `ttb window` opens another window |
| *no server is running* | `ttb server start`, or just `ttb` |
| *no TrueType monospace font found* | install one, or name a file in `TTB_FONT` |
| *must be a directory only you can open* | the folder for the socket has the wrong rights: `chmod 700` on it |

## Something looks wrong

- **After an update:** the server may still be the old version. Choose *Restart the Server…*; on Linux and macOS your
  programs go on.
- **Settings are gone:** see [when a setting does nothing](settings.md#when-a-setting-does-nothing).
- **Terminals have the wrong size, or don't take keys:** the workspace is
  [in use elsewhere](remote-workspaces.md#one-workspace-two-computers). *Take Back* brings it here.
- **No tray icon on GNOME:** it needs the AppIndicator extension.

## Look by subject

- [Suggestions and completion are missing](prompt.md#if-it-isnt-there)
- [A key does nothing](keys.md#a-key-does-nothing)
- [An agent's status is wrong](hooks.md#check-that-it-works)
- [A machine doesn't connect](remote.md#when-it-doesnt-connect)
- [A forwarded port doesn't open](ports.md#when-the-page-doesnt-open)
- [Git refuses something](changes.md#when-something-is-in-the-way)
- [An update fails](update.md#when-it-doesnt-update)
- [The phone doesn't get in](phone.md#when-it-doesnt-work)

## The log

`ttb server logs` prints the end of the server's log and where it is, with a crash if there was one; three older logs
lie beside it.

`TTB_LOG=debug` before the server starts writes down every request by name, `TTB_LOG=off` nothing. What you type and
what programs print is never in it, but folders are: read it before you pass it on.

## Report it

*Report an Issue* in Search Everywhere opens the [list of problems](https://github.com/nathabonfim59/ttb/issues). Say
what you did, what happened, and add what `ttb version` and `ttb doctor` print. *About ttb* copies the version.

To try without your settings, start with an empty folder for them, in a terminal outside of ttb. The shells you have go
on:

```sh
TTB_CONFIG_DIR=$(mktemp -d) TTB_SOCKET=$(mktemp -d)/s ttb
```
