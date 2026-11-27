#!/usr/bin/env python3
"""Build a Keychron V10 Max keymap that behaves the same on macOS and Linux.

The Mac/Win slide switch selects layers 0+1 (Mac base + Fn) or 2+3 (Win base + Fn).
The Mac layers carry my customisations; this copies them onto the Win layers with
Linux/Windows keycodes, so each key does the same job in the same place on both OSes:

  bottom row   Ctrl | Opt / Alt | Cmd / Super | Space (hold: Fn) | Ctrl+Opt+Cmd / Ctrl+Alt+Super
               | right space: Right Option / AltGr (Polish letters) | Caps Lock
  Caps Lock    Ctrl when held, Esc when tapped
  top row      media first (F3 overview, F4 launcher), F1-F12 on Fn
  Fn layer     H/J/K/L arrows, Y/U/I/O/P = Bksp Home End PgUp PgDn, right space = Enter
  macro column M1 screenshot region   Mac: Cmd+Shift+4    Linux: Print (Niri, dwm)
               M2 lock screen         Mac: Ctrl+Cmd+Q     Linux: Super+Alt+L (Niri, dwm)
               M3 launcher            Mac: Cmd+Space      Linux: Super+P (Niri, dwm)
               M4 overview            Mac: Mission Ctrl   Linux: Super+Tab (Niri overview)
               M5 unchanged (macro)

usage: make-universal.py IN.json OUT.json   (import OUT.json in Keychron Launcher)
"""
import hashlib, json, sys

# QMK keycodes (VIA protocol 12)
LCTL, LSFT, LALT, LGUI = 0x01, 0x02, 0x04, 0x08          # modifier bits for mods(...)
def mods(m, kc): return (m << 8) | kc                   # e.g. LGUI(KC_P)
def lt(layer, kc): return 0x4000 | (layer << 8) | kc     # layer-tap
def mt(m, kc): return 0x2000 | (m << 8) | kc             # mod-tap
KC = dict(L=0x0F, P=0x13, Q=0x14, N4=0x21, ESC=0x29, TAB=0x2B, SPC=0x2C, CAPS=0x39,
          PSCR=0x46, KC_LALT=0xE2, KC_LGUI=0xE3, KC_RALT=0xE6)
MCTRL = 0x7E04                    # Keychron Mission Control (Mac)
MACRO_M5 = 0x7705                 # QK_MACRO_5, left as it is

MAC_BASE, MAC_FN, WIN_BASE, WIN_FN = 0, 1, 2, 3

def main(src, dst):
    d = json.load(open(src))
    km = d["keymap"]
    grid = lambda layer: {(k["row"], k["col"]): k for k in km[layer]}

    mac, win = grid(MAC_BASE), grid(WIN_BASE)
    # 1. Win base = Mac base, then swap in the non-Mac keycodes
    for pos, key in mac.items():
        win[pos]["val"] = key["val"]
    win_subst = {
        (5, 2): KC["KC_LALT"],                   # Mac: Left Option -> Alt
        (5, 4): KC["KC_LGUI"],                   # Mac: Left Cmd    -> Super
        (5, 6): lt(WIN_FN, KC["SPC"]),           # Space, hold = Fn (Win Fn layer)
        (0, 4): mods(LGUI, KC["TAB"]),           # F3: Mission Control -> overview
        (0, 5): mods(LGUI, KC["P"]),             # F4: Launchpad       -> launcher
        (1, 0): KC["PSCR"],                      # M1 screenshot region
        (2, 0): mods(LGUI | LALT, KC["L"]),      # M2 lock
        (3, 0): mods(LGUI, KC["P"]),             # M3 launcher
        (4, 0): mods(LGUI, KC["TAB"]),           # M4 overview
    }
    for pos, val in win_subst.items():
        win[pos]["val"] = val
    # Mac base: the same macro-column functions with Mac shortcuts (M3 is already Cmd+Space)
    mac[(1, 0)]["val"] = mods(LGUI | LSFT, KC["N4"])   # M1 Cmd+Shift+4
    mac[(2, 0)]["val"] = mods(LCTL | LGUI, KC["Q"])    # M2 Ctrl+Cmd+Q
    mac[(4, 0)]["val"] = MCTRL                         # M4 Mission Control
    assert mac[(5, 0)]["val"] == MACRO_M5 and mac[(3, 0)]["val"] == mods(LGUI, KC["SPC"])

    # 2. Win Fn = Mac Fn (F-keys, Bluetooth hosts, RGB, vim arrows: all OS-neutral codes)
    macfn, winfn = grid(MAC_FN), grid(WIN_FN)
    for pos, key in macfn.items():
        winfn[pos]["val"] = key["val"]

    # knob: same on both already (vol / RGB brightness on Fn)
    d["MD5"] = hashlib.md5(json.dumps(km, separators=(",", ":")).encode()).hexdigest()
    with open(dst, "w") as f:
        json.dump(d, f, separators=(",", ":"))

if __name__ == "__main__":
    main(*sys.argv[1:3])
