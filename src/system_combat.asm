default rel

%include "components.inc"

COMBAT_REQUIRED equ COMPONENT_ATTACK_INTENT | COMPONENT_COMBATANT
MESSAGE_SIZE    equ 64

extern ecs_masks
extern ecs_detach_component
extern attack_intents
extern combatants
extern add_suffer_damage
extern entity_name
extern platform_format
extern log_add

global system_combat

section .rodata
attack_format: db "%s attacks %s for %d.", 0

section .text

; void system_combat(void)
;   rbx = entity index, r12 = ecs_masks, r13 = target, r14 = damage, r15 = attacker name
system_combat:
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
    mov rax, [r12 + rbx*8]
    and rax, COMBAT_REQUIRED
    cmp rax, COMBAT_REQUIRED
    jne .next

    lea rcx, [attack_intents]
    mov r13d, [rcx + rbx*AttackIntent_size + AttackIntent.target]

    lea rcx, [combatants]
    mov r14d, [rcx + rbx*Combatant_size + Combatant.power]
    test qword [r12 + r13*8], COMPONENT_COMBATANT
    jz .clamp
    sub r14d, [rcx + r13*Combatant_size + Combatant.defense]

.clamp:
    xor eax, eax
    cmp r14d, 0
    cmovl r14d, eax

    ; void add_suffer_damage(u32 id, i32 amount)
    mov edi, r13d
    mov esi, r14d
    call add_suffer_damage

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
    lea rdx, [attack_format]
    mov rcx, r15
    mov r8, rax
    mov r9d, r14d
    call platform_format

    ; void log_add(const char *text)
    mov rdi, rsp
    call log_add

    ; bool ecs_detach_component(u32 id, u64 component)
    mov edi, ebx
    mov esi, COMPONENT_ATTACK_INTENT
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
