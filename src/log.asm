default rel

%include "game.inc"

LOG_LINE_SIZE equ 64

global log_add
global log_line
global log_clear

section .bss
alignb 4
log_next:  resd 1
log_count: resd 1
log_lines: resb LOG_LINES * LOG_LINE_SIZE

section .text

; void log_add(const char *text)
log_add:
    mov eax, [log_next]
    imul eax, eax, LOG_LINE_SIZE
    lea rdx, [log_lines]
    add rdx, rax
    xor ecx, ecx

.copy:
    mov al, [rdi + rcx]
    test al, al
    jz .terminate
    mov [rdx + rcx], al
    inc ecx
    cmp ecx, LOG_LINE_SIZE - 1
    jb .copy

.terminate:
    mov byte [rdx + rcx], 0

    mov eax, [log_next]
    inc eax
    cmp eax, LOG_LINES
    jb .store_next
    xor eax, eax

.store_next:
    mov [log_next], eax

    mov eax, [log_count]
    cmp eax, LOG_LINES
    jae .done
    inc eax
    mov [log_count], eax

.done:
    ret

; const char *log_line(u32 index)
log_line:
    cmp edi, [log_count]
    jae .none

    mov eax, [log_next]
    add eax, LOG_LINES
    sub eax, [log_count]
    add eax, edi
    cmp eax, LOG_LINES
    jb .slot
    sub eax, LOG_LINES

.slot:
    imul eax, eax, LOG_LINE_SIZE
    lea rdx, [log_lines]
    add rax, rdx
    ret

.none:
    xor eax, eax
    ret

; void log_clear(void)
log_clear:
    mov dword [log_next], 0
    mov dword [log_count], 0
    ret
