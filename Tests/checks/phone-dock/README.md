# `phone-dock`

**Checks:** full screen's floating dock on a phone held upright (`PhoneDock`, used by
`PortraitStreamScreen`): the trackpad at the bottom (the software keyboard's footprint), the picture
letterboxed above it, and the icons, the key row and the keyboard toggle over it. Every rectangle is a
function of the room (the full-bleed stream screen, clear of the sensor housing) and the screen's size
(the keyboard's height). Checked at the named phones' sizes, a room with a non-zero origin, every width a
phone's arrangement has, and a degenerate room of no width: the pad at the room's bottom inset by `side`,
the picture the room's whole width down to `gap` above the pad, the icons a `margin` down across the top,
the toggle a cap square and the key row `gap` after it, both `gap` above the pad, and the picture, gap,
pad and bottom inset filling the room exactly.
