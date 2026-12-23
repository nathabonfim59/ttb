"""A pointer for the checks: moves and presses in a wlroots compositor.
Usage: pointer.py WIDTH HEIGHT, then lines on stdin: "to X Y", "down", "up", "sleep SECONDS"."""
import os, socket, struct, sys, time

w, h = int(sys.argv[1]), int(sys.argv[2])
s = socket.socket(socket.AF_UNIX)
s.connect(os.path.join(os.environ["XDG_RUNTIME_DIR"], os.environ["WAYLAND_DISPLAY"]))
s.settimeout(5)


def send(obj, op, body=b""):
    s.sendall(struct.pack("<IHH", obj, op, 8 + len(body)) + body)


send(1, 1, struct.pack("<I", 2))  # the registry
send(1, 0, struct.pack("<I", 3))  # an answer once everything was listed
buf, done, made = b"", False, False
while not done:
    buf += s.recv(65536)
    while len(buf) >= 8:
        obj, op, size = struct.unpack("<IHH", buf[:8])
        if len(buf) < size:
            break
        body, buf = buf[8:size], buf[size:]
        if obj == 2 and op == 0:
            name, n = struct.unpack("<II", body[:8])
            iface = body[8:8 + n]
            if iface == b"zwlr_virtual_pointer_manager_v1\0":
                send(2, 0, struct.pack("<II", name, n) + iface.ljust((n + 3) // 4 * 4, b"\0") + struct.pack("<II", 1, 4))
                made = True
        done = done or obj == 3
if not made:
    sys.exit("the compositor has no virtual pointers")
send(4, 0, struct.pack("<II", 0, 5))


def now():
    return int(time.monotonic() * 1000) & 0xFFFFFFFF


for line in sys.stdin:
    f = line.split()
    if f[0] == "sleep":
        time.sleep(float(f[1]))
        continue
    if f[0] == "to":
        send(5, 1, struct.pack("<IIIII", now(), int(f[1]), int(f[2]), w, h))
    elif f[0] in ("wheel", "slide"):
        # A notch of a wheel is 15 of these; a finger moves by as much as it likes.
        by = int(float(f[1]) * 256 * (15 if f[0] == "wheel" else 1))
        send(5, 5, struct.pack("<I", f[0] == "slide"))
        send(5, 7 if f[0] == "wheel" else 3, struct.pack("<IIi", now(), 0, by) + (struct.pack("<i", int(f[1])) if f[0] == "wheel" else b""))
    else:
        send(5, 2, struct.pack("<III", now(), 0x110, f[0] == "down"))
    send(5, 4)
    time.sleep(0.08)
