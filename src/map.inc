%ifndef MAP_INC
%define MAP_INC

MAP_WIDTH  equ 40
MAP_HEIGHT equ 30

TILE_FLOOR equ 0
TILE_WALL  equ 1

TILE_FLAG_WALKABLE    equ 1 << 0
TILE_FLAG_TRANSPARENT equ 1 << 1

VISIBILITY_VISIBLE  equ 1 << 0
VISIBILITY_EXPLORED equ 1 << 1

; struct TileType { u32 color; u32 flags; }
struc TileType
    .color: resd 1
    .glyph: resw 1
    .flags: resw 1
endstruc

%endif
