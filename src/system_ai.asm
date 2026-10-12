default rel

%include "components.inc"

AI_REQUIRED     equ COMPONENT_AI | COMPONENT_POSITION
PLAYER_REQUIRED equ COMPONENT_PLAYER | COMPONENT_POSITION

extern ecs_masks
extern positions
extern map_is_visible
extern add_move_intent

global system_ai

section .text

; void system_ai(void)
;   rbx = entity index, r12 = ecs_masks, r13 = player x, r14 = player y
system_ai:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14

    xor ebx, ebx
    lea r12, [ecs_masks]

.find_player:
    mov rax, [r12 + rbx*8]
    and rax, PLAYER_REQUIRED
    cmp rax, PLAYER_REQUIRED
    je .found_player
    inc ebx
    cmp ebx, MAX_ENTITIES
    jb .find_player
    jmp .exit

.found_player:
    lea rcx, [positions]
    mov r13d, [rcx + rbx*Position_size + Position.x]
    mov r14d, [rcx + rbx*Position_size + Position.y]
    xor ebx, ebx

.loop:
    mov rax, [r12 + rbx*8]
    and rax, AI_REQUIRED
    cmp rax, AI_REQUIRED
    jne .next

    ; bool map_is_visible(i32 x, i32 y)
    lea rcx, [positions]
    mov edi, [rcx + rbx*Position_size + Position.x]
    mov esi, [rcx + rbx*Position_size + Position.y]
    call map_is_visible
    test al, al
    jz .next

    lea rcx, [positions]
    xor esi, esi
    xor eax, eax
    cmp r13d, [rcx + rbx*Position_size + Position.x]
    setg sil
    setl al
    sub esi, eax

    xor edx, edx
    xor eax, eax
    cmp r14d, [rcx + rbx*Position_size + Position.y]
    setg dl
    setl al
    sub edx, eax

    ; void add_move_intent(u32 id, i32 dx, i32 dy)
    mov edi, ebx
    call add_move_intent

.next:
    inc ebx
    cmp ebx, MAX_ENTITIES
    jb .loop

.exit:
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
    
