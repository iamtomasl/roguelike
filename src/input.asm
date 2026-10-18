default rel

%include "platform.inc"
%include "input.inc"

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

global input_handle_key
global input_take_action
global input_set_context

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

section .bss
alignb 4
current_context:    resd 1
pending_action:     resb Action_size
has_pending_action: resb 1

section .text

; void input_handle_key(u32 scancode, u32 key)
;   rbx = key, r12 = context
input_handle_key:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    mov ebx, esi
    mov eax, [current_context]
    shl eax, 4
    lea r12, [input_contexts]
    add r12, rax

    ; const KeyBinding *find_binding(const KeyBinding *start, const KeyBinding *end, u32 code)
    mov edx, edi
    lea rcx, [input_contexts]
    movsxd rdi, dword [r12 + InputContext.scancodes]
    add rdi, rcx
    movsxd rsi, dword [r12 + InputContext.scancodes_end]
    add rsi, rcx
    call find_binding
    test rax, rax
    jnz .found
    
    ; const KeyBinding *find_binding(const KeyBinding *start, const KeyBinding *end, u32 code)
    lea rcx, [input_contexts]
    movsxd rdi, dword [r12 + InputContext.keycodes]
    add rdi, rcx
    movsxd rsi, dword [r12 + InputContext.keycodes_end]
    add rsi, rcx
    mov edx, ebx
    call find_binding
    test rax, rax
    jz .exit
    
.found:
    mov ecx, [rax + KeyBinding.action + Action.type]
    mov [pending_action + Action.type], ecx
    mov ecx, [rax + KeyBinding.action + Action.arg1]
    mov [pending_action + Action.arg1], ecx
    mov ecx, [rax + KeyBinding.action + Action.arg2]
    mov [pending_action + Action.arg2], ecx
    mov byte [has_pending_action], 1

.exit:
    add rsp, 8
    pop rbx
    pop rbp
    ret

; void input_set_context(u32 context)
input_set_context:
    mov [current_context], edi
    mov byte [has_pending_action], 0
    ret

; bool input_take_action(Action *action)
input_take_action:
    cmp byte [has_pending_action], 0
    je .none

    mov eax, [pending_action + Action.type]
    mov [rdi + Action.type], eax
    mov eax, [pending_action + Action.arg1]
    mov [rdi + Action.arg1], eax
    mov eax, [pending_action + Action.arg2]
    mov [rdi + Action.arg2], eax
    mov byte [has_pending_action], 0

    mov eax, 1
    ret

.none:
    xor eax, eax
    ret

; const KeyBinding *find_binding(const KeyBinding *start, const KeyBinding *end, u32 code)
find_binding:
    cmp rdi, rsi
    jae .not_found
    cmp [rdi + KeyBinding.code], edx
    je .found
    add rdi, KeyBinding_size
    jmp find_binding

.found:
    mov rax, rdi
    ret

.not_found:
    xor eax, eax
    ret

