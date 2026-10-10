default rel

%include "map.inc"

MAP_SIZE equ MAP_WIDTH * MAP_HEIGHT

%macro tile_index 1
    cmp edi, MAP_WIDTH
    jae %1
    cmp esi, MAP_HEIGHT
    jae %1
    imul eax, esi, MAP_WIDTH
    add eax, edi
%endmacro

global map_tiles
global map_visibility
global tile_types
global map_init
global map_is_walkable
global map_is_transparent
global map_clear_visible
global map_mark_visible
global map_is_visible

section .rodata
align 4
tile_types:
    istruc TileType
        at TileType.color, dd 0x22222cff
        at TileType.glyph, dw '.'
        at TileType.flags, dw TILE_FLAG_WALKABLE | TILE_FLAG_TRANSPARENT
    iend
    istruc TileType
        at TileType.color, dd 0x5a5a6eff
        at TileType.glyph, dw '#'
        at TileType.flags, dw 0
    iend
    
map_layout:
    db "########################################"
    db "#...................#..................#"
    db "#...................#..................#"
    db "#...................#..................#"
    db "#...................#.......######.....#"
    db "#...................#.......#..........#"
    db "#...........................#..........#"
    db "#...................#.......#..........#"
    db "#...................#.......#..........#"
    db "#...................#.......#..........#"
    db "#...................#..................#"
    db "#...................#..................#"
    db "#...................#..................#"
    db "#...................#..................#"
    db "##########.###################.#########"
    db "#......................................#"
    db "#......................................#"
    db "#......................................#"
    db "#......................................#"
    db "#.......#.......#.......#.......#......#"
    db "#......................................#"
    db "#......................................#"
    db "#......................................#"
    db "#......................................#"
    db "#.......#.......#.......#.......#......#"
    db "#......................................#"
    db "#......................................#"
    db "#......................................#"
    db "#......................................#"
    db "########################################"
map_layout_end:

; map_layout must be exactly MAP_SIZE bytes
times (map_layout_end - map_layout) - MAP_SIZE db 0
times MAP_SIZE - (map_layout_end - map_layout) db 0

section .bss
map_tiles:    resb MAP_SIZE
map_visibility: resb MAP_SIZE

section .text

; void map_init(void)
map_init:
    lea rsi, [map_layout]
    lea rdi, [map_tiles]
    xor ecx, ecx

.loop:
    cmp byte [rsi + rcx], '#'
    je .wall
    mov byte [rdi + rcx], TILE_FLOOR
    jmp .next

.wall:
    mov byte [rdi + rcx], TILE_WALL

.next:
    inc ecx
    cmp ecx, MAP_SIZE
    jb .loop
    ret

; bool map_is_walkable(i32 x, i32 y)
map_is_walkable:
    push rbp
    mov rbp, rsp

    ; u32 tile_flags(i32 x, i32 y)
    call tile_flags
    test eax, TILE_FLAG_WALKABLE
    setnz al

    pop rbp
    ret

; bool map_is_transparent(i32 x, i32 y)
map_is_transparent:
    push rbp
    mov rbp, rsp

    ; u32 tile_flags(i32 x, i32 y)
    call tile_flags
    test eax, TILE_FLAG_TRANSPARENT
    setnz al

    pop rbp
    ret

; void map_clear_visible(void)
map_clear_visible:
    lea rdx, [map_visibility]
    xor ecx, ecx

.loop:
    and byte [rdx + rcx], ~VISIBILITY_VISIBLE
    inc ecx
    cmp ecx, MAP_SIZE
    jb .loop
    ret

; void map_mark_visible(i32 x, i32 y)
map_mark_visible:
    tile_index .outside
    lea rcx, [map_visibility]
    or byte [rcx + rax], VISIBILITY_VISIBLE | VISIBILITY_EXPLORED

.outside:
    ret

; bool map_is_visible(i32 x, i32 y)
map_is_visible:
    tile_index .outside
    lea rcx, [map_visibility]
    test byte [rcx + rax], VISIBILITY_VISIBLE
    setnz al
    ret

.outside:
    xor eax, eax
    ret

; u32 tile_flags(i32 x, i32 y)
tile_flags:
    tile_index .outside
    lea rcx, [map_tiles]
    movzx eax, byte [rcx + rax]
    lea rcx, [tile_types]
    movzx eax, word [rcx + rax*TileType_size + TileType.flags]
    ret

.outside:
    xor eax, eax
    ret
