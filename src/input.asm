default rel

%include "platform.inc"
%include "input.inc"

; struct KeyBinding { u32 code; Action action; }
struc KeyBinding
    .code:   resd 1
    .action: resb Action_size
endstruc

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

section .rodata
align 4
scancode_bindings:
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
scancode_bindings_end:

keycode_bindings:
    key_binding 'g',       ACTION_PICK_UP, 0, 0
    key_binding 'p',       ACTION_DRINK,   0, 0
keycode_bindings_end:

section .bss
alignb 4
pending_action:     resb Action_size
has_pending_action: resb 1

section .text

; void input_handle_key(u32 scancode, u32 key)
;   rbx = key
input_handle_key:
    push rbp
    mov rbp, rsp
    push rbx
    sub rsp, 8

    mov ebx, esi

    ; const KeyBinding *find_binding(const KeyBinding *start, const KeyBinding *end, u32 code)
    mov edx, edi
    lea rdi, [scancode_bindings]
    lea rsi, [scancode_bindings_end]
    call find_binding
    test rax, rax
    jnz .found
    
    ; const KeyBinding *find_binding(const KeyBinding *start, const KeyBinding *end, u32 code)
    lea rdi, [keycode_bindings]
    lea rsi, [keycode_bindings_end]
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

