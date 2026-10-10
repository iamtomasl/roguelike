default rel

%include "components.inc"

extern ecs_attach_component

global positions
global renderables
global move_intents
global viewsheds
global add_position
global add_renderable
global add_move_intent
global add_viewshed

section .bss
alignb 8
positions:    resb MAX_ENTITIES * Position_size
renderables:  resb MAX_ENTITIES * Renderable_size
move_intents: resb MAX_ENTITIES * MoveIntent_size
viewsheds:    resb MAX_ENTITIES * Viewshed_size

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
