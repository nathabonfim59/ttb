"""A stand-in for a coding agent, for scripts/sweep.sh. `full` has the mouse and copies by itself when the button is let
go; `plain` prints below the shell and clears everything to draw it again now and then."""
import base64, os, re, select, subprocess, sys, termios, time, tty

how = sys.argv[1]
out = lambda s: (sys.stdout.write(s), sys.stdout.flush())
end = time.time() + 25
if how == "full":
    old = termios.tcgetattr(0)
    tty.setraw(0)
    out("\x1b[?1049h\x1b[?1000h\x1b[?1002h\x1b[?1006h\x1b[2J\x1b[Hanswer of the agent")
    try:
        while time.time() < end:
            if not select.select([0], [], [], 0.1)[0]:
                continue
            got = os.read(0, 4096).decode("utf-8", "replace")
            if "q" in got:
                break
            if re.search(r"\x1b\[<0;\d+;\d+m", got):
                subprocess.run(["wl-copy", "from the agent"], timeout=5)
    finally:
        out("\x1b[?1006l\x1b[?1002l\x1b[?1000l\x1b[?1049l")
        termios.tcsetattr(0, termios.TCSADRAIN, old)
elif how == "osc":
    out("\x1b]52;c;" + base64.b64encode(b"by the sequence").decode() + "\x07")
else:
    # Forty lines, and on the third second all of them again after everything was cleared.
    page = "".join("line %02d of it\r\n" % i for i in range(40))
    out("\x1b[2J\x1b[3J\x1b[H" + page)
    open(sys.argv[2], "w").close()
    while os.path.exists(sys.argv[2]) and time.time() < end:
        time.sleep(0.05)
    out("\x1b[2J\x1b[3J\x1b[H" + page)
    time.sleep(1.5)
