default rel

%include "ecs.inc"

global ecs_masks
global ecs_positions
global ecs_renderables
global ecs_create_entity
global ecs_destroy_entity
global ecs_add_position
global ecs_add_renderable

section .bss
alignb 8
ecs_masks:       resq MAX_ENTITIES
ecs_positions:   resb MAX_ENTITIES * Position_size
ecs_renderables: resb MAX_ENTITIES * Renderable_size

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

; void ecs_add_position(u32 id, i32 x, i32 y)
ecs_add_position:
    mov eax, edi
    cmp eax, MAX_ENTITIES
    jae .done

    lea rcx, [ecs_masks]
    test qword [rcx + rax*8], COMPONENT_ALIVE
    jz .done
    or qword [rcx + rax*8], COMPONENT_POSITION

    lea rcx, [ecs_positions]
    mov [rcx + rax*Position_size + Position.x], esi
    mov [rcx + rax*Position_size + Position.y], edx

.done:
    ret

; void ecs_add_renderable(u32 id, u32 color)
ecs_add_renderable:
    mov eax, edi
    cmp eax, MAX_ENTITIES
    jae .done

    lea rcx, [ecs_masks]
    test qword [rcx + rax*8], COMPONENT_ALIVE
    jz .done
    or qword [rcx + rax*8], COMPONENT_RENDERABLE

    lea rcx, [ecs_renderables]
    mov [rcx + rax*Renderable_size + Renderable.color], esi

.done:
    ret
