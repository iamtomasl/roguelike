%ifndef COMPONENTS_INC
%define COMPONENTS_INC

%include "ecs.inc"

COMPONENT_POSITION        equ 1 << (ECS_FIRST_COMPONENT_BIT + 0)
COMPONENT_RENDERABLE      equ 1 << (ECS_FIRST_COMPONENT_BIT + 1)
COMPONENT_PLAYER          equ 1 << (ECS_FIRST_COMPONENT_BIT + 2)
COMPONENT_MOVE_INTENT     equ 1 << (ECS_FIRST_COMPONENT_BIT + 3)
COMPONENT_VIEWSHED        equ 1 << (ECS_FIRST_COMPONENT_BIT + 4)
COMPONENT_BLOCKS_MOVEMENT equ 1 << (ECS_FIRST_COMPONENT_BIT + 5)
COMPONENT_AI              equ 1 << (ECS_FIRST_COMPONENT_BIT + 6)

; struct Position { i32 x; i32 y; }
struc Position
    .x: resd 1
    .y: resd 1
endstruc

; struct Renderable { u32 color; }
struc Renderable
    .color: resd 1
    .glyph: resd 1
endstruc

; struct MoveIntent { i32 dx; i32 dy; }
struc MoveIntent
    .dx: resd 1
    .dy: resd 1
endstruc

; struct Viewshed { u32 radius; }
struc Viewshed
    .radius: resd 1
endstruc

%endif
