default rel

%include "game.inc"

extern log_line
extern draw_text

global render_log

section .text

; void render_log(void *sheet)
;   rbx = line index, r12 = sheet
render_log:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    mov r12, rdi
    xor ebx, ebx

.line:
    ; const char *log_line(u32 index)
    mov edi, ebx
    call log_line
    test rax, rax
    jz .exit

    ; void draw_text(void *sheet, i32 x, i32 y, const char *text, u32 color)
    mov rdi, r12
    xor esi, esi
    lea edx, [rbx + LOG_FIRST_ROW]
    mov rcx, rax
    mov r8d, LOG_COLOR
    call draw_text

    inc ebx
    cmp ebx, LOG_LINES
    jb .line

.exit:
    pop r12
    pop rbx
    pop rbp
    ret
