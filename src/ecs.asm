default rel

%include "ecs.inc"

global ecs_masks
global ecs_create_entity
global ecs_destroy_entity
global ecs_clear
global ecs_attach_component
global ecs_detach_component

section .bss
alignb 8
ecs_masks:       resq MAX_ENTITIES

section .text

; u32 ecs_create_entity(void)
ecs_create_entity:
    lea rdx, [ecs_masks]
    xor ecx, ecx

.scan:
    cmp qword [rdx + rcx*8], 0
    je .found
    inc ecx
    cmp ecx, MAX_ENTITIES
    jb .scan

    mov eax, INVALID_ENTITY
    ret

.found:
    mov qword [rdx + rcx*8], ECS_ALIVE
    mov eax, ecx
    ret

; void ecs_clear(void)
ecs_clear:
    lea rdi, [ecs_masks]
    mov ecx, MAX_ENTITIES
    xor eax, eax
    rep stosq
    ret

; void ecs_destroy_entity(u32 id)
ecs_destroy_entity:
    mov eax, edi
    cmp eax, MAX_ENTITIES
    jae .done

    lea rdx, [ecs_masks]
    mov qword [rdx + rax*8], 0

.done:
    ret

; bool ecs_attach_component(u32 id, u64 component)
ecs_attach_component:
    mov eax, edi
    cmp eax, MAX_ENTITIES
    jae .fail

    lea rcx, [ecs_masks]
    test qword [rcx + rax*8], ECS_ALIVE
    jz .fail
    or [rcx + rax*8], rsi

    mov eax, 1
    ret

.fail:
    xor eax, eax
    ret

; bool ecs_detach_component(u32 id, u64 component)
ecs_detach_component:
    mov eax, edi
    cmp eax, MAX_ENTITIES
    jae .fail

    lea rcx, [ecs_masks]
    test qword [rcx + rax*8], ECS_ALIVE
    jz .fail

    and rsi, ~ECS_ALIVE
    not rsi
    and [rcx + rax*8], rsi

    mov eax, 1
    ret

.fail:
    xor eax, eax
    ret
