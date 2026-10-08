default rel

%include "map.inc"
%include "game.inc"

extern map_tiles
extern tile_types
extern platform_fill_rect

global render_map

section .text

; void render_map(void)
render_map:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    sub rsp, 8

    lea rbx, [map_tiles]
    xor r12d, r12d

.row:
    xor r13d, r13d

.column:
    movzx eax, byte [rbx]
    lea rcx, [tile_types]
    mov edi, [rcx + rax*TileType_size + TileType.color]

    mov eax, r13d
    imul eax, eax, CELL_SIZE
    cvtsi2ss xmm0, eax
    mov eax, r12d
    imul eax, eax, CELL_SIZE
    cvtsi2ss xmm1, eax
    mov eax, CELL_SIZE
    cvtsi2ss xmm2, eax
    movaps xmm3, xmm2

    ; void platform_fill_rect(float x, float y, float w, float h, u32 color)
    call platform_fill_rect

    inc rbx
    inc r13d
    cmp r13d, MAP_WIDTH
    jb .column

    inc r12d
    cmp r12d, MAP_HEIGHT
    jb .row

    add rsp, 8
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
