default rel

%include "components.inc"
%include "game.inc"

RENDER_REQUIRED equ COMPONENT_POSITION | COMPONENT_RENDERABLE

extern ecs_masks
extern positions
extern renderables
extern fill_cell
extern draw_glyph
extern map_is_visible

global system_render

section .text

; void system_render(void *sheet)
system_render:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    sub rsp, 8

    mov r13, rdi
    xor ebx, ebx
    lea r12, [ecs_masks]

.loop:
    mov rax, [r12 + rbx*8]
    and rax, RENDER_REQUIRED
    cmp rax, RENDER_REQUIRED
    jne .next

    ; bool map_is_visible(i32 x, i32 y)
    lea rcx, [positions]
    mov edi, [rcx + rbx*Position_size + Position.x]
    mov esi, [rcx + rbx*Position_size + Position.y]
    call map_is_visible
    test al, al
    jz .next

    ; void fill_cell(i32 x, i32 y, u32 color)
    lea rcx, [positions]
    mov edi, [rcx + rbx*Position_size + Position.x]
    mov esi, [rcx + rbx*Position_size + Position.y]
    mov edx, BACKGROUND_COLOR
    call fill_cell

    ; void draw_glyph(void *sheet, i32 x, i32 y, u32 glyph, u32 color)
    lea rax, [positions]
    lea r8, [renderables]
    mov rdi, r13
    mov esi, [rax + rbx*Position_size + Position.x]
    mov edx, [rax + rbx*Position_size + Position.y]
    mov ecx, [r8 + rbx*Renderable_size + Renderable.glyph]
    mov r8d, [r8 + rbx*Renderable_size + Renderable.color]
    call draw_glyph

.next:
    inc ebx
    cmp ebx, MAX_ENTITIES
    jb .loop

    add rsp, 8
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
