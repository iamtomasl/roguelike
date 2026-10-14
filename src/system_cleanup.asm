default rel

%include "components.inc"

extern ecs_masks
extern ecs_destroy_entity

global system_cleanup

section .text

; void system_cleanup(void)
;   rbx = entity index, r12 = ecs_masks
system_cleanup:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    xor ebx, ebx
    lea r12, [ecs_masks]

.loop:
    mov rax, [r12 + rbx*8]
    and rax, COMPONENT_DEAD | COMPONENT_PLAYER
    cmp rax, COMPONENT_DEAD
    jne .next

    ; void ecs_destroy_entity(u32 id)
    mov edi, ebx
    call ecs_destroy_entity

.next:
    inc ebx
    cmp ebx, MAX_ENTITIES
    jb .loop

    pop r12
    pop rbx
    pop rbp
    ret
