default rel

%include "platform.inc"
%include "actions.inc"

global input_contexts

section .rodata
align 4
input_contexts:
    input_context playing_scancodes, playing_scancodes_end, playing_keycodes, playing_keycodes_end
    input_context game_over_scancodes, game_over_scancodes_end, game_over_keycodes, game_over_keycodes_end
    input_context inventory_scancodes, inventory_scancodes_end, inventory_keycodes, inventory_keycodes_end

playing_scancodes:
    key_binding KEY_Q,      ACTION_MOVE, -1, -1
    key_binding KEY_W,      ACTION_MOVE,  0, -1
    key_binding KEY_E,      ACTION_MOVE,  1, -1
    key_binding KEY_A,      ACTION_MOVE, -1,  0
    key_binding KEY_S,      ACTION_MOVE,  0,  0
    key_binding KEY_D,      ACTION_MOVE,  1,  0
    key_binding KEY_Z,      ACTION_MOVE, -1,  1
    key_binding KEY_X,      ACTION_MOVE,  0,  1
    key_binding KEY_C,      ACTION_MOVE,  1,  1
    key_binding KEY_UP,     ACTION_MOVE,  0, -1
    key_binding KEY_DOWN,   ACTION_MOVE,  0,  1
    key_binding KEY_LEFT,   ACTION_MOVE, -1,  0
    key_binding KEY_RIGHT,  ACTION_MOVE,  1,  0
    key_binding KEY_ESCAPE, ACTION_QUIT,  0,  0
playing_scancodes_end:

playing_keycodes:
    key_binding 'g', ACTION_PICK_UP,        0, 0
    key_binding 'p', ACTION_DRINK,          0, 0
    key_binding 'i', ACTION_OPEN_INVENTORY, 0, 0
playing_keycodes_end:

game_over_scancodes:
    key_binding KEY_ESCAPE, ACTION_QUIT, 0, 0
game_over_scancodes_end:

game_over_keycodes:
    key_binding 'r', ACTION_RESTART, 0, 0
game_over_keycodes_end:

inventory_scancodes:
    key_binding KEY_ESCAPE, ACTION_CLOSE, 0, 0
inventory_scancodes_end:

inventory_keycodes:
    key_binding 'a', ACTION_USE_ITEM, 0, 0
    key_binding 'b', ACTION_USE_ITEM, 1, 0
    key_binding 'c', ACTION_USE_ITEM, 2, 0
    key_binding 'd', ACTION_USE_ITEM, 3, 0
    key_binding 'e', ACTION_USE_ITEM, 4, 0
    key_binding 'f', ACTION_USE_ITEM, 5, 0
    key_binding 'g', ACTION_USE_ITEM, 6, 0
    key_binding 'h', ACTION_USE_ITEM, 7, 0
    key_binding 'i', ACTION_USE_ITEM, 8, 0
    key_binding 'j', ACTION_USE_ITEM, 9, 0
inventory_keycodes_end:

