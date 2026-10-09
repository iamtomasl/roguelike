default rel

%include "game.inc"

extern platform_fill_rect
extern platform_draw_texture_region

global draw_glyph
global fill_cell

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
