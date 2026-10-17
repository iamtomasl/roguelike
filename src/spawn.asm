default rel

%include "components.inc"
%include "map.inc"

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
POTION_HEALING     equ 8

MAX_GOBLINS_PER_ROOM equ 2
MAX_POTIONS_PER_ROOM equ 1

extern ecs_create_entity
extern ecs_attach_component
extern add_position
extern add_renderable
extern add_viewshed
extern add_health
extern add_combatant
extern add_name
extern add_healing
extern ecs_masks
extern positions
extern map_rooms
extern map_room_count
extern random_range

global spawn_player
global spawn_goblin
global spawn_potion
global populate_rooms

section .rodata
player_name: db "Player", 0
goblin_name: db "Goblin", 0
potion_name: db "Potion", 0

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

    ; bool ecs_attach_component(u32 id, u64 component)
    mov edi, ebx
    mov esi, COMPONENT_ITEM
    call ecs_attach_component

    ; void add_name(u32 id, const char *name)
    mov edi, ebx
    lea rsi, [potion_name]
    call add_name

    ; void add_healing(u32 id, i32 amount)
    mov edi, ebx
    mov esi, POTION_HEALING
    call add_healing

    mov eax, ebx

    add rsp, 8
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

; populate_rooms(void)
;   rbx = room pointer, r12 = rooms end
populate_rooms:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    lea rbx, [map_rooms]
    mov eax, [map_room_count]
    shl eax, 4
    lea r12, [rbx + rax]
    add rbx, Rect_size

.room:
    cmp rbx, r12
    jae .exit

    ; i32 random_range(i32 min, i32 max)
    xor edi, edi
    mov esi, MAX_GOBLINS_PER_ROOM
    call random_range

    ; void spawn_several(const Rect *room, i32 count, u32 (*spawn)(i32 x, i32 y))
    mov rdi, rbx
    mov esi, eax
    lea rdx, [spawn_goblin]
    call spawn_several

    ; i32 random_range(i32 min, i32 max)
    xor edi, edi
    mov esi, MAX_POTIONS_PER_ROOM
    call random_range

    ; void spawn_several(const Rect *room, i32 count, u32 (*spawn)(i32 x, i32 y))
    mov rdi, rbx
    mov esi, eax
    lea rdx, [spawn_potion]
    call spawn_several

    add rbx, Rect_size
    jmp .room

.exit:
    pop r12
    pop rbx
    pop rbp
    ret

; void spawn_several(const Rect *room, i32 count, u32 (*spawn)(i32 x, i32 y))
;   rbx = room, r12 = remaining, r13 = spawn function, r14 = x, r15 = y
spawn_several:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 8

    mov rbx, rdi
    mov r12d, esi
    mov r13, rdx

.next:
    test r12d, r12d
    jle .exit

    ; i32 random_range(i32 min, i32 max)
    mov edi, [rbx + Rect.x]
    mov esi, edi
    add esi, [rbx + Rect.w]
    dec esi
    call random_range
    mov r14d, eax
    
    ; i32 random_range(i32 min, i32 max)
    mov edi, [rbx + Rect.y]
    mov esi, edi
    add esi, [rbx + Rect.h]
    dec esi
    call random_range
    mov r15d, eax
    
    ; bool position_taken(i32 x, i32 y)
    mov edi, r14d
    mov esi, r15d
    call position_taken
    test al, al
    jnz .skip

    ; u32 spawn(i32 x, i32 y)
    mov edi, r14d
    mov esi, r15d
    call r13

.skip:
    dec r12d
    jmp .next

.exit:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

; bool position_taken(i32 x, i32 y)
position_taken:
    lea r8, [ecs_masks]
    lea r9, [positions]
    xor ecx, ecx

.loop:
    test qword [r8 + rcx*8], COMPONENT_POSITION
    jz .next
    cmp edi, [r9 + rcx*Position_size + Position.x]
    jne .next
    cmp esi, [r9 + rcx*Position_size + Position.y]
    je .taken

.next:
    inc ecx
    cmp ecx, MAX_ENTITIES
    jb .loop

    xor eax, eax
    ret

.taken:
    mov eax, 1
    ret
