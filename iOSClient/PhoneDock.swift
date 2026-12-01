import CoreGraphics

/// Full screen's floating dock on a phone held upright (PortraitStreamScreen): the trackpad always up at
/// the bottom (the software keyboard's footprint), the picture letterboxed above it, and the icons, the key
/// row and the keyboard toggle floating over it while they show. Every rectangle is a function of the room
/// (the full-bleed stream screen, clear of the sensor housing) and the screen's size (the keyboard's height
/// is a function of it), so none of it needs the view. Pure (CoreGraphics only), checked with swiftc in
/// Tests/checks/phone-dock.
struct PhoneDock: Equatable {
    /// The full-screen room: the safe area the picture and the pad live in, in the stream screen's space.
    let room: CGRect
    /// The stream screen's size, which the keyboard's height is a function of (`PhonePortraitLayout.keyboardHeight`).
    let size: CGSize

    /// The trackpad's rect: the software keyboard's footprint at the room's bottom, inset by `side`.
    var pad: CGRect {
        let width = max(0, room.width - 2 * PhonePortraitLayout.side)
        let padHeight = PhonePortraitLayout.keyboardHeight(for: size)
        return CGRect(x: room.minX + PhonePortraitLayout.side, y: room.maxY - PhonePortraitLayout.bottom - padHeight,
                      width: width, height: padHeight)
    }

    /// The icons' rect: row 1 across the room's top, one margin down.
    var icons: CGRect {
        return CGRect(x: room.minX + PhonePortraitLayout.side, y: room.minY + PhonePortraitLayout.margin,
                      width: max(0, room.width - 2 * PhonePortraitLayout.side), height: PhonePortraitLayout.buttonHeight)
    }

    /// The key row's rect: just above the trackpad, to the right of the keyboard toggle (`toggle`).
    var keys: CGRect {
        let x = room.minX + PhonePortraitLayout.side + PhonePortraitLayout.capHeight + PhonePortraitLayout.gap
        return CGRect(x: x, y: pad.minY - PhonePortraitLayout.gap - PhonePortraitLayout.capHeight,
                      width: max(0, room.maxX - PhonePortraitLayout.side - x), height: PhonePortraitLayout.capHeight)
    }

    /// The keyboard toggle's rect: the key row's leading cap, fixed next to escape, above the pad's top
    /// corner. Its place is the key row's, so the row's scroll never carries it away.
    var toggle: CGRect {
        return CGRect(x: room.minX + PhonePortraitLayout.side,
                      y: pad.minY - PhonePortraitLayout.gap - PhonePortraitLayout.capHeight,
                      width: PhonePortraitLayout.capHeight, height: PhonePortraitLayout.capHeight)
    }

    /// The picture's room: the safe area less the trackpad's footprint at the bottom (the pad is always up,
    /// so the picture never goes behind it; the icons float over it instead).
    var picture: CGRect {
        return CGRect(x: room.minX, y: room.minY, width: room.width,
                      height: max(0, pad.minY - PhonePortraitLayout.gap - room.minY))
    }
}
