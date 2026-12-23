// What macOS's accessibility finds in the window of a program: osascript -l JavaScript reader.js PID [NAME]
// With a name it presses the first thing that is called so.
function run(argv) {
  const p = Application("System Events").processes.whose({ unixId: Number(argv[0]) })[0], out = []
  const say = (f) => { try { const v = f(); return v === null || v === undefined ? "" : String(v) } catch (e) { return "" } }
  function walk(x, deep) {
    const name = say(() => x.description()), role = say(() => x.role())
    out.push("  ".repeat(deep) + role + " '" + name + "'" + (say(() => x.focused()) === "true" ? " [focused]" : "") + " = " + say(() => x.value()).slice(-300) + " @" + say(() => x.position()) + " " + say(() => x.size()))
    if (argv[1] && name.split(", ")[0] === argv[1] && role !== "AXList") { x.actions["AXPress"].perform(); return true }
    let kids = []; try { kids = x.uiElements() } catch (e) {}
    for (const k of kids) if (walk(k, deep + 1)) return true
    return false
  }
  const done = walk(p.windows[0], 0)
  return argv[1] ? (done ? "pressed" : "nothing is called that") : out.join("\n")
}
