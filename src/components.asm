default rel

%include "components.inc"

extern ecs_attach_component

global positions
global renderables
global add_position
global add_renderable

section .bss
alignb 8
positions:   resb MAX_ENTITIES * Position_size
renderables: resb MAX_ENTITIES * Renderable_size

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

; void add_renderable(u32 id, u32 color)
add_renderable:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    
    mov ebx, edi
    mov r12d, esi

    ; bool ecs_attach_component(u32 id, u64 component)
    mov esi, COMPONENT_RENDERABLE
    call ecs_attach_component
    test al, al
    jz .exit

    lea rcx, [renderables]
    mov [rcx + rbx*Renderable_size + Renderable.color], r12d

.exit:
    pop r12
    pop rbx
    pop rbp
    ret
