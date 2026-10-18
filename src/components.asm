default rel

%include "components.inc"

ITEM_ON_MAP equ COMPONENT_ITEM | COMPONENT_POSITION

extern ecs_masks
extern ecs_attach_component

global positions
global renderables
global move_intents
global viewsheds
global healths
global combatants
global names
global attack_intents
global suffer_damages
global in_backpacks
global healings
global use_item_intents
global add_position
global add_renderable
global add_move_intent
global add_viewshed
global add_health
global add_combatant
global add_name
global add_attack_intent
global add_suffer_damage
global entity_name
global add_in_backpack
global add_healing
global add_use_item_intent
global item_at
global backpack_count
global backpack_find
global player_alive
global player_entity
global backpack_nth

section .rodata
unknown_name: db "Something", 0

section .bss
alignb 8
positions:        resb MAX_ENTITIES * Position_size
renderables:      resb MAX_ENTITIES * Renderable_size
move_intents:     resb MAX_ENTITIES * MoveIntent_size
viewsheds:        resb MAX_ENTITIES * Viewshed_size
healths:          resb MAX_ENTITIES * Health_size
combatants:       resb MAX_ENTITIES * Combatant_size
names:            resb MAX_ENTITIES * Name_size
attack_intents:   resb MAX_ENTITIES * AttackIntent_size
suffer_damages:   resb MAX_ENTITIES * SufferDamage_size
in_backpacks:     resb MAX_ENTITIES * InBackpack_size
healings:         resb MAX_ENTITIES * Healing_size
use_item_intents: resb MAX_ENTITIES * UseItemIntent_size

section .text

; void add_position(u32 id, i32 x, i32 y)
add_position:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    sub rsp, 8
    
    mov ebx, edi
    mov r12d, esi
    mov r13d, edx

    ; bool ecs_attach_component(u32 id, u64 component)
    mov esi, COMPONENT_POSITION
    call ecs_attach_component
    test al, al
    jz .exit
    
    lea rcx, [positions]
    mov [rcx + rbx*Position_size + Position.x], r12d
    mov [rcx + rbx*Position_size + Position.y], r13d

.exit:
    add rsp, 8
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

; void add_renderable(u32 id, u32 color, u32 glyph)
add_renderable:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    sub rsp, 8
    
    mov ebx, edi
    mov r12d, esi
    mov r13d, edx

    ; bool ecs_attach_component(u32 id, u64 component)
    mov esi, COMPONENT_RENDERABLE
    call ecs_attach_component
    test al, al
    jz .exit

    lea rcx, [renderables]
    mov [rcx + rbx*Renderable_size + Renderable.color], r12d
    mov [rcx + rbx*Renderable_size + Renderable.glyph], r13d

.exit:
    add rsp, 8
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

; void add_move_intent(u32 id, i32 dx, i32 dy)
add_move_intent:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    sub rsp, 8

    mov ebx, edi
    mov r12d, esi
    mov r13d, edx

    ; bool ecs_attach_component(u32 id, u64 component)
    mov esi, COMPONENT_MOVE_INTENT
    call ecs_attach_component
    test al, al
    jz .exit

    lea rcx, [move_intents]
    mov [rcx + rbx*MoveIntent_size + MoveIntent.dx], r12d
    mov [rcx + rbx*MoveIntent_size + MoveIntent.dy], r13d

.exit:
    add rsp, 8
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

; void add_viewshed(u32 id, u32 radius)
add_viewshed:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    mov ebx, edi
    mov r12d, esi

    ; bool ecs_attach_component(u32 id, u64 component)
    mov esi, COMPONENT_VIEWSHED
    call ecs_attach_component
    test al, al
    jz .exit

    lea rcx, [viewsheds]
    mov [rcx + rbx*Viewshed_size + Viewshed.radius], r12d

.exit:
    pop r12
    pop rbx
    pop rbp
    ret

