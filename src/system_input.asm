default rel

%include "components.inc"
%include "actions.inc"

extern ecs_masks
extern ecs_attach_component
extern add_move_intent
extern add_use_item_intent
extern positions
extern item_at
extern backpack_find
extern backpack_nth
extern log_add

global system_input

section .rodata
align 4
action_handlers:
    dd system_input.move - $
    dd system_input.pick_up - $
    dd system_input.drink - $
    dd system_input.use_item - $

nothing_message:   db "There is nothing here to pick up.", 0
no_potion_message: db "You have no potions.", 0

section .text

; bool system_input(const Action *action)
;   rbx = entity index, r12 = ecs_masks, r13 = acted, r14 = action
system_input:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14

    mov r14, rdi
    xor r13d, r13d
    cmp dword [r14 + Action.type], WORLD_ACTION_COUNT
    jae .done
    
    xor ebx, ebx
    lea r12, [ecs_masks]

.loop:
    mov rax, [r12 + rbx*8]
    and rax, COMPONENT_PLAYER | COMPONENT_DEAD
    cmp rax, COMPONENT_PLAYER
    jne .next

    mov eax, [r14 + Action.type]
    lea rcx, [action_handlers]
    lea rdx, [rcx + rax*4]
    movsxd rax, dword [rdx]
    add rax, rdx
    jmp rax

.move:
    ; void add_move_intent(u32 id, i32 dx, i32 dy)
    mov edi, ebx
    mov esi, [r14 + Action.arg1]
    mov edx, [r14 + Action.arg2]
    call add_move_intent
    jmp .acted

.pick_up:
    ; u32 item_at(i32 x, i32 y)
    lea rcx, [positions]
    mov edi, [rcx + rbx*Position_size + Position.x]
    mov esi, [rcx + rbx*Position_size + Position.y]
    call item_at
    cmp eax, INVALID_ENTITY
    je .nothing_here

    ; bool ecs_attach_component(u32 id, u64 component)
    mov edi, ebx
    mov esi, COMPONENT_WANTS_TO_PICK_UP
    call ecs_attach_component
    jmp .acted

.nothing_here:
    ; void log_add(const char *text)
    lea rdi, [nothing_message]
    call log_add
    jmp .next

.drink:
    ; u32 backpack_find(u32 owner, u64 required)
    mov edi, ebx
    mov esi, COMPONENT_HEALING
    call backpack_find
    cmp eax, INVALID_ENTITY
    je .no_potion

    ; void add_use_item_intent(u32 id, u32 item)
    mov edi, ebx
    mov esi, eax
    call add_use_item_intent
    jmp .acted

.no_potion:
    ; void log_add(const char *text)
    lea rdi, [no_potion_message]
    call log_add
    jmp .next

.use_item:
    ; u32 backpack_nth(u32 owner, u32 n)
    mov edi, ebx
    mov esi, [r14 + Action.arg1]
    call backpack_nth
    cmp eax, INVALID_ENTITY
    je .next

    ; void add_use_item_intent(u32 id, u32 item)
    mov edi, ebx
    mov esi, eax
    call add_use_item_intent
    jmp .acted

.acted:
    mov r13d, 1

.next:
    inc ebx
    cmp ebx, MAX_ENTITIES
    jb .loop

.done:
    mov eax, r13d

    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
    
