# A terminal workbench whose shells outlive its windows

ttb59 keeps your shells in a background server. Close the window and they go on running; open it again,
in a window or in any terminal, and everything is where you left it.

```sh
ttb59            # open the workspace in this terminal
ttb59 window     # or in a window of its own
```

It has tabs, splits and workspaces, a panel with files, git changes and GitHub, and commands that let
scripts and coding agents open panes, type into them and wait for the result. It is one binary for Linux, macOS and Windows,
written in [Blood](https://blood-lang.org).

This is an early release. macOS and Windows come with the version after 0.1.0.

- [Install](install.md)
- [On macOS](macos.md): its own keys and the app
- [On Windows](windows.md): setting it up, shells and WSL
- [Using it](using.md): keys, the prompt and the panel
- [Settings](settings.md): every setting, your own keys and themes
- [Coding agents and scripts](agents.md)
- [Other machines](remote.md): `ssh`, files over SFTP, and ttb59 on the far side
- [On the phone](phone.md): your panes in the browser of a phone
