default rel

%include "components.inc"

extern ecs_masks
extern add_move_intent
extern input_take_move

global system_input

section .text

; bool system_input(void)
;   rbx = entity index, r12 = ecs_masks, r13 = acted
system_input:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    sub rsp, 8

    ; bool input_take_move(MoveIntent *move)
    mov rdi, rsp
    call input_take_move
    test al, al
    jz .exit

    xor r13d, r13d
    xor ebx, ebx
    lea r12, [ecs_masks]

.loop:
    mov rax, [r12 + rbx*8]
    and rax, COMPONENT_PLAYER | COMPONENT_DEAD
    cmp rax, COMPONENT_PLAYER
    jne .next

    ; void add_move_intent(u32 id, i32 dx, i32 dy)
    mov edi, ebx
    mov esi, [rsp + MoveIntent.dx]
    mov edx, [rsp + MoveIntent.dy]
    call add_move_intent
    mov r13d, 1

.next:
    inc ebx
    cmp ebx, MAX_ENTITIES
    jb .loop

    mov eax, r13d

.exit:
    add rsp, 8
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
    
