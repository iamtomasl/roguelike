%ifndef INPUT_INC
%define INPUT_INC

; struct Action { u32 type; i32 arg1; i32 arg2; }
struc Action
    .type: resd 1
    .arg1: resd 1
    .arg2: resd 1
endstruc

; struct KeyBinding { u32 code; Action action; }
struc KeyBinding
    .code:   resd 1
    .action: resb Action_size
endstruc

; struct InputContext { i32 scancodes; i32 scancodes_end; i32 keycodes; i32 keycodes_end; }
struc InputContext
    .scancodes:     resd 1
    .scancodes_end: resd 1
    .keycodes:      resd 1
    .keycodes_end:  resd 1
endstruc

%macro input_context 4
    istruc InputContext
        at InputContext.scancodes,     dd %1 - input_contexts
        at InputContext.scancodes_end, dd %2 - input_contexts
        at InputContext.keycodes,      dd %3 - input_contexts
        at InputContext.keycodes_end,  dd %4 - input_contexts
    iend
%endmacro

%macro key_binding 4
    istruc KeyBinding
        at KeyBinding.code,                 dd %1
        at KeyBinding.action + Action.type, dd %2
        at KeyBinding.action + Action.arg1, dd %3
        at KeyBinding.action + Action.arg2, dd %4
    iend
%endmacro

%endif
