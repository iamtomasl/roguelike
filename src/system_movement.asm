default rel

%include "components.inc"

MOVEMENT_REQUIRED equ COMPONENT_POSITION | COMPONENT_MOVE_INTENT

extern ecs_masks
extern ecs_detach_component
extern positions
extern move_intents
extern map_is_walkable

global system_movement

section .text

; void system_movement(void)
system_movement:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14

    xor ebx, ebx
    lea r12, [ecs_masks]

.loop:
    mov rax, [r12 + rbx*8]
    and rax, MOVEMENT_REQUIRED
    cmp rax, MOVEMENT_REQUIRED
    jne .next

    lea rcx, [positions]
    lea rdx, [move_intents]
    mov r13d, [rcx + rbx*Position_size + Position.x]
    add r13d, [rdx + rbx*MoveIntent_size + MoveIntent.dx]
    mov r14d, [rcx + rbx*Position_size + Position.y]
    add r14d, [rdx + rbx*MoveIntent_size + MoveIntent.dy]

    ; bool map_is_walkable(i32 x, i32 y)
    mov edi, r13d
    mov esi, r14d
    call map_is_walkable
    test al, al
    jz .detach

    lea rcx, [positions]
    mov [rcx + rbx*Position_size + Position.x], r13d
    mov [rcx + rbx*Position_size + Position.y], r14d

.detach:
    ; bool ecs_detach_component(u32 id, u64 component)
    mov edi, ebx
    mov esi, COMPONENT_MOVE_INTENT
    call ecs_detach_component

.next:
    inc ebx
    cmp ebx, MAX_ENTITIES
    jb .loop

    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
    
