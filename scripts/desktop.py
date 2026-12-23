"""Stand-ins for the desktop's services: python3 desktop.py DIR DARK.

Notifications are written to DIR/notes, one a line; `click` in DIR/do clicks the last one, `light` and
`dark` change the color scheme."""
import os, sys
import dbus, dbus.service
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib

DBusGMainLoop(set_as_default=True)
bus = dbus.SessionBus()
where = sys.argv[1]
scheme = 1
last = 0


class Notes(dbus.service.Object):
    @dbus.service.method("org.freedesktop.Notifications", in_signature="susssasa{sv}i", out_signature="u")
    def Notify(self, app, replaces, icon, title, body, actions, hints, timeout):
        global last
        last += 1
        with open(where + "/notes", "a") as f:
            f.write(f"{last} {app} {title} {body} {' '.join(actions)}\n")
        return dbus.UInt32(last)

    @dbus.service.signal("org.freedesktop.Notifications", signature="us")
    def ActionInvoked(self, id, action): pass


class Portal(dbus.service.Object):
    @dbus.service.method("org.freedesktop.portal.Settings", in_signature="ss", out_signature="v")
    def Read(self, space, key):
        return dbus.UInt32(scheme, variant_level=1)

    @dbus.service.signal("org.freedesktop.portal.Settings", signature="ssv")
    def SettingChanged(self, space, key, value): pass


names = [dbus.service.BusName(n, bus) for n in ("org.freedesktop.Notifications", "org.freedesktop.portal.Desktop")]
notes = Notes(bus, "/org/freedesktop/Notifications")
portal = Portal(bus, "/org/freedesktop/portal/desktop")


def look():
    global scheme
    try:
        with open(where + "/do") as f: what = f.read().strip()
        os.unlink(where + "/do")
    except OSError:
        return True
    if what == "click": notes.ActionInvoked(dbus.UInt32(last), "default")
    if what in ("light", "dark"):
        scheme = 1 if what == "dark" else 2
        portal.SettingChanged("org.freedesktop.appearance", "color-scheme", dbus.UInt32(scheme, variant_level=1))
    return True


GLib.timeout_add(100, look)
GLib.MainLoop().run()
