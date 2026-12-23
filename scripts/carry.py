"""Another program for the checks of dragging: a window whose upper half takes files and whose lower
half gives one. Usage: carry.py WHAT-TO-GIVE WHERE-TO-WRITE-WHAT-CAME"""
import sys, urllib.parse
import gi
gi.require_version("Gdk", "3.0"); gi.require_version("Gtk", "3.0")
from gi.repository import Gdk, Gtk

give, got = sys.argv[1:]
win = Gtk.Window(title="other"); win.set_default_size(300, 400); box = Gtk.Box(orientation=1, homogeneous=True); win.add(box)
kinds = [Gtk.TargetEntry.new("text/uri-list", 0, 0)]
takes, gives = Gtk.EventBox(), Gtk.EventBox()
takes.add(Gtk.Label(label="takes")); gives.add(Gtk.Label(label="gives"))
box.pack_start(takes, True, True, 0); box.pack_start(gives, True, True, 0)
takes.drag_dest_set(Gtk.DestDefaults.ALL, kinds, Gdk.DragAction.COPY)
takes.connect("drag-data-received", lambda w, c, x, y, data, i, t: open(got, "w").write("\n".join(data.get_uris())))
gives.drag_source_set(Gdk.ModifierType.BUTTON1_MASK, kinds, Gdk.DragAction.COPY)
gives.connect("drag-data-get", lambda w, c, data, i, t: data.set_uris(["file://" + urllib.parse.quote(give)]))
win.connect("destroy", Gtk.main_quit); win.show_all(); print("ready", flush=True); Gtk.main()
