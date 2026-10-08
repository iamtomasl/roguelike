default rel

%include "platform.inc"
%include "components.inc"

; struct KeyBinding { u32 scancode; i32 dx; i32 dy; }
struc KeyBinding
    .scancode: resd 1
    .dx:       resd 1
    .dy:       resd 1
endstruc

%macro key_binding 3
    istruc KeyBinding
        at KeyBinding.scancode, dd %1
        at KeyBinding.dx,       dd %2
        at KeyBinding.dy,       dd %3
    iend
%endmacro

extern ecs_masks
extern add_move_intent

global input_handle_key
global system_input

section .rodata
align 4
key_bindings:
    key_binding KEY_Q,     -1, -1
    key_binding KEY_W,      0, -1
    key_binding KEY_E,      1, -1
    key_binding KEY_A,     -1,  0
    key_binding KEY_S,      0,  0
    key_binding KEY_D,      1,  0
    key_binding KEY_Z,     -1,  1
    key_binding KEY_X,      0,  1
    key_binding KEY_C,      1,  1
    key_binding KEY_UP,     0, -1
    key_binding KEY_DOWN,   0,  1
    key_binding KEY_LEFT,  -1,  0
    key_binding KEY_RIGHT,  1,  0
key_bindings_end:

section .bss
alignb 4
pending_move:     resb MoveIntent_size
has_pending_move: resb 1

section .text

; void input_handle_key(u32 scancode)
input_handle_key:
    lea rcx, [key_bindings]
    lea rdx, [key_bindings_end]

.scan:
    cmp [rcx + KeyBinding.scancode], edi
    je .found
    add rcx, KeyBinding_size
    cmp rcx, rdx
    jb .scan
    ret

.found:
    mov eax, [rcx + KeyBinding.dx]
    mov [pending_move + MoveIntent.dx], eax
    mov eax, [rcx + KeyBinding.dy]
    mov [pending_move + MoveIntent.dy], eax
    mov byte [has_pending_move], 1
    ret

; void system_input(void)
system_input:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    cmp byte [has_pending_move], 0
    je .exit

    xor ebx, ebx
    lea r12, [ecs_masks]

.loop:
    test qword [r12 + rbx*8], COMPONENT_PLAYER
    jz .next

    ; void add_move_intent(u32 id, i32 dx, i32 dy)
    mov edi, ebx
    mov esi, [pending_move + MoveIntent.dx]
    mov edx, [pending_move + MoveIntent.dy]
    call add_move_intent

.next:
    inc ebx
    cmp ebx, MAX_ENTITIES
    jb .loop

    mov byte [has_pending_move], 0

.exit:
    pop r12
    pop rbx
    pop rbp
    ret
    
