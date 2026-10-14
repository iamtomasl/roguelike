default rel

%include "components.inc"

MESSAGE_SIZE equ 64

extern ecs_masks
extern ecs_attach_component
extern ecs_detach_component
extern healths
extern suffer_damages
extern entity_name
extern platform_format
extern log_add

global system_damage

section .rodata
death_format: db "%s dies.", 0

section .text

; void system_damage(void)
;   rbx = entity index, r12 = ecs_masks
system_damage:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    sub rsp, MESSAGE_SIZE

    xor ebx, ebx
    lea r12, [ecs_masks]

.loop:
    test qword [r12 + rbx*8], COMPONENT_SUFFER_DAMAGE
    jz .next

    test qword [r12 + rbx*8], COMPONENT_HEALTH
    jz .detach

    lea rcx, [suffer_damages]
    mov eax, [rcx + rbx*SufferDamage_size + SufferDamage.amount]
    lea rcx, [healths]
    sub [rcx + rbx*Health_size + Health.hp], eax
    jg .detach

    test qword [r12 + rbx*8], COMPONENT_DEAD
    jnz .detach

    ; bool ecs_attach_component(u32 id, u64 component)
    mov edi, ebx
    mov esi, COMPONENT_DEAD
    call ecs_attach_component

    ; const char *entity_name(u32 id)
    mov edi, ebx
    call entity_name

    ; u32 platform_format(char *buf, u32 size, const char *fmt, u64 a, u64 b, u64 c)
    mov rdi, rsp
    mov esi, MESSAGE_SIZE
    lea rdx, [death_format]
    mov rcx, rax
    call platform_format

    ; void log_add(const char *text)
    mov rdi, rsp
    call log_add

.detach:
    ; bool ecs_detach_component(u32 id, u64 component)
    mov edi, ebx
    mov esi, COMPONENT_SUFFER_DAMAGE
    call ecs_detach_component

.next:
    inc ebx
    cmp ebx, MAX_ENTITIES
    jb .loop

    add rsp, MESSAGE_SIZE
    pop r12
    pop rbx
    pop rbp
    ret
