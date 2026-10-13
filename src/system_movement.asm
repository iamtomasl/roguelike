default rel

%include "components.inc"

MOVEMENT_REQUIRED equ COMPONENT_POSITION | COMPONENT_MOVE_INTENT
BLOCKER_REQUIRED  equ COMPONENT_POSITION | COMPONENT_BLOCKS_MOVEMENT

extern ecs_masks
extern ecs_detach_component
extern positions
extern move_intents
extern map_is_walkable
extern add_attack_intent

global system_movement

section .text

; void system_movement(void)
;   rbx = entity index, r12 = ecs_masks, r13 = target x / blocking entity, r14 = target y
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

    ; u32 blocking_entity_at(u32 exclude, i32 x, i32 y)
    mov edi, ebx
    mov esi, r13d
    mov edx, r14d
    call blocking_entity_at
    cmp eax, INVALID_ENTITY
    je .move

    mov r13d, eax
    test qword [r12 + r13*8], COMPONENT_HEALTH
    jz .detach
    test qword [r12 + rbx*8], COMPONENT_PLAYER
    jnz .attack
    test qword [r12 + r13*8], COMPONENT_PLAYER
    jz .detach

.attack:
    ; void add_attack_intent(u32 id, u32 target)
    mov edi, ebx
    mov esi, r13d
    call add_attack_intent
    jmp .detach

.move:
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

; u32 blocking_entity_at(u32 exclude, i32 x, i32 y)
blocking_entity_at:
    lea r8, [ecs_masks]
    lea r9, [positions]
    xor ecx, ecx

.loop:
    cmp ecx, edi
    je .next

    mov rax, [r8 + rcx*8]
    and rax, BLOCKER_REQUIRED
    cmp rax, BLOCKER_REQUIRED
    jne .next

    cmp esi, [r9 + rcx*Position_size + Position.x]
    jne .next
    cmp edx, [r9 + rcx*Position_size + Position.y]
    je .found

.next:
    inc ecx
    cmp ecx, MAX_ENTITIES
    jb .loop

    mov eax, INVALID_ENTITY
    ret

.found:
    mov eax, ecx
    ret
    
