default rel

%include "components.inc"

MOVEMENT_REQUIRED equ COMPONENT_POSITION | COMPONENT_MOVE_INTENT

extern ecs_masks
extern ecs_detach_component
extern positions
extern move_intents

global system_movement

section .text

; void system_movement(void)
system_movement:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    xor ebx, ebx
    lea r12, [ecs_masks]

.loop:
    mov rax, [r12 + rbx*8]
    and rax, MOVEMENT_REQUIRED
    cmp rax, MOVEMENT_REQUIRED
    jne .next

    lea rcx, [move_intents]
    mov eax, [rcx + rbx*MoveIntent_size + MoveIntent.dx]
    mov edx, [rcx + rbx*MoveIntent_size + MoveIntent.dy]

    lea rcx, [positions]
    add [rcx + rbx*Position_size + Position.x], eax
    add [rcx + rbx*Position_size + Position.y], edx

    ; bool ecs_detach_component(u32 id, u64 component)
    mov edi, ebx
    mov esi, COMPONENT_MOVE_INTENT
    call ecs_detach_component

.next:
    inc ebx
    cmp ebx, MAX_ENTITIES
    jb .loop

    pop r12
    pop rbx
    pop rbp
    ret
    
