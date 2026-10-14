default rel

%include "components.inc"

PLAYER_COLOR       equ 0xf0d040ff
PLAYER_VIEW_RADIUS equ 8
PLAYER_MAX_HP      equ 30
PLAYER_POWER       equ 5
PLAYER_DEFENSE     equ 2

GOBLIN_COLOR       equ 0x40c040ff
GOBLIN_MAX_HP      equ 10
GOBLIN_POWER       equ 3
GOBLIN_DEFENSE     equ 0

POTION_COLOR       equ 0xd04040ff

extern ecs_create_entity
extern ecs_attach_component
extern add_position
extern add_renderable
extern add_viewshed
extern add_health
extern add_combatant
extern add_name

global spawn_player
global spawn_goblin
global spawn_potion

section .rodata
player_name: db "Player", 0
goblin_name: db "Goblin", 0

section .text

; u32 spawn_player(i32 x, i32 y)
;   rbx = id, r12 = x, r13 = y
spawn_player:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    sub rsp, 8

    mov r12d, edi
    mov r13d, esi

    ; u32 ecs_create_entity(void)
    call ecs_create_entity
    mov ebx, eax

    ; void ecs_add_position(u32 id, i32 x, i32 y)
    mov edi, ebx
    mov esi, r12d
    mov edx, r13d
    call add_position

    ; void ecs_add_renderable(u32 id, u32 color, u32 glyph)
    mov edi, ebx
    mov esi, PLAYER_COLOR
    mov edx, '@'
    call add_renderable

    ; bool ecs_attach_component(u32 id, u64 component)
    mov edi, ebx
    mov esi, COMPONENT_PLAYER | COMPONENT_BLOCKS_MOVEMENT
    call ecs_attach_component

    ; void add_viewshed(u32 id, u32 radius)
    mov edi, ebx
    mov esi, PLAYER_VIEW_RADIUS
    call add_viewshed

    ; void add_health(u32 id, i32 max_hp)
    mov edi, ebx
    mov esi, PLAYER_MAX_HP
    call add_health

    ; void add_combatant(u32 id, i32 power, i32 defense)
    mov edi, ebx
    mov esi, PLAYER_POWER
    mov edx, PLAYER_DEFENSE
    call add_combatant

    ; void add_name(u32 id, const char *name)
    mov edi, ebx
    lea rsi, [player_name]
    call add_name

    mov eax, ebx

    add rsp, 8
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

; u32 spawn_goblin(i32 x, i32 y)
;   rbx = id, r12 = x, r13 = y
spawn_goblin:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    sub rsp, 8

    mov r12d, edi
    mov r13d, esi

    ; u32 ecs_create_entity(void)
    call ecs_create_entity
    mov ebx, eax

    ; void ecs_add_position(u32 id, i32 x, i32 y)
    mov edi, ebx
    mov esi, r12d
    mov edx, r13d
    call add_position

    ; void ecs_add_renderable(u32 id, u32 color, u32 glyph)
    mov edi, ebx
    mov esi, GOBLIN_COLOR
    mov edx, 'g'
    call add_renderable

    ; bool esc_attach_component(u32 id, u64 component)
    mov edi, ebx
    mov esi, COMPONENT_BLOCKS_MOVEMENT | COMPONENT_AI
    call ecs_attach_component

    ; void add_health(u32 id, i32 max_hp)
    mov edi, ebx
    mov esi, GOBLIN_MAX_HP
    call add_health

    ; void add_combatant(u32 id, i32 power, i32 defense)
    mov edi, ebx
    mov esi, GOBLIN_POWER
    mov edx, GOBLIN_DEFENSE
    call add_combatant

    ; void add_name(u32 id, const char *name)
    mov edi, ebx
    lea rsi, [goblin_name]
    call add_name

    mov eax, ebx

    add rsp, 8
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

; u32 spawn_potion(i32 x, i32 y)
;   rbx = id, r12 = x, r13 = y
spawn_potion:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    sub rsp, 8

    mov r12d, edi
    mov r13d, esi

    ; u32 ecs_create_entity(void)
    call ecs_create_entity
    mov ebx, eax

    ; void ecs_add_position(u32 id, i32 x, i32 y)
    mov edi, ebx
    mov esi, r12d
    mov edx, r13d
    call add_position

    ; void ecs_add_renderable(u32 id, u32 color, u32 glyph)
    mov edi, ebx
    mov esi, POTION_COLOR
    mov edx, '!'
    call add_renderable

    mov eax, ebx

    add rsp, 8
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
