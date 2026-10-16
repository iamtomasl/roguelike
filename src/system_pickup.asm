default rel

%include "components.inc"

PICKER_REQUIRED   equ COMPONENT_WANTS_TO_PICK_UP | COMPONENT_POSITION
ITEM_ON_MAP       equ COMPONENT_ITEM | COMPONENT_POSITION
BACKPACK_CAPACITY equ 10
MESSAGE_SIZE      equ 64

extern ecs_masks
extern ecs_detach_component
extern positions
extern in_backpacks
extern add_in_backpack
extern entity_name
extern platform_format
extern log_add

global system_pickup

section .rodata
pick_up_format:  db "%s picks up %s.", 0
nothing_message: db "There is nothing here to pick up.", 0
full_message:    db "The backpack is full.", 0

section .text

; void system_pickup(void)
;   rbx = entity index, r12 = ecs_masks, r13 = item, r14 = picker name
system_pickup:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    sub rsp, MESSAGE_SIZE

    xor ebx, ebx
    lea r12, [ecs_masks]

.loop:
    mov rax, [r12 + rbx*8]
    and rax, PICKER_REQUIRED
    cmp rax, PICKER_REQUIRED
    jne .next

    ; u32 item_at(i32 x, i32 y)
    lea rcx, [positions]
    mov edi, [rcx + rbx*Position_size + Position.x]
    mov esi, [rcx + rbx*Position_size + Position.y]
    call item_at
    cmp eax, INVALID_ENTITY
    je .nothing
    mov r13d, eax

    ; u32 backpack_count(u32 owner)
    mov edi, ebx
    call backpack_count
    cmp eax, BACKPACK_CAPACITY
    jae .full

    ; bool ecs_detach_component(u32 id, u64 component)
    mov edi, r13d
    mov esi, COMPONENT_POSITION
    call ecs_detach_component

    ; void add_in_backpack(u32 id, u32 owner)
    mov edi, r13d
    mov esi, ebx
    call add_in_backpack

    ; const char *entity_name(u32 id)
    mov edi, ebx
    call entity_name
    mov r14, rax
    
    ; const char *entity_name(u32 id)
    mov edi, r13d
    call entity_name

    ; u32 platform_format(char *buf, u32 size, const char *fmt, u64 a, u64 b, u64 c)
    mov rdi, rsp
    mov esi, MESSAGE_SIZE
    lea rdx, [pick_up_format]
    mov rcx, r14
    mov r8, rax
    call platform_format

    ; void log_add(const char *text)
    mov rdi, rsp
    call log_add
    jmp .detach

.nothing:
    ; void log_add(const char *text)
    lea rdi, [nothing_message]
    call log_add
    jmp .detach

.full:
    ; void log_add(const char *text)
    lea rdi, [full_message]
    call log_add

.detach:
    ; bool ecs_detach_component(u32 id, u64 component)
    mov edi, ebx
    mov esi, COMPONENT_WANTS_TO_PICK_UP
    call ecs_detach_component

.next:
    inc ebx
    cmp ebx, MAX_ENTITIES
    jb .loop

    add rsp, MESSAGE_SIZE
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

; u32 item_at(i32 x, i32 y)
item_at:
    lea r8, [ecs_masks]
    lea r9, [positions]
    xor ecx, ecx

.loop:
    mov rax, [r8 + rcx*8]
    and rax, ITEM_ON_MAP
    cmp rax, ITEM_ON_MAP
    jne .next
    cmp edi, [r9 + rcx*Position_size + Position.x]
    jne .next
    cmp esi, [r9 + rcx*Position_size + Position.y]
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

; u32 backpack_count(u32 owner)
backpack_count:
    lea r8, [ecs_masks]
    lea r9, [in_backpacks]
    xor ecx, ecx
    xor eax, eax

.loop:
    test qword [r8 + rcx*8], COMPONENT_IN_BACKPACK
    jz .next
    cmp edi, [r9 + rcx*InBackpack_size + InBackpack.owner]
    jne .next
    inc eax

.next:
    inc ecx
    cmp ecx, MAX_ENTITIES
    jb .loop
    ret
    
