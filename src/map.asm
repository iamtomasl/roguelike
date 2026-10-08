default rel

%include "map.inc"

MAP_SIZE equ MAP_WIDTH * MAP_HEIGHT

global map_tiles
global tile_types
global map_init

section .rodata
align 4
tile_types:
    istruc TileType
        at TileType.color, dd 0x22222cff
    iend
    istruc TileType
        at TileType.color, dd 0x5a5a6eff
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