; void add_health(u32 id, i32 max_hp)
;   rbx = id, r12 = max_hp
add_health:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    mov ebx, edi
    mov r12d, esi

    ; bool ecs_attach_component(u32 id, u64 component)
    mov esi, COMPONENT_HEALTH
    call ecs_attach_component
    test al, al
    jz .exit

    lea rcx, [healths]
    mov [rcx + rbx*Health_size + Health.hp], r12d
    mov [rcx + rbx*Health_size + Health.max_hp], r12d

.exit:
    pop r12
    pop rbx
    pop rbp
    ret

; void add_combatant(u32 id, i32 power, i32 defense)
;   rbx = id, r12 = power, r13 = defense
add_combatant:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    sub rsp, 8

    mov ebx, edi
    mov r12d, esi
    mov r13d, edx

    ; bool ecs_attach_component(u32 id, u64 component)
    mov esi, COMPONENT_COMBATANT
    call ecs_attach_component
    test al, al
    jz .exit

    lea rcx, [combatants]
    mov [rcx + rbx*Combatant_size + Combatant.power], r12d
    mov [rcx + rbx*Combatant_size + Combatant.defense], r13d

.exit:
    add rsp, 8
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

; void add_name(u32 id, const char *name)
;   rbx = id, r12 = name
add_name:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    mov ebx, edi
    mov r12, rsi

    ; bool ecs_attach_component(u32 id, u64 component)
    mov esi, COMPONENT_NAME
    call ecs_attach_component
    test al, al
    jz .exit

    lea rcx, [names]
    mov [rcx + rbx*Name_size + Name.name], r12

.exit:
    pop r12
    pop rbx
    pop rbp
    ret

; void add_attack_intent(u32 id, u32 target)
;   rbx = id, r12 = target
add_attack_intent:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    mov ebx, edi
    mov r12d, esi

    ; bool ecs_attach_component(u32 id, u64 component)
    mov esi, COMPONENT_ATTACK_INTENT
    call ecs_attach_component
    test al, al
    jz .exit

    lea rcx, [attack_intents]
    mov [rcx + rbx*AttackIntent_size + AttackIntent.target], r12d

.exit:
    pop r12
    pop rbx
    pop rbp
    ret

; void add_suffer_damage(u32 id, i32 amount)
;   rbx = id, r12 = amount
add_suffer_damage:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    mov ebx, edi
    mov r12d, esi
    cmp ebx, MAX_ENTITIES
    jae .exit

    lea rcx, [ecs_masks]
    test qword [rcx + rbx*8], COMPONENT_SUFFER_DAMAGE
    jnz .accumulate

    ; bool ecs_attach_component(u32 id, u64 component)
    mov esi, COMPONENT_SUFFER_DAMAGE
    call ecs_attach_component
    test al, al
    jz .exit

    lea rcx, [suffer_damages]
    mov [rcx + rbx*SufferDamage_size + SufferDamage.amount], r12d
    jmp .exit

.accumulate:
    lea rcx, [suffer_damages]
    add [rcx + rbx*SufferDamage_size + SufferDamage.amount], r12d

.exit:
    pop r12
    pop rbx
    pop rbp
    ret

; const char *entity_name(u32 id)
entity_name:
    mov eax, edi
    cmp eax, MAX_ENTITIES
    jae .unknown

    lea rcx, [ecs_masks]
    test qword [rcx + rax*8], COMPONENT_NAME
    jz .unknown

    lea rcx, [names]
    mov rax, [rcx + rax*Name_size + Name.name]
    ret

.unknown:
    lea rax, [unknown_name]
    ret

; void add_in_backpack(u32 id, u32 owner)
;   rbx = id, r12 = owner
add_in_backpack:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    mov ebx, edi
    mov r12d, esi

    ; bool ecs_attach_component(u32 id, u64 component)
    mov esi, COMPONENT_IN_BACKPACK
    call ecs_attach_component
    test al, al
    jz .exit

    lea rcx, [in_backpacks]
    mov [rcx + rbx*InBackpack_size + InBackpack.owner], r12d

.exit:
    pop r12
    pop rbx
    pop rbp
    ret

; void add_healing(u32 id, i32 amount)
;   rbx = id, r12 = amount
add_healing:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    mov ebx, edi
    mov r12d, esi

    ; bool ecs_attach_component(u32 id, u64 component)
    mov esi, COMPONENT_HEALING
    call ecs_attach_component
    test al, al
    jz .exit

    lea rcx, [healings]
    mov [rcx + rbx*Healing_size + Healing.amount], r12d

