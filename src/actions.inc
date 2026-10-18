%ifndef ACTIONS_INC
%define ACTIONS_INC

%include "input.inc"

ACTION_MOVE             equ 0
ACTION_PICK_UP          equ 1
ACTION_DRINK            equ 2
ACTION_USE_ITEM         equ 3
WORLD_ACTION_COUNT      equ 4
ACTION_QUIT             equ 4
ACTION_OPEN_INVENTORY   equ 5
ACTION_CLOSE            equ 6
ACTION_RESTART          equ 7

INPUT_CONTEXT_PLAYING   equ 0
INPUT_CONTEXT_GAME_OVER equ 1
INPUT_CONTEXT_INVENTORY equ 2

%endif
