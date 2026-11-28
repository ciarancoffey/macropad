# Macropad

3x3 hand-wired Cherry MX macropad. RP2040-Zero style board embedded in the back wall, 3D printed in ABS, QMK firmware.

![assembly](docs/assembly.png)

## Keys

    Mute   Vol-   Vol+
    Prev   Play   Next
    PgUp   PgDn   Enter

## Layout

- `case/` OpenSCAD model (`macropad.scad`), exported STLs in `stl/`, earlier versions in `old/`, laser-cut DXFs I started from in `reference/`
- `firmware/macropad/` QMK keyboard, `firmware/macropad_default.uf2` is the current build
- `docs/matrix.html` wiring plan, [viewable here](https://ciarancoffey.github.io/macropad/), and `docs/assembly.png`

## Parts

- 9 Cherry MX switches, 9 1N4148 diodes
- RP2040 board, 23.5 x 18 x 1.2 mm, USB-C socket 8.8 x 3.1 mm
- 4 countersunk slotted screws (2.4 mm shaft, 4.4 mm head), cut to 21.6 mm
- 4 hex nuts, 4.8 mm across flats, 1.3 mm thick

## Case

Three printed parts: base, switch plate, cover. Screws go through the corners into nuts pressed into the underside of the base, flush on top.

    cd case
    openscad -D 'part="base"' -o stl/base.stl macropad.scad

Parts are `base`, `switch_plate`, `cover` and `assembly`. Print the base as exported and the switch plate flat. The cover is exported upside down so it prints face-down. Tested on a Bambu P1S, 0.4 mm nozzle. Dimensions are parameters at the top of the file.

The board slides into slots in the back wall and sits behind a small ramped catch. Only the USB socket is exposed.

## Wiring

Diode matrix, COL2ROW, band toward the row.

| | Pins |
|---|---|
| Rows (top to bottom) | GP8, GP9, GP10 |
| Columns (left to right) | GP13, GP12, GP11 |
| Spare | GP14 |

Solder to the top face of the board only, the catch sits close to the rear edge. See `docs/matrix.html` for the drawing.

## Firmware

    cp -r firmware/macropad ~/qmk_firmware/keyboards/
    qmk compile -kb macropad -km default

Hold BOOT while plugging in, copy the `.uf2` to the `RPI-RP2` drive.

To reach the bootloader without the button, hold Mute, Vol+ and Enter (the three corners) for 3 seconds, or hold Mute while plugging in USB.
