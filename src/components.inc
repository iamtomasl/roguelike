%ifndef COMPONENTS_INC
%define COMPONENTS_INC

%include "ecs.inc"

COMPONENT_POSITION         equ 1 << (ECS_FIRST_COMPONENT_BIT + 0)
COMPONENT_RENDERABLE       equ 1 << (ECS_FIRST_COMPONENT_BIT + 1)
COMPONENT_PLAYER           equ 1 << (ECS_FIRST_COMPONENT_BIT + 2)
COMPONENT_MOVE_INTENT      equ 1 << (ECS_FIRST_COMPONENT_BIT + 3)
COMPONENT_VIEWSHED         equ 1 << (ECS_FIRST_COMPONENT_BIT + 4)
COMPONENT_BLOCKS_MOVEMENT  equ 1 << (ECS_FIRST_COMPONENT_BIT + 5)
COMPONENT_AI               equ 1 << (ECS_FIRST_COMPONENT_BIT + 6)
COMPONENT_HEALTH           equ 1 << (ECS_FIRST_COMPONENT_BIT + 7)
COMPONENT_COMBATANT        equ 1 << (ECS_FIRST_COMPONENT_BIT + 8)
COMPONENT_NAME             equ 1 << (ECS_FIRST_COMPONENT_BIT + 9)
COMPONENT_ATTACK_INTENT    equ 1 << (ECS_FIRST_COMPONENT_BIT + 10)
COMPONENT_SUFFER_DAMAGE    equ 1 << (ECS_FIRST_COMPONENT_BIT + 11)
COMPONENT_DEAD             equ 1 << (ECS_FIRST_COMPONENT_BIT + 12)
COMPONENT_ITEM             equ 1 << (ECS_FIRST_COMPONENT_BIT + 13)
COMPONENT_IN_BACKPACK      equ 1 << (ECS_FIRST_COMPONENT_BIT + 14)
COMPONENT_WANTS_TO_PICK_UP equ 1 << (ECS_FIRST_COMPONENT_BIT + 15)
COMPONENT_HEALING          equ 1 << (ECS_FIRST_COMPONENT_BIT + 16)
COMPONENT_USE_ITEM_INTENT  equ 1 << (ECS_FIRST_COMPONENT_BIT + 17)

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

; struct Health { i32 hp; i32 max_hp; }
struc Health
    .hp:     resd 1
    .max_hp: resd 1
endstruc

; struct Combatant { i32 power; i32 defense; }
struc Combatant
    .power:   resd 1
    .defense: resd 1
endstruc

; struct Name { const char *name; }
struc Name
    .name: resq 1
endstruc

; struct AttackIntent { u32 target; }
struc AttackIntent
    .target: resd 1
endstruc

; struct SufferDamage { i32 amount; }
struc SufferDamage
    .amount: resd 1
endstruc

; struct InBackpack { u32 owner; }
struc InBackpack
    .owner: resd 1
endstruc

; struct Healing { i32 amount; }
struc Healing
    .amount: resd 1
endstruc

; struct UseItemIntent { u32 item; }
struc UseItemIntent
    .item: resd 1
endstruc

%endif
