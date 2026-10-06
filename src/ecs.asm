default rel

MAX_ENTITIES   equ 1024
INVALID_ENTITY equ 0xFFFFFFFF

COMPONENT_ALIVE equ 1 << 0

global ecs_create_entity
global ecs_destroy_entity

section .bss
alignb 8
ecs_masks: resq MAX_ENTITIES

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
    mov qword [rdx + rcx*8], COMPONENT_ALIVE
    mov eax, ecx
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
