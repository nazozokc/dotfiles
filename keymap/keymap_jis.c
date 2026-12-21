
/*
Copyright 2019 @foostan
Copyright 2020 Drashna Jaelre <@drashna>

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 2 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program.  If not, see <http://www.gnu.org/licenses/>.
*/

// JISは歯列対応、英語配列はのちのち
#include QMK_KEYBOARD_H

const uint16_t PROGMEM keymaps[][MATRIX_ROWS][MATRIX_COLS] = {
    [0] = LAYOUT_split_3x6_3_ex2(
 KC_ESC,  KC_Q, KC_W, KC_E, KC_R, KC_T, KC_BSPC,                                               KC_BSPC, KC_Y,    KC_U,    KC_I,    KC_O,   KC_P,  KC_KP_MINUS,
 LCTL_T(KC_TAB), KC_A, KC_S, MT(MOD_LCTL | MOD_LSFT, KC_D), LCTL_T(KC_F), LSFT_T(KC_G), KC_LANGUAGE_2,      KC_LANGUAGE_1 , RSFT_T(KC_H),  CTL_T(KC_J), MT(MOD_RCTL | MOD_RSFT, KC_K), KC_L, KC_SEMICOLON, KC_QUOTE,
 KC_LEFT, KC_Z, KC_X, KC_C, KC_V, KC_B,                                                  KC_N, KC_M, KC_COMM,  KC_DOT, KC_LANGUAGE_5,  KC_RIGHT,
                              KC_LGUI, LT(1, KC_ESC), KC_SPC,                   KC_ENT, LT(2, KC_LGUI), KC_RALT

  ),

    [1] = LAYOUT_split_3x6_3_ex2(
  //,-----------------------------------------------------.                               ,-----------------------------------------------------.
      KC_TAB, KC_1, LSFT(KC_2), KC_LEFT_BRACKET, LSFT(KC_1), LSFT(KC_SLASH), KC_BSPC,             KC_BSPC,  KC_KP_EQUAL, KC_KP_MINUS, KC_KP_PLUS, KC_KP_ASTERISK, KC_KP_SLASH, KC_GRV,
  //|--------+--------+--------+--------+--------+--------|                               |--------+--------+--------+--------+--------+--------|
      KC_TAB,   KC_1,    KC_2,    KC_3,    KC_4,  KC_5, KC_LALT,                            KC_LALT,  KC_6, KC_7, KC_8, KC_9, KC_0, KC_BSPC,
  //|--------+--------+--------+--------+--------+--------|                              |--------+--------+--------+--------+--------+--------|
      KC_LSFT, XXXXXXX, LSFT(KC_COMMA), LSFT(KC_8), KC_RIGHT_BRACKET, LSFT(KC_RIGHT_BRACKET),  LSFT(KC_NUHS), KC_NUHS, LSFT(KC_9), LSFT(KC_DOT), XXXXXXX, XXXXXXX,
  //|--------+--------+--------+--------+--------+--------+--------|                    |--------+--------+--------+--------+--------+--------+--------|
                                          KC_LGUI, KC_ESC,  _______,            _______,  MO(3) , KC_RALT
                                      //`--------------------------'           `--------------------------'
  ),

    [2] = LAYOUT_split_3x6_3_ex2(
  //,-----------------------------------------------------.                    ,-----------------------------------------------------.
       KC_F1, KC_F2, LSFT(KC_7), KC_F4, KC_F5, KC_F6, XXXXXXX,                       KC_PRINT_SCREEN, KC_CIRC, KC_AMPR, KC_ASTR, KC_LPRN, KC_RPRN, KC_BSPC,
  //|--------+--------+--------+--------+--------+--------|                    |--------+--------+--------+--------+--------+--------|
      KC_F7, KC_F8, LSFT(KC_4), LSFT(KC_6), KC_AMPR, LSFT(KC_3), XXXXXXX,            XXXXXXX, KC_LEFT,  KC_DOWN, KC_UP, KC_RIGHT, KC_BSLS,  KC_GRV,
  //|--------+--------+--------+--------+--------+--------|                    |--------+--------+--------+--------+--------+--------|
      KC_LSFT, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX,                      KC_UNDS, KC_PLUS, KC_LCBR, KC_RCBR, KC_PIPE, KC_TILD,
  //|--------+--------+--------+--------+--------+--------+--------|  |--------+--------+--------+--------+--------+--------+--------|
                                          KC_LGUI, MO(3),  _______,      _______,  KC_ENT, KC_RALT
                                      //`--------------------------'  `--------------------------'
  ),

    [3] = LAYOUT_split_3x6_3_ex2(
      KC_F1, KC_F2, KC_F3, KC_F4, KC_F5, KC_F6, KC_BRIGHTNESS_UP,            KC_AUDIO_VOL_UP, QK_MOUSE_WHEEL_UP, QK_MOUSE_BUTTON_1, QK_MOUSE_BUTTON_2, KC_LPRN, KC_SYSTEM_WAKE, KC_SYSTEM_POWER,

      KC_F7, KC_F8, KC_F9, KC_F10, KC_F11, KC_F12, KC_BRIGHTNESS_DOWN,       KC_AUDIO_VOL_DOWN, QK_MOUSE_CURSOR_LEFT, QK_MOUSE_CURSOR_DOWN, QK_MOUSE_CURSOR_UP, QK_MOUSE_CURSOR_RIGHT, KC_BSLS,  KC_GRV,

      KC_MEDIA_PLAY_PAUSE, RM_HUED, RM_SATD, RM_VALD, XXXXXXX, XXXXXXX,           QK_MOUSE_WHEEL_DOWN, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX,

                                            KC_LGUI, _______, _______,      _______, _______, KC_RALT
  )
};

#ifdef ENCODER_MAP_ENABLE
const uint16_t PROGMEM encoder_map[][NUM_ENCODERS][NUM_DIRECTIONS] = {
  [0] = { ENCODER_CCW_CW(KC_VOLD, KC_VOLU), ENCODER_CCW_CW(KC_MPRV, KC_MNXT), ENCODER_CCW_CW(RM_VALD, RM_VALU), ENCODER_CCW_CW(KC_RGHT, KC_LEFT), },
  [1] = { ENCODER_CCW_CW(KC_VOLD, KC_VOLU), ENCODER_CCW_CW(KC_MPRV, KC_MNXT), ENCODER_CCW_CW(RM_VALD, RM_VALU), ENCODER_CCW_CW(KC_RGHT, KC_LEFT), },
  [2] = { ENCODER_CCW_CW(KC_VOLD, KC_VOLU), ENCODER_CCW_CW(KC_MPRV, KC_MNXT), ENCODER_CCW_CW(RM_VALD, RM_VALU), ENCODER_CCW_CW(KC_RGHT, KC_LEFT), },
  [3] = { ENCODER_CCW_CW(KC_VOLD, KC_VOLU), ENCODER_CCW_CW(KC_MPRV, KC_MNXT), ENCODER_CCW_CW(RM_VALD, RM_VALU), ENCODER_CCW_CW(KC_RGHT, KC_LEFT), },
};
#endif

void keyboard_post_init_user(void) {
    rgb_matrix_enable_noeeprom();
    rgb_matrix_mode_noeeprom(RGB_MATRIX_SOLID_COLOR);
    rgb_matrix_sethsv_noeeprom(HSV_WHITE);
}
