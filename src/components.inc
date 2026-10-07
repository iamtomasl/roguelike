%ifndef COMPONENTS_INC
%define COMPONENTS_INC

%include "ecs.inc"

COMPONENT_POSITION   equ 1 << (ECS_FIRST_COMPONENT_BIT + 0)
COMPONENT_RENDERABLE equ 1 << (ECS_FIRST_COMPONENT_BIT + 1)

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
