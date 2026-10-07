default rel

%include "ecs.inc"

CELL_SIZE       equ 20
RENDER_REQUIRED equ COMPONENT_POSITION | COMPONENT_RENDERABLE

extern ecs_masks
extern ecs_positions
extern ecs_renderables
extern platform_fill_rect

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
    mov eax, [rcx + rbx*Position_size + Position.x]
    imul eax, eax, CELL_SIZE
    cvtsi2ss xmm0, eax
    mov eax, [rcx + rbx*Position_size + Position.y]
    imul eax, eax, CELL_SIZE
    cvtsi2ss xmm1, eax
    mov eax, CELL_SIZE
    cvtsi2ss xmm2, eax
    movaps xmm3, xmm2
    
    lea rcx, [ecs_renderables]
    mov edi, [rcx + rbx*Renderable_size + Renderable.color]

    ; void platform_fill_rect(float x, float y, float w, float h, u32 color)
    call platform_fill_rect

.next:
    inc ebx
    cmp ebx, MAX_ENTITIES
    jb .loop

    pop r12
    pop rbx
    pop rbp
    ret
