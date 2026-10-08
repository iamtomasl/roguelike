%ifndef MAP_INC
%define MAP_INC

MAP_WIDTH  equ 40
MAP_HEIGHT equ 30

TILE_FLOOR equ 0
TILE_WALL  equ 1

; struct TileType { u32 color; }
struc TileType
    .color: resd 1
endstruc

%endif
