default rel

%include "map.inc"

extern map_tiles
extern tile_types
extern draw_glyph

global render_map

section .text

; void render_map(void *sheet)
render_map:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14

    mov r14, rdi
    lea rbx, [map_tiles]
    xor r12d, r12d

.row:
    xor r13d, r13d

.column:
    movzx eax, byte [rbx]
    lea rdx, [tile_types]
    lea rax, [rdx + rax*TileType_size]

    ; void draw_glyph(void *sheet, i32 x, i32 y, u32 glyph, u32 color)
    mov rdi, r14
    mov esi, r13d
    mov edx, r12d
    movzx ecx, word [rax + TileType.glyph]
    mov r8d, [rax + TileType.color]
    call draw_glyph

    inc rbx
    inc r13d
    cmp r13d, MAP_WIDTH
    jb .column

    inc r12d
    cmp r12d, MAP_HEIGHT
    jb .row

    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
