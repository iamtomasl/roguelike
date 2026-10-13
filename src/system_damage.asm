default rel

%include "components.inc"

extern ecs_masks
extern ecs_detach_component
extern healths
extern suffer_damages

global system_damage

section .text

; void system_damage(void)
;   rbx = entity index, r12 = ecs_masks
system_damage:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    mov ebx, edi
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

.detach:
    ; bool ecs_detach_component(u32 id, u64 component)
    mov edi, ebx
    mov esi, COMPONENT_SUFFER_DAMAGE
    call ecs_detach_component

.next:
    inc ebx
    cmp ebx, MAX_ENTITIES
    jb .loop

    pop r12
    pop rbx
    pop rbp
    ret
