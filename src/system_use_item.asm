default rel

%include "components.inc"

MESSAGE_SIZE equ 64

extern ecs_masks
extern ecs_attach_component
extern ecs_detach_component
extern use_item_intents
extern healings
extern healths
extern entity_name
extern platform_format
extern log_add

global system_use_item

section .rodata
drink_format: db "%s drinks %s and heals %d.", 0

section .text

; void system_use_item(void)
;   rbx = entity index, r12 = ecs_masks, r13 = item, r14 = healed amount, r15 = user name
system_use_item:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, MESSAGE_SIZE + 8

    xor ebx, ebx
    lea r12, [ecs_masks]

.loop:
    test qword [r12 + rbx*8], COMPONENT_USE_ITEM_INTENT
    jz .next

    lea rcx, [use_item_intents]
    mov r13d, [rcx + rbx*UseItemIntent_size + UseItemIntent.item]

    test qword [r12 + r13*8], COMPONENT_HEALING
    jz .detach
    test qword [r12 + rbx*8], COMPONENT_HEALTH
    jz .detach

    lea rcx, [healths]
    mov eax, [rcx + rbx*Health_size + Health.hp]
    lea rdx, [healings]
    mov r14d, [rdx + r13*Healing_size + Healing.amount]
    add r14d, eax
    mov edx, [rcx + rbx*Health_size + Health.max_hp]
    cmp r14d, edx
    cmovg r14d, edx
    mov [rcx + rbx*Health_size + Health.hp], r14d
    sub r14d, eax

    ; bool ecs_attach_component(u32 id, u64 component)
    mov edi, r13d
    mov esi, COMPONENT_DEAD
    call ecs_attach_component

    ; const char *entity_name(u32 id)
    mov edi, ebx
    call entity_name
    mov r15, rax

    ; const char *entity_name(u32 id)
    mov edi, r13d
    call entity_name

    ; u32 platform_format(char *buf, u32 size, const char *fmt, u64 a, u64 b, u64 c)
    mov rdi, rsp
    mov esi, MESSAGE_SIZE
    lea rdx, [drink_format]
    mov rcx, r15
    mov r8, rax
    mov r9d, r14d
    call platform_format

    ; void log_add(const char *text)
    mov rdi, rsp
    call log_add

.detach:
    ; bool ecs_detach_component(u32 id, u64 component)
    mov edi, ebx
    mov esi, COMPONENT_USE_ITEM_INTENT
    call ecs_detach_component

.next:
    inc ebx
    cmp ebx, MAX_ENTITIES
    jb .loop

    add rsp, MESSAGE_SIZE + 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
