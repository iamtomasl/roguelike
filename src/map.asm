default rel

%include "map.inc"

MAP_SIZE equ MAP_WIDTH * MAP_HEIGHT

global map_tiles
global tile_types
global map_init
global map_is_walkable

section .rodata
align 4
tile_types:
    istruc TileType
        at TileType.color, dd 0x22222cff
        at TileType.glyph, dw '.'
        at TileType.flags, dw TILE_FLAG_WALKABLE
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
map_tiles: resb MAP_SIZE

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
    cmp edi, MAP_WIDTH
    jae .blocked
    cmp esi, MAP_HEIGHT
    jae .blocked

    imul eax, esi, MAP_WIDTH
    add eax, edi
    lea rcx, [map_tiles]
    movzx eax, byte [rcx + rax]

    lea rcx, [tile_types]
    test dword [rcx + rax*TileType_size + TileType.flags], TILE_FLAG_WALKABLE
    setnz al
    ret

.blocked:
    xor eax, eax
    ret
