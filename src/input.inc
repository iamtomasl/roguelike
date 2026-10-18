%ifndef INPUT_INC
%define INPUT_INC

ACTION_MOVE           equ 0
ACTION_PICK_UP        equ 1
ACTION_DRINK          equ 2
ACTION_USE_ITEM       equ 3
WORLD_ACTION_COUNT    equ 4
ACTION_QUIT           equ 4
ACTION_OPEN_INVENTORY equ 5
ACTION_CLOSE          equ 6
ACTION_RESTART        equ 7

INPUT_CONTEXT_PLAYING   equ 0
INPUT_CONTEXT_GAME_OVER equ 1
INPUT_CONTEXT_INVENTORY equ 2

; struct Action { u32 type; i32 arg1; i32 arg2; }
struc Action
    .type: resd 1
    .arg1: resd 1
    .arg2: resd 1
endstruc

%endif
