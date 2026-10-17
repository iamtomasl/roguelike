%ifndef INPUT_INC
%define INPUT_INC

ACTION_MOVE    equ 0
ACTION_PICK_UP equ 1
ACTION_DRINK   equ 2
ACTION_COUNT   equ 3

; struct Action { u32 type; i32 dx; i32 dy; }
struc Action
    .type: resd 1
    .dx:   resd 1
    .dy:   resd 1
endstruc

%endif
