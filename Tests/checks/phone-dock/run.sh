#!/bin/bash
# PhoneDock (iOSClient/PhoneDock.swift), compiled with PhonePortraitLayout, whose constants and keyboard
# height it uses: full screen's floating dock on a phone held upright — the trackpad at the bottom (the
# keyboard's footprint), the picture letterboxed above it, and the icons, the key row and the keyboard
# toggle over it. Every rectangle is a function of the room and the screen's size alone.
#   Tests/checks/phone-dock/run.sh             compile and run the check
#   Tests/checks/phone-dock/run.sh --mutants   one-line mutants of PhoneDock.swift; each must fail it
here="$(cd "$(dirname "$0")" && pwd)"
source "$here/../common.sh"
if [ "${1:-}" = "--mutants" ]; then run_mutants python3 "$here/mutants.py"; exit; fi
swiftc -O iOSClient/PhoneDock.swift iOSClient/PhonePortraitLayout.swift "$here/main.swift" -o "$out/check"
"$out/check"
