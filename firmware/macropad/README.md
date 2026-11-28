# Macropad (QMK, RP2040)

Matrix: rows GP8-GP10, columns GP13-GP11 (left to right), COL2ROW, GP14 spare.

## Build

Copy this folder to `qmk_firmware/keyboards/macropad/` (keyboard.json and keymaps/ stay inside it), then:

    qmk compile -kb macropad -km default

Flash: put the board in bootloader mode (see below), then copy
`macropad_default.uf2` onto the `RPI-RP2` drive.

## Getting into the bootloader

- Hold Mute, Vol Up and Enter (the three corners) for 3 seconds. The board reboots into the RP2040 drive.
- Or hold Mute (top-left) while plugging in USB (Bootmagic).
- Or the usual way: hold BOOT on the board while plugging in.

## Keymap

    Mute        Vol Down    Vol Up
    Prev        Play/Pause  Next
    Page Up     Page Down   Enter
