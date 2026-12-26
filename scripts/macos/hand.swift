// Stands in for a person at the Mac in checks: moves, clicks and types with events that aren't marked as bfazai's.
import AppKit
let a = Array(CommandLine.arguments.dropFirst())
func n(_ i: Int) -> Double { i < a.count ? Double(a[i]) ?? 0 : 0 }
func mouse(_ t: CGEventType, _ p: CGPoint) { CGEvent(mouseEventSource: nil, mouseType: t, mouseCursorPosition: p, mouseButton: .left)?.post(tap: .cghidEventTap); usleep(60000) }
func key(_ code: Int, _ flags: CGEventFlags) { for down in [true, false] { let e = CGEvent(keyboardEventSource: nil, virtualKey: CGKeyCode(code), keyDown: down); e?.flags = flags; e?.post(tap: .cghidEventTap); usleep(60000) } }
let p = CGPoint(x: n(1), y: n(2))
switch a.first {
case "move": mouse(.mouseMoved, p)
case "click": mouse(.mouseMoved, p); mouse(.leftMouseDown, p); mouse(.leftMouseUp, p)
case "drag":
    let q = CGPoint(x: n(3), y: n(4)); mouse(.mouseMoved, p); mouse(.leftMouseDown, p)
    for i in 1...8 { let f = Double(i) / 8; mouse(.leftMouseDragged, CGPoint(x: p.x + (q.x - p.x) * f, y: p.y + (q.y - p.y) * f)) }
    mouse(.leftMouseUp, q)
case "wheel": for _ in 0..<5 { CGEvent(scrollWheelEvent2Source: nil, units: .line, wheelCount: 1, wheel1: Int32(n(1)), wheel2: 0, wheel3: 0)?.post(tap: .cghidEventTap); usleep(60000) }
case "key":
    var f: CGEventFlags = []
    for m in a.dropFirst(2) { if m == "cmd" { f.insert(.maskCommand) }; if m == "ctrl" { f.insert(.maskControl) }; if m == "alt" { f.insert(.maskAlternate) }; if m == "shift" { f.insert(.maskShift) } }
    key(Int(n(1)), f)
case "windows":
    for w in CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? [] {
        let b = w["kCGWindowBounds"] as? [String: Any] ?? [:]
        print(w["kCGWindowOwnerName"] ?? "", "|", w["kCGWindowName"] ?? "", "| layer", w["kCGWindowLayer"] ?? "", "|", b["X"] ?? "", b["Y"] ?? "", b["Width"] ?? "", b["Height"] ?? "", "| shared", w["kCGWindowSharingState"] ?? "")
    }
case "clipboard": print(NSPasteboard.general.string(forType: .string) ?? "(nothing)")
default: print("move|click|drag|wheel|key|windows|clipboard"); exit(2)
}
