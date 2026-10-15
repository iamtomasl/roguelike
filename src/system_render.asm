default rel

%include "components.inc"
%include "game.inc"

RENDER_REQUIRED equ COMPONENT_POSITION | COMPONENT_RENDERABLE
LAYER_MASK      equ RENDER_REQUIRED | COMPONENT_BLOCKS_MOVEMENT

extern ecs_masks
extern positions
extern renderables
extern fill_cell
extern draw_glyph
extern map_is_visible
extern camera_x
extern camera_y

global system_render

section .text

; void system_render(void *sheet)
;  rbx = sheet
system_render:
    push rbp
    mov rbp, rsp
    push rbx
    sub rsp, 8

    mov rbx, rdi

    ; void render_entities(void *sheet, u64 layer)
    mov rdi, rbx
    xor esi, esi
    call render_entities

    ; void render_entities(void *sheet, u64 layer)
    mov rdi, rbx
    mov esi, COMPONENT_BLOCKS_MOVEMENT
    call render_entities

    add rsp, 8
    pop rbx
    pop rbp
    ret

; void render_entities(void *sheet, u64 layer)
;   rbx = entity index, r12 = ecs_masks, r13 = sheet, r14 = screen x, r15 = screen y
render_entities:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 8

    mov r13, rdi
    or rsi, RENDER_REQUIRED
    mov [rsp], rsi
    xor ebx, ebx
    lea r12, [ecs_masks]

.loop:
    mov rax, [r12 + rbx*8]
    and rax, LAYER_MASK
    cmp rax, [rsp]
    jne .next

    ; bool map_is_visible(i32 x, i32 y)
    lea rcx, [positions]
    mov edi, [rcx + rbx*Position_size + Position.x]
    mov esi, [rcx + rbx*Position_size + Position.y]
    call map_is_visible
    test al, al
    jz .next

    lea rcx, [positions]
    mov r14d, [rcx + rbx*Position_size + Position.x]
    sub r14d, [camera_x]
    cmp r14d, VIEW_COLUMNS
    jae .next
    mov r15d, [rcx + rbx*Position_size + Position.y]
    sub r15d, [camera_y]
    cmp r15d, VIEW_ROWS
    jae .next

    ; void fill_cell(i32 x, i32 y, u32 color)
    mov edi, r14d
    mov esi, r15d
    mov edx, BACKGROUND_COLOR
    call fill_cell

    ; void draw_glyph(void *sheet, i32 x, i32 y, u32 glyph, u32 color)
    lea r8, [renderables]
    mov rdi, r13
    mov esi, r14d
    mov edx, r15d
    mov ecx, [r8 + rbx*Renderable_size + Renderable.glyph]
    mov r8d, [r8 + rbx*Renderable_size + Renderable.color]
    call draw_glyph

.next:
    inc ebx
    cmp ebx, MAX_ENTITIES
    jb .loop

    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
