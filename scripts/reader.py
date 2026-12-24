"""A screen reader's view of ttb59 on Linux: python3 reader.py tree|press NAME|focus SECONDS

`tree` prints everything it finds, `press` does the action of the first thing of a name, and `focus`
prints what gets the focus for a while."""
import sys, time
import gi
gi.require_version("Atspi", "2.0")
from gi.repository import Atspi, GLib

Atspi.init()


def app():
    for _ in range(40):
        desk = Atspi.get_desktop(0)
        for i in range(desk.get_child_count()):
            a = desk.get_child_at_index(i)
            if a and a.get_name() == "ttb59": return a
        time.sleep(0.1)
    sys.exit("ttb59 isn't there")


def walk(x, deep=0):
    yield x, deep
    for i in range(x.get_child_count()):
        c = x.get_child_at_index(i)
        if c: yield from walk(c, deep + 1)


def said(x):
    s = x.get_state_set(); on = [n for n in ("focused", "selected", "active") if s.contains(getattr(Atspi.StateType, n.upper()))]
    t = x.get_text_iface(); more = Atspi.Text.get_text(t, 0, -1) if t else ""
    e = x.get_extents(Atspi.CoordType.WINDOW) if x.get_component_iface() else None
    return f"{x.get_role_name()} '{x.get_name()}'" + (f" [{' '.join(on)}]" if on else "") + (f" = {more}" if more else "") + (f" @{e.x},{e.y} {e.width}x{e.height}" if e else "")


what = sys.argv[1]
if what == "tree":
    for x, deep in walk(app()): print("  " * deep + said(x))
elif what == "press":
    for x, _ in walk(app()):
        if x.get_name().split(", ")[0] == sys.argv[2] and x.get_action_iface(): sys.exit(0 if Atspi.Action.do_action(x.get_action_iface(), 0) else 1)
    sys.exit("nothing is called that")
else:
    def told(e):
        if e.detail1 and e.source: print("focus", said(e.source), flush=True)
    hear = Atspi.EventListener.new(told)
    hear.register("object:state-changed:focused")
    more = Atspi.EventListener.new(lambda e: print("text", repr(e.any_data), flush=True))
    more.register("object:text-changed:insert")
    app()
    GLib.timeout_add(int(float(sys.argv[2]) * 1000), Atspi.event_quit)
    Atspi.event_main()
