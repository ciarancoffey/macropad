#include QMK_KEYBOARD_H

// Row 1: volume   Row 2: transport   Row 3: navigation
const uint16_t PROGMEM keymaps[][MATRIX_ROWS][MATRIX_COLS] = {
    [0] = LAYOUT(
        KC_MUTE, KC_VOLD, KC_VOLU,
        KC_MPRV, KC_MPLY, KC_MNXT,
        KC_PGUP, KC_PGDN, KC_ENT
    )
};

// Boot escape sequence (two ways into the RP2040 bootloader, no BOOTSEL button needed):
//
//   1. Hold the three corner keys (Mute, Vol Up and Enter) together for BOOT_HOLD_MS.
//      Deliberate and hard to hit by accident; works while the keypad is running.
//   2. Hold Mute (top-left) while plugging in USB (Bootmagic, see keyboard.json).
//      Use this if the firmware ever hangs.
#define BOOT_HOLD_MS 3000

void matrix_scan_user(void) {
    static uint32_t held_since = 0;

    bool combo = matrix_is_on(0, 0) && matrix_is_on(0, 2) && matrix_is_on(2, 2);

    if (!combo) {
        held_since = 0;
    } else if (held_since == 0) {
        held_since = timer_read32() | 1;   // never 0, so 0 can mean "not held"
    } else if (timer_elapsed32(held_since) >= BOOT_HOLD_MS) {
        reset_keyboard();
    }
}
