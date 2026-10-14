default rel

%include "map.inc"
%include "game.inc"

extern map_tiles
extern map_visibility
extern tile_types
extern draw_glyph
extern camera_x
extern camera_y

global render_map

section .text

; void render_map(void *sheet)
;   rbx = tile pointer, r12 = screen row, r13 = screen column, r14 = sheet, r15 = visibility pointer
render_map:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 8

    mov r14, rdi
    xor r12d, r12d

.row:
    mov eax, [camera_y]
    add eax, r12d
    imul eax, eax, MAP_WIDTH
    add eax, [camera_x]
    lea rbx, [map_tiles]
    add rbx, rax
    lea r15, [map_visibility]
    add r15, rax
    xor r13d, r13d

.column:
    movzx edx, byte [r15]
    test dl, VISIBILITY_VISIBLE | VISIBILITY_EXPLORED
    jz .next
    
    movzx eax, byte [rbx]
    lea rcx, [tile_types]
    lea rax, [rcx + rax*TileType_size]
    movzx ecx, word [rax + TileType.glyph]
    mov r8d, [rax + TileType.color]

    test dl, VISIBILITY_VISIBLE
    jnz .draw

    mov eax, r8d
    shr eax, 1
    and eax, 0x7f7f7f00
    and r8d, 0x000000ff
    or r8d, eax

.draw:
    ; void draw_glyph(void *sheet, i32 x, i32 y, u32 glyph, u32 color)
    mov rdi, r14
    mov esi, r13d
    mov edx, r12d
    call draw_glyph

.next:
    inc rbx
    inc r15
    inc r13d
    cmp r13d, VIEW_COLUMNS
    jb .column

    inc r12d
    cmp r12d, VIEW_ROWS
    jb .row

    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
