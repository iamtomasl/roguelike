default rel

%include "game.inc"

GAME_OVER_X      equ 5
GAME_OVER_Y      equ 10
GAME_OVER_WIDTH  equ 30
GAME_OVER_HEIGHT equ 5
BOX_COLOR        equ 0x8c8ca0ff
DEATH_COLOR      equ 0xd04040ff
TEXT_COLOR       equ 0xc8c8c8ff

extern draw_box
extern draw_text

global render_game_over

section .rodata
death_message: db "You died.", 0
quit_hint:     db "Press Esc to quit.", 0

section .text

; void render_game_over(void *sheet)
;   rbx = sheet
render_game_over:
    push rbp
    mov rbp, rsp
    push rbx
    sub rsp, 8

    mov rbx, rdi

    ; void draw_box(void *sheet, i32 x, i32 y, i32 w, i32 h, u32 color)
    mov rdi, rbx
    mov esi, GAME_OVER_X
    mov edx, GAME_OVER_Y
    mov ecx, GAME_OVER_WIDTH
    mov r8d, GAME_OVER_HEIGHT
    mov r9d, BOX_COLOR
    call draw_box

    ; void draw_text(void *sheet, i32 x, i32 y, const char *text, u32 color)
    mov rdi, rbx
    mov esi, GAME_OVER_X + 2
    mov edx, GAME_OVER_Y + 1
    lea rcx, [death_message]
    mov r8d, DEATH_COLOR
    call draw_text

    ; void draw_text(void *sheet, i32 x, i32 y, const char *text, u32 color)
    mov rdi, rbx
    mov esi, GAME_OVER_X + 2
    mov edx, GAME_OVER_Y + 3
    lea rcx, [quit_hint]
    mov r8d, TEXT_COLOR
    call draw_text

    add rsp, 8
    pop rbx
    pop rbp
    ret
