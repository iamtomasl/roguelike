%ifndef ECS_INC
%define ECS_INC

MAX_ENTITIES         equ 1024
INVALID_ENTITY       equ 0xFFFFFFFF

COMPONENT_ALIVE      equ 1 << 0
COMPONENT_POSITION   equ 1 << 1
COMPONENT_RENDERABLE equ 1 << 2

; struct Position { i32 x; i32 y; }
struc Position
    .x: resd 1
    .y: resd 1
endstruc

; struct Renderable { u32 color; }
struc Renderable
    .color: resd 1
endstruc

%endif
