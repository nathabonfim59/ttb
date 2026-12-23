#!/usr/bin/env python3
"""Copies a file with OSC 5522 and prints what the terminal says. Usage: copier.py FILE MIME [ID]"""
import base64, os, re, select, sys, termios, time, tty
data, mime = open(sys.argv[1], "rb").read(), base64.b64encode(sys.argv[2].encode()).decode()
name = sys.argv[3] if len(sys.argv) > 3 else "x1"
send = lambda s: sys.stdout.write("\x1b]5522;" + s + "\x1b\\")
old = termios.tcgetattr(0)
said = b""
try:
    tty.setraw(0)
    send(f"type=write:id={name}")
    for i in range(0, len(data), 4096):
        send(f"type=wdata:id={name}:mime={mime};" + base64.b64encode(data[i:i + 4096]).decode())
    send(f"type=wdata:id={name}")
    sys.stdout.flush()
    until = time.monotonic() + 6
    while time.monotonic() < until and not said.endswith(b"\x1b\\"):
        if select.select([0], [], [], 0.2)[0]:
            said += os.read(0, 4096)
finally:
    termios.tcsetattr(0, termios.TCSADRAIN, old)
found = re.search(rb"status=(\w+):id=" + name.encode(), said)
print("copy says", found.group(1).decode() if found else said)
