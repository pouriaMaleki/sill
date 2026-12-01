"""Mutants of PhoneDock.swift (iOSClient): each changes it in one place and must make the check
(main.swift, compiled with PhonePortraitLayout.swift as it is) fail. usage: mutants.py"""
import os, subprocess, sys
SP = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(SP, "..", "..", ".."))   # the repository
OUT = os.path.join(ROOT, ".build", "checks", "phone-dock")
os.makedirs(OUT, exist_ok=True)
SRC = os.path.join(ROOT, "iOSClient/PhoneDock.swift")
LAYOUT = os.path.join(ROOT, "iOSClient/PhonePortraitLayout.swift")
orig = open(SRC).read()
MUTANTS = [
    # D1 the trackpad.
    ("M1 the pad twice the keyboard's height", "let padHeight = PhonePortraitLayout.keyboardHeight(for: size)",
        "let padHeight = PhonePortraitLayout.keyboardHeight(for: size) * 2"),
    ("M2 the pad to the room's edge, no bottom inset", "room.maxY - PhonePortraitLayout.bottom - padHeight",
        "room.maxY - padHeight"),
    ("M10 the pad from the room's leading edge, no side", "x: room.minX + PhonePortraitLayout.side, y: room.maxY",
        "x: room.minX, y: room.maxY"),
    # D2 the picture.
    ("M7 the picture inset by side, not the whole width", "width: room.width,",
        "width: room.width - 2 * PhonePortraitLayout.side,"),
    ("M3 the picture down to the pad, no gap", "pad.minY - PhonePortraitLayout.gap - room.minY",
        "pad.minY - room.minY"),
    # D3 the icons.
    ("M6 the icons the room's whole width", "width: max(0, room.width - 2 * PhonePortraitLayout.side), height: PhonePortraitLayout.buttonHeight",
        "width: room.width, height: PhonePortraitLayout.buttonHeight"),
    ("M9 the icons at the room's top, no margin", "y: room.minY + PhonePortraitLayout.margin,",
        "y: room.minY,"),
    # D4 the keyboard toggle.
    ("M4 the toggle a button wide", "width: PhonePortraitLayout.capHeight, height: PhonePortraitLayout.capHeight",
        "width: PhonePortraitLayout.buttonHeight, height: PhonePortraitLayout.capHeight"),
    # D5 the key row.
    ("M5 the key row over the toggle, no gap", "room.minX + PhonePortraitLayout.side + PhonePortraitLayout.capHeight + PhonePortraitLayout.gap",
        "room.minX + PhonePortraitLayout.side + PhonePortraitLayout.capHeight"),
    ("M8 the key row to the room's edge, no side", "width: max(0, room.maxX - PhonePortraitLayout.side - x), height: PhonePortraitLayout.capHeight",
        "width: max(0, room.maxX - x), height: PhonePortraitLayout.capHeight"),
]
# The check must pass on the rule as it is first: a check that fails anyway catches every mutant for nothing.
base = os.path.join(OUT, "unmutated")
c = subprocess.run(["swiftc", "-O", SRC, LAYOUT, os.path.join(SP, "main.swift"), "-o", base], capture_output=True, text=True)
if c.returncode != 0 or subprocess.run([base], capture_output=True, text=True, timeout=600).returncode != 0:
    print("the check fails on the rule as it is: no mutant can be judged"); print(f"0 of {len(MUTANTS)} mutants caught"); sys.exit(1)
caught = 0
for name, old, new in MUTANTS:
    if orig.count(old) != 1:
        print(f"{name}: NOT APPLIED (pattern found {orig.count(old)} times)"); continue
    src = os.path.join(OUT, "PhoneDock.swift")
    open(src, "w").write(orig.replace(old, new, 1))
    exe = os.path.join(OUT, "mutant")
    if os.path.exists(exe): os.remove(exe)
    c = subprocess.run(["swiftc", "-O", src, LAYOUT, os.path.join(SP, "main.swift"), "-o", exe], capture_output=True, text=True)
    if c.returncode != 0:
        print(f"{name}: did not compile: {c.stderr.strip().splitlines()[0] if c.stderr.strip() else ''}"); continue
    r = subprocess.run([exe], capture_output=True, text=True, timeout=600)
    failed = [l for l in r.stdout.splitlines() if l.startswith("FAIL")]
    if r.returncode != 0:
        caught += 1
        print(f"{name}: caught ({len(failed)} FAIL lines; first: {failed[0][:160] if failed else ''})")
    else:
        print(f"{name}: SURVIVED")
print(f"{caught} of {len(MUTANTS)} mutants caught")
sys.exit(0 if caught == len(MUTANTS) else 1)
