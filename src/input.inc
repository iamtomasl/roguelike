%ifndef INPUT_INC
%define INPUT_INC

ACTION_MOVE        equ 0
ACTION_PICK_UP     equ 1
ACTION_DRINK       equ 2
WORLD_ACTION_COUNT equ 3
ACTION_QUIT        equ 3

INPUT_CONTEXT_PLAYING   equ 0
INPUT_CONTEXT_GAME_OVER equ 1

; struct Action { u32 type; i32 arg1; i32 arg2; }
struc Action
    .type: resd 1
    .arg1: resd 1
    .arg2: resd 1
endstruc

%endif
