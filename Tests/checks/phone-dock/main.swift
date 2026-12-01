// PhoneDock (iOSClient/PhoneDock.swift): full screen's floating dock on a phone held upright. Compiled
// with PhonePortraitLayout, whose constants and keyboard height it uses, with swiftc (run.sh).
//
// What it checks:
//   D1 the trackpad: at the room's bottom (its `bottom` inset above the room's edge), inset by `side`,
//      the software keyboard's height for the screen's size, and no narrower than the room allows;
//   D2 the picture: the room's whole width from its top, down to `gap` above the trackpad;
//   D3 the icons: across the room's top, one `margin` down, `buttonHeight` tall, inset by `side`;
//   D4 the keyboard toggle: the key row's leading cap, `capHeight` square, `gap` above the trackpad;
//   D5 the key row: right of the toggle by `gap`, `capHeight` tall, `gap` above the trackpad, to
//      `side` of the room's trailing edge;
//   D6 the pieces line up: the toggle and the key row at one height, the key row starting `gap` after
//      the toggle, and the picture, gap, trackpad and bottom inset filling the room exactly;
//   D7 across every width a phone's arrangement has, and a degenerate room of no width.
import CoreGraphics
import Foundation

var fails = 0, passes = 0
func check(_ what: String, _ ok: Bool) {
    if ok { passes += 1; print("ok   \(what)") } else { fails += 1; print("FAIL \(what)") }
}
func near(_ a: CGFloat, _ b: CGFloat, _ what: String, within: CGFloat = 1e-9) {
    check("\(what): \(String(format: "%.4f", Double(a)))" + (abs(a - b) <= within ? "" : " (want \(String(format: "%.4f", Double(b))))"),
          abs(a - b) <= within)
}

let S = PhonePortraitLayout.self

/// Checks one room against the invariants, at `what` in the output.
func checkDock(room: CGRect, size: CGSize, _ what: String) {
    let d = PhoneDock(room: room, size: size)

    // D1 the trackpad.
    near(d.pad.minX, room.minX + S.side, "D1 \(what): the pad inset by side on the left")
    near(d.pad.maxY, room.maxY - S.bottom, "D1 \(what): the pad's bottom inset above the room's edge")
    near(d.pad.height, S.keyboardHeight(for: size), "D1 \(what): the pad is the keyboard's footprint")
    near(d.pad.width, max(0, room.width - 2 * S.side), "D1 \(what): the pad spans the room, inset by side")

    // D2 the picture.
    near(d.picture.minX, room.minX, "D2 \(what): the picture at the room's leading edge")
    near(d.picture.minY, room.minY, "D2 \(what): the picture at the room's top")
    near(d.picture.width, room.width, "D2 \(what): the picture the room's whole width")
    near(d.picture.maxY + S.gap, d.pad.minY, "D2 \(what): the picture ends gap above the pad")

    // D3 the icons.
    near(d.icons.minX, room.minX + S.side, "D3 \(what): the icons inset by side")
    near(d.icons.minY, room.minY + S.margin, "D3 \(what): the icons a margin down")
    near(d.icons.height, S.buttonHeight, "D3 \(what): the icons a button tall")
    near(d.icons.width, max(0, room.width - 2 * S.side), "D3 \(what): the icons span the room, inset by side")

    // D4 the keyboard toggle.
    near(d.toggle.minX, room.minX + S.side, "D4 \(what): the toggle at the key row's leading edge")
    near(d.toggle.width, S.capHeight, "D4 \(what): the toggle a cap wide")
    near(d.toggle.height, S.capHeight, "D4 \(what): the toggle a cap tall")
    near(d.toggle.maxY + S.gap, d.pad.minY, "D4 \(what): the toggle gap above the pad")

    // D5 the key row.
    near(d.keys.minX, d.toggle.maxX + S.gap, "D5 \(what): the key row starts gap after the toggle")
    near(d.keys.maxX, room.maxX - S.side, "D5 \(what): the key row ends side short of the room's edge")
    near(d.keys.height, S.capHeight, "D5 \(what): the key row a cap tall")
    near(d.keys.maxY + S.gap, d.pad.minY, "D5 \(what): the key row gap above the pad")

    // D6 the pieces line up and fill the room.
    near(d.keys.minY, d.toggle.minY, "D6 \(what): the toggle and the key row at one height")
    near(d.picture.height + S.gap + d.pad.height + S.bottom, room.height,
         "D6 \(what): the picture, gap, pad and bottom fill the room")
}

// D7: the named phones' stream screens, their full-screen room the whole screen.
let rooms: [(CGSize, String)] = [
    (CGSize(width: 320, height: 548), "320×548 (Display Zoom on an SE)"),
    (CGSize(width: 375, height: 812), "375×812 (an SE or a mini)"),
    (CGSize(width: 393, height: 852), "393×852 (a 15 Pro)"),
    (CGSize(width: 402, height: 874), "402×874 (a 17 Pro)"),
    (CGSize(width: 430, height: 932), "430×932 (a Plus or a Pro Max)"),
]
for (size, what) in rooms {
    checkDock(room: CGRect(origin: .zero, size: size), size: size, what)
}

// A room with a non-zero origin (the safe area clear of the sensor housing): the insets still hold.
checkDock(room: CGRect(x: 0, y: 59, width: 393, height: 759), size: CGSize(width: 393, height: 852), "a room at y 59")

// Every width a phone's arrangement has, at one height, whole points.
var widths = 0
var sw: CGFloat = 300
while sw < 600 {
    let size = CGSize(width: sw, height: 812)
    checkDock(room: CGRect(origin: .zero, size: size), size: size, "\(Int(sw)) pt wide")
    widths += 1
    sw += 1
}

// A degenerate room of no width: nothing goes negative or past the room.
let none = PhoneDock(room: CGRect(x: 10, y: 10, width: 0, height: 0), size: .zero)
check("D7 a room of no width: the pad and the icons no wider than none",
      none.pad.width == 0 && none.icons.width == 0 && none.picture.width == 0)
check("D7 a room of no width: the picture no taller than none", none.picture.height == 0)

print("\(passes) passed, \(fails) failed")
exit(fails == 0 ? 0 : 1)
