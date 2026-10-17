default rel

%include "components.inc"
%include "input.inc"

extern ecs_masks
extern ecs_attach_component
extern add_move_intent
extern add_use_item_intent
extern positions
extern item_at
extern backpack_find
extern log_add
extern input_take_action

global system_input

section .rodata
align 4
action_handlers:
    dd system_input.move - $
    dd system_input.pick_up - $
    dd system_input.drink - $

nothing_message:   db "There is nothing here to pick up.", 0
no_potion_message: db "You have no potions.", 0

section .text

; bool system_input(void)
;   rbx = entity index, r12 = ecs_masks, r13 = acted
system_input:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    sub rsp, Action_size + 12

    ; bool input_take_action(Action *action)
    mov rdi, rsp
    call input_take_action
    test al, al
    jz .exit

    xor r13d, r13d
    cmp dword [rsp + Action.type], ACTION_COUNT
    jae .done
    
    xor ebx, ebx
    lea r12, [ecs_masks]

.loop:
    mov rax, [r12 + rbx*8]
    and rax, COMPONENT_PLAYER | COMPONENT_DEAD
    cmp rax, COMPONENT_PLAYER
    jne .next

    mov eax, [rsp + Action.type]
    lea rcx, [action_handlers]
    lea rdx, [rcx + rax*4]
    movsxd rax, dword [rdx]
    add rax, rdx
    jmp rax

.move:
    ; void add_move_intent(u32 id, i32 dx, i32 dy)
    mov edi, ebx
    mov esi, [rsp + Action.dx]
    mov edx, [rsp + Action.dy]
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

.acted:
    mov r13d, 1

.next:
    inc ebx
    cmp ebx, MAX_ENTITIES
    jb .loop

.done:
    mov eax, r13d

.exit:
    add rsp, Action_size + 12
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
    
