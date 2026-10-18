default rel

%include "game.inc"

extern platform_fill_rect
extern platform_draw_texture_region

global draw_glyph
global fill_cell
global draw_text
global draw_box

section .rodata
box_glyphs:
    db 218, 196, 191
    db 179,   0, 179
    db 192, 196, 217

section .text

; void draw_glyph(void *sheet, i32 x, i32 y, u32 glyph, u32 color)
draw_glyph:
    mov eax, ecx
    and eax, 15
    imul eax, eax, GLYPH_SIZE
    cvtsi2ss xmm0, eax
    mov eax, ecx
    shr eax, 4
    imul eax, eax, GLYPH_SIZE
    cvtsi2ss xmm1, eax
    mov eax, GLYPH_SIZE
    cvtsi2ss xmm2, eax
    movaps xmm3, xmm2

    imul esi, esi, CELL_SIZE
    cvtsi2ss xmm4, esi
    imul edx, edx, CELL_SIZE
    cvtsi2ss xmm5, edx
    mov eax, CELL_SIZE
    cvtsi2ss xmm6, eax
    movaps xmm7, xmm6

    mov esi, r8d

    ; void platform_draw_texture_region(void *texture, float sx, float sy, float sw, float sh,
    ;                                   float dx, float dy, float dw, float dh, u32 color)
    jmp platform_draw_texture_region

; void fill_cell(i32 x, i32 y, u32 color)
fill_cell:
    imul edi, edi, CELL_SIZE
    cvtsi2ss xmm0, edi
    imul esi, esi, CELL_SIZE
    cvtsi2ss xmm1, esi
    mov eax, CELL_SIZE
    cvtsi2ss xmm2, eax
    movaps xmm3, xmm2

    mov edi, edx

    ; void platform_fill_rect(float x, float y, float w, float h, u32 color)
    jmp platform_fill_rect

; void draw_text(void *sheet, i32 x, i32 y, const char *text, u32 color)
;   rbx = text, r12 = sheet, r13 = x, r14 = y, r15 = color
draw_text:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 8

    mov r12, rdi
    mov r13d, esi
    mov r14d, edx
    mov rbx, rcx
    mov r15d, r8d

.character:
    movzx ecx, byte [rbx]
    test ecx, ecx
    jz .exit
    cmp r13d, SCREEN_COLUMNS
    jge .exit

    ; void draw_glyph(void *sheet, i32 x, i32 y, u32 glyph, u32 color)
    mov rdi, r12
    mov esi, r13d
    mov edx, r14d
    mov r8d, r15d
    call draw_glyph

    inc rbx
    inc r13d
    jmp .character

.exit:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

; struct BoxLocals { i32 x; i32 y; u32 color; u32 padding; }
struc BoxLocals
    .x:       resd 1
    .y:       resd 1
    .color:   resd 1
    .padding: resd 1
endstruc

; void draw_box(void *sheet, i32 x, i32 y, i32 w, i32 h, u32 color)
;   rbx = row, r12 = column, r13 = sheet, r14 = w, r15 = h
draw_box:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, BoxLocals_size + 8

    mov r13, rdi
    mov [rsp + BoxLocals.x], esi
    mov [rsp + BoxLocals.y], edx
    mov r14d, ecx
    mov r15d, r8d
    mov [rsp + BoxLocals.color], r9d
    xor ebx, ebx

.row:
    xor r12d, r12d

.column:
    ; void fill_cell(i32 x, i32 y, u32 color)
    mov edi, [rsp + BoxLocals.x]
    add edi, r12d
    mov esi, [rsp + BoxLocals.y]
    add esi, ebx
    mov edx, BACKGROUND_COLOR
    call fill_cell

    mov eax, 1
    xor ecx, ecx
    mov edx, 2
    test ebx, ebx
    cmovz eax, ecx
    lea r8d, [r15 - 1]
    cmp ebx, r8d
    cmove eax, edx
    imul eax, eax, 3

    mov r9d, 1
    test r12d, r12d
    cmovz r9d, ecx
    lea r8d, [r14 - 1]
    cmp r12d, r8d
    cmove r9d, edx
    add eax, r9d

    lea rcx, [box_glyphs]
    movzx ecx, byte [rcx + rax]
    test ecx, ecx
    jz .next_column

    ; void draw_glyph(void *sheet, i32 x, i32 y, u32 glyph, u32 color)
    mov rdi, r13
    mov esi, [rsp + BoxLocals.x]
    add esi, r12d
    mov edx, [rsp + BoxLocals.y]
    add edx, ebx
    mov r8d, [rsp + BoxLocals.color]
    call draw_glyph

.next_column:
    inc r12d
    cmp r12d, r14d
    jb .column

    inc ebx
    cmp ebx, r15d
    jb .row

    add rsp, BoxLocals_size + 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
