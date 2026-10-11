default rel

%include "components.inc"

FOV_REQUIRED equ COMPONENT_PLAYER | COMPONENT_POSITION | COMPONENT_VIEWSHED

; struct Octant { i32 xx; i32 xy; i32 yx; i32 yy; }
struc Octant
    .xx: resd 1
    .xy: resd 1
    .yx: resd 1
    .yy: resd 1
endstruc

; struct CastLightLocals { i32 radius; i32 threshold; float start; float end; float new_start;
;                          float l_slope; float r_slope; i32 map_x; i32 map_y; i32 blocked; }
struc CastLightLocals
    .radius:    resd 1
    .threshold: resd 1
    .start:     resd 1
    .end:       resd 1
    .new_start: resd 1
    .l_slope:   resd 1
    .r_slope:   resd 1
    .map_x:     resd 1
    .map_y:     resd 1
    .blocked:   resd 1
endstruc

%macro octant 4
    istruc Octant
        at Octant.xx, dd %1
        at Octant.xy, dd %2
        at Octant.yx, dd %3
        at Octant.yy, dd %4
    iend
%endmacro

extern ecs_masks
extern positions
extern viewsheds
extern map_clear_visible
extern map_mark_visible
extern map_is_transparent

global system_fov

section .rodata
align 4
float_one:  dd 1.0
float_half: dd 0.5

octants:
    octant  1,  0,  0,  1
    octant  0,  1,  1,  0
    octant  0, -1,  1,  0
    octant -1,  0,  0,  1
    octant -1,  0,  0, -1
    octant  0, -1, -1,  0
    octant  0,  1, -1,  0
    octant  1,  0,  0, -1
octants_end:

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

    ; void shadowcast(i32 cx, i32 cy, i32 radius)
    call shadowcast

.next:
    inc ebx
    cmp ebx, MAX_ENTITIES
    jb .loop

    pop r12
    pop rbx
    pop rbp
    ret

; void shadowcast(i32 cx, i32 cy, i32 radius)
shadowcast:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14

    mov r12d, edi
    mov r13d, esi
    mov r14d, edx

    ; void map_mark_visible(i32 x, i32 y)
    call map_mark_visible

    lea rbx, [octants]

.octant:
    ; void cast_light(i32 cx, i32 cy, i32 row, float start, float end, i32 radius, const Octant *octant)
    mov edi, r12d
    mov esi, r13d
    mov edx, 1
    movss xmm0, [float_one]
    xorps xmm1, xmm1
    mov ecx, r14d
    mov r8, rbx
    call cast_light

    add rbx, Octant_size
    lea rax, [octants_end]
    cmp rbx, rax
    jb .octant

    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

; void cast_light(i32 cx, i32 cy, i32 row, float start, float end, i32 radius, const Octant *octant)
cast_light:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, CastLightLocals_size

    mov r14d, edi
    mov r15d, esi
    mov r12d, edx
    mov r13, r8
    mov [rsp + CastLightLocals.radius], ecx
    movss [rsp + CastLightLocals.start], xmm0
    movss [rsp + CastLightLocals.end], xmm1

    mov eax, ecx
    imul eax, eax
    add eax, ecx
    mov [rsp + CastLightLocals.threshold], eax

    ucomiss xmm0, xmm1
    jb .exit

.row:
    cmp r12d, [rsp + CastLightLocals.radius]
    jg .exit

    mov dword [rsp + CastLightLocals.blocked], 0
    mov ebx, r12d
    neg ebx

.cell:
    mov eax, ebx
    imul eax, [r13 + Octant.xx]
    mov ecx, r12d
    neg ecx
    imul ecx, [r13 + Octant.xy]
    add eax, ecx
    add eax, r14d
    mov [rsp + CastLightLocals.map_x], eax

    mov eax, ebx
    imul eax, [r13 + Octant.yx]
    mov ecx, r12d
    neg ecx
    imul rcx, [r13 + Octant.yy]
    add eax, ecx
    add eax, r15d
    mov [rsp + CastLightLocals.map_y], eax

    cvtsi2ss xmm2, ebx
    mov eax, r12d
    neg eax
    cvtsi2ss xmm3, eax
    movss xmm4, [float_half]

    movaps xmm0, xmm2
    subss xmm0, xmm4
    movaps xmm1, xmm3
    addss xmm1, xmm4
    divss xmm0, xmm1
    movss [rsp + CastLightLocals.l_slope], xmm0

    movaps xmm0, xmm2
    addss xmm0, xmm4
    movaps xmm1, xmm3
    subss xmm1, xmm4
    divss xmm0, xmm1
    movss [rsp + CastLightLocals.r_slope], xmm0

    movss xmm1, [rsp + CastLightLocals.start]
    ucomiss xmm1, xmm0
    jb .next_cell

    movss xmm1, [rsp + CastLightLocals.end]
    ucomiss xmm1, [rsp + CastLightLocals.l_slope]
    ja .end_row

    mov eax, ebx
    imul eax, eax
    mov ecx, r12d
    imul ecx, ecx
    add eax, ecx
    cmp eax, [rsp + CastLightLocals.threshold]
    jg .check_blocked

    ; void map_mark_visible(i32 x, i32 y)
    mov edi, [rsp + CastLightLocals.map_x]
    mov esi, [rsp + CastLightLocals.map_y]
    call map_mark_visible

.check_blocked:
    ; bool map_is_transparent(i32 x, i32 y)
    mov edi, [rsp + CastLightLocals.map_x]
    mov esi, [rsp + CastLightLocals.map_y]
    call map_is_transparent

    cmp dword [rsp + CastLightLocals.blocked], 0
    je .not_blocked

    test al, al
    jnz .light_resumes

    movss xmm0, [rsp + CastLightLocals.r_slope]
    movss [rsp + CastLightLocals.new_start], xmm0
    jmp .next_cell

.light_resumes:
    mov dword [rsp + CastLightLocals.blocked], 0
    movss xmm0, [rsp + CastLightLocals.new_start]
    movss [rsp + CastLightLocals.start], xmm0
    jmp .next_cell

.not_blocked:
    test al, al
    jnz .next_cell
    cmp r12d, [rsp + CastLightLocals.radius]
    jge .next_cell

    mov dword [rsp + CastLightLocals.blocked], 1

    ; void cast_light(i32 cx, i32 cy, i32 row, float start, float end, i32 radius, const Octant *octant)
    mov edi, r14d
    mov esi, r15d
    lea edx, [r12 + 1]
    movss xmm0, [rsp + CastLightLocals.start]
    movss xmm1, [rsp + CastLightLocals.l_slope]
    mov ecx, [rsp + CastLightLocals.radius]
    mov r8, r13
    call cast_light

    movss xmm0, [rsp + CastLightLocals.r_slope]
    movss [rsp + CastLightLocals.new_start], xmm0

.next_cell:
    inc ebx
    cmp ebx, 0
    jle .cell

.end_row:
    cmp dword [rsp + CastLightLocals.blocked], 0
    jne .exit
    inc r12d
    jmp .row

.exit:
    add rsp, CastLightLocals_size
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