.exit:
    pop r12
    pop rbx
    pop rbp
    ret

; void add_use_item_intent(u32 id, u32 item)
;   rbx = id, r12 = item
add_use_item_intent:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    mov ebx, edi
    mov r12d, esi

    ; bool ecs_attach_component(u32 id, u64 component)
    mov esi, COMPONENT_USE_ITEM_INTENT
    call ecs_attach_component
    test al, al
    jz .exit

    lea rcx, [use_item_intents]
    mov [rcx + rbx*UseItemIntent_size + UseItemIntent.item], r12d

.exit:
    pop r12
    pop rbx
    pop rbp
    ret

; u32 item_at(i32 x, i32 y)
item_at:
    lea r8, [ecs_masks]
    lea r9, [positions]
    xor ecx, ecx

.loop:
    mov rax, [r8 + rcx*8]
    and rax, ITEM_ON_MAP
    cmp rax, ITEM_ON_MAP
    jne .next
    cmp edi, [r9 + rcx*Position_size + Position.x]
    jne .next
    cmp esi, [r9 + rcx*Position_size + Position.y]
    je .found

.next:
    inc ecx
    cmp ecx, MAX_ENTITIES
    jb .loop

    mov eax, INVALID_ENTITY
    ret

.found:
    mov eax, ecx
    ret

; u32 backpack_count(u32 owner)
backpack_count:
    lea r8, [ecs_masks]
    lea r9, [in_backpacks]
    xor ecx, ecx
    xor eax, eax

.loop:
    test qword [r8 + rcx*8], COMPONENT_IN_BACKPACK
    jz .next
    cmp edi, [r9 + rcx*InBackpack_size + InBackpack.owner]
    jne .next
    inc eax

.next:
    inc ecx
    cmp ecx, MAX_ENTITIES
    jb .loop
    ret

; u32 backpack_find(u32 owner, u64 required)
backpack_find:
    or rsi, COMPONENT_IN_BACKPACK
    lea r8, [ecs_masks]
    lea r9, [in_backpacks]
    xor ecx, ecx

.loop:
    mov rax, [r8 + rcx*8]
    and rax, rsi
    cmp rax, rsi
    jne .next
    cmp edi, [r9 + rcx*InBackpack_size + InBackpack.owner]
    je .found

.next:
    inc ecx
    cmp ecx, MAX_ENTITIES
    jb .loop

    mov eax, INVALID_ENTITY
    ret

.found:
    mov eax, ecx
    ret

; bool player_alive(void)
player_alive:
    lea rcx, [ecs_masks]
    xor edx, edx

.loop:
    mov rax, [rcx + rdx*8]
    and rax, COMPONENT_PLAYER | COMPONENT_DEAD
    cmp rax, COMPONENT_PLAYER
    je .alive
    inc edx
    cmp edx, MAX_ENTITIES
    jb .loop

    xor eax, eax
    ret

.alive:
    mov eax, 1
    ret

; u32 player_entity(void)
player_entity:
    lea rcx, [ecs_masks]
    xor eax, eax

.loop:
    test qword [rcx + rax*8], COMPONENT_PLAYER
    jnz .found
    inc eax
    cmp eax, MAX_ENTITIES
    jb .loop

    mov eax, INVALID_ENTITY

.found:
    ret

; u32 backpack_nth(u32 owner, u32 n)
backpack_nth:
    lea r8, [ecs_masks]
    lea r9, [in_backpacks]
    xor ecx, ecx

.loop:
    test qword [r8 + rcx*8], COMPONENT_IN_BACKPACK
    jz .next
    cmp edi, [r9 + rcx*InBackpack_size + InBackpack.owner]
    jne .next
    test esi, esi
    jz .found
    dec esi

.next:
    inc ecx
    cmp ecx, MAX_ENTITIES
    jb .loop

    mov eax, INVALID_ENTITY
    ret

.found:
    mov eax, ecx
    ret
