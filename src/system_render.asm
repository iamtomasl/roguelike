default rel

%include "ecs.inc"

RENDER_REQUIRED equ COMPONENT_POSITION | COMPONENT_RENDERABLE

extern ecs_masks
extern ecs_positions
extern ecs_renderables
extern platform_draw_cell

global system_render

section .text

; void system_render(void)
system_render:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    xor ebx, ebx
    lea r12, [ecs_masks]

.loop:
    mov rax, [r12 + rbx*8]
    and rax, RENDER_REQUIRED
    cmp rax, RENDER_REQUIRED
    jne .next

    lea rcx, [ecs_positions]
    mov edi, [rcx + rbx*Position_size + Position.x]
    mov esi, [rcx + rbx*Position_size + Position.y]
    lea rcx, [ecs_renderables]
    mov edx, [rcx + rbx*Renderable_size + Renderable.color]

    ; void platform_draw_cell(i32 x, i32 y, u32 color)
    call platform_draw_cell

.next:
    inc ebx
    cmp ebx, MAX_ENTITIES
    jb .loop

    pop r12
    pop rbx
    pop rbp
    ret
