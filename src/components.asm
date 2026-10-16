default rel

%include "components.inc"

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

section .rodata
unknown_name: db "Something", 0

section .bss
alignb 8
positions:      resb MAX_ENTITIES * Position_size
renderables:    resb MAX_ENTITIES * Renderable_size
move_intents:   resb MAX_ENTITIES * MoveIntent_size
viewsheds:      resb MAX_ENTITIES * Viewshed_size
healths:        resb MAX_ENTITIES * Health_size
combatants:     resb MAX_ENTITIES * Combatant_size
names:          resb MAX_ENTITIES * Name_size
attack_intents: resb MAX_ENTITIES * AttackIntent_size
suffer_damages: resb MAX_ENTITIES * SufferDamage_size
in_backpacks:   resb MAX_ENTITIES * InBackpack_size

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
