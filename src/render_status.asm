default rel

%include "components.inc"
%include "game.inc"

STATUS_REQUIRED   equ COMPONENT_PLAYER | COMPONENT_HEALTH
MESSAGE_SIZE      equ 64
GLYPH_FULL_BLOCK  equ 219
GLYPH_LIGHT_SHADE equ 176

extern ecs_masks
extern healths
extern platform_format
extern draw_text
extern draw_glyph

global render_status

section .rodata
health_format: db "HP: %d/%d", 0

section .text

; void render_status(void *sheet)
;   rbx = bar cell, r12 = sheet, r13 = filled cells, r14 = hp, r15 = max hp
render_status:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, MESSAGE_SIZE + 8

    mov r12, rdi

    lea rcx, [ecs_masks]
    xor edx, edx

.find_player:
    mov rax, [rcx + rdx*8]
    and rax, STATUS_REQUIRED
    cmp rax, STATUS_REQUIRED
    je .found_player
    inc edx
    cmp edx, MAX_ENTITIES
    jb .find_player
    jmp .exit

.found_player:
    lea rcx, [healths]
    mov r14d, [rcx + rdx*Health_size + Health.hp]
    mov r15d, [rcx + rdx*Health_size + Health.max_hp]
    xor eax, eax
    cmp r14d, 0
    cmovl r14d, eax

    ; u32 platform_format(char *buf, u32 size, const char *fmt, u64 a, u64 b, u64 c)
    mov rdi, rsp
    mov esi, MESSAGE_SIZE
    lea rdx, [health_format]
    mov ecx, r14d
    mov r8d, r15d
    call platform_format

    ; void draw_text(void *sheet, i32 x, i32 y, const chat *text, u32 color)
    mov rdi, r12
    xor esi, esi
    mov edx, STATUS_ROW
    mov rcx, rsp
    mov r8d, STATUS_COLOR
    call draw_text

    xor r13d, r13d
    test r15d, r15d
    jle .bar

    imul eax, r14d, HEALTH_BAR_WIDTH
    add eax, r15d
    dec eax
    xor edx, edx
    div r15d
    mov r13d, eax

.bar:
    xor ebx, ebx

.cell:
    mov ecx, GLYPH_LIGHT_SHADE
    mov r8d, HEALTH_EMPTY_COLOR
    mov eax, GLYPH_FULL_BLOCK
    mov r9d, HEALTH_FULL_COLOR
    cmp ebx, r13d
    cmovb ecx, eax
    cmovb r8d, r9d

    ; void draw_glyph(void *sheet, i32 x, i32 y, u32 glyph, u32 color)
    mov rdi, r12
    lea esi, [rbx + HEALTH_BAR_COLUMN]
    mov edx, STATUS_ROW
    call draw_glyph

    inc ebx
    cmp ebx, HEALTH_BAR_WIDTH
    jb .cell

.exit:
    add rsp, MESSAGE_SIZE + 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
    
