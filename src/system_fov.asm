default rel

%include "components.inc"

FOV_REQUIRED equ COMPONENT_PLAYER | COMPONENT_POSITION | COMPONENT_VIEWSHED

extern ecs_masks
extern positions
extern viewsheds
extern map_clear_visible
extern map_mark_visible

global system_fov

section .text

; void system_fov(void)
system_fov:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    ; void map_clear_visible(void)
    call map_clear_visible

    xor ebx, ebx
    lea r12, [ecs_masks]

.loop:
    mov rax, [r12 + rbx*8]
    and rax, FOV_REQUIRED
    cmp rax, FOV_REQUIRED
    jne .next

    lea rcx, [positions]
    mov edi, [rcx + rbx*Position_size + Position.x]
    mov esi, [rcx + rbx*Position_size + Position.y]
    lea rcx, [viewsheds]
    mov edx, [rcx + rbx*Viewshed_size + Viewshed.radius]

    ; void mark_circle(i32 cx, i32 cy, i32 radius)
    call mark_circle

.next:
    inc ebx
    cmp ebx, MAX_ENTITIES
    jb .loop

    pop r12
    pop rbx
    pop rbp
    ret

; void mark_circle(i32 cx, i32 cy, i32 radius)
mark_circle:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 8

    mov r13d, edi
    mov r14d, esi
    mov r15d, edx

    mov eax, r15d
    imul eax, eax
    add eax, r15d
    mov [rsp], eax

    mov r12d, r15d
    neg r12d

.row:
    mov ebx, r15d
    neg ebx

.column:
    mov eax, ebx
    imul eax, eax
    mov ecx, r12d
    imul ecx, ecx
    add eax, ecx
    cmp eax, [rsp]
    jg .skip

    ; void map_mark_visible(i32 x, i32 y)
    lea edi, [r13 + rbx]
    lea esi, [r14 + r12]
    call map_mark_visible

.skip:
    inc ebx
    cmp ebx, r15d
    jle .column

    inc r12d
    cmp r12d, r15d
    jle .row

    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
