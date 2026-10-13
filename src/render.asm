default rel

%include "game.inc"

extern platform_fill_rect
extern platform_draw_texture_region

global draw_glyph
global fill_cell
global draw_text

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
