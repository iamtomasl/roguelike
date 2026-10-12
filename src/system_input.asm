default rel

%include "components.inc"

extern ecs_masks
extern add_move_intent
extern input_take_move

global system_input

section .text

; bool system_input(void)
;   rbx = entity index, r12 = ecs_masks
system_input:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    sub rsp, 16

    ; bool input_take_move(MoveIntent *move)
    mov rdi, rsp
    call input_take_move
    test al, al
    jz .exit

    xor ebx, ebx
    lea r12, [ecs_masks]

.loop:
    test qword [r12 + rbx*8], COMPONENT_PLAYER
    jz .next

    ; void add_move_intent(u32 id, i32 dx, i32 dy)
    mov edi, ebx
    mov esi, [rsp + MoveIntent.dx]
    mov edx, [rsp + MoveIntent.dy]
    call add_move_intent

.next:
    inc ebx
    cmp ebx, MAX_ENTITIES
    jb .loop

    mov eax, 1

.exit:
    add rsp, 16
    pop r12
    pop rbx
    pop rbp
    ret
    
