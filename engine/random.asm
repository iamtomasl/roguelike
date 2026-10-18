default rel

extern platform_random

global random_seed
global random_range

section .bss
align 8
random_state: resq 1

section .text

; void random_seed(u64 seed)
random_seed:
    mov [random_state], rdi
    ret

; i32 random_range(i32 min, i32 max)
;   rbx = min
random_range:
    push rbp
    mov rbp, rsp
    push rbx
    sub rsp, 8

    mov ebx, edi

    ; i32 platform_random(u64 *state, i32 n)
    sub esi, edi
    inc esi
    lea rdi, [random_state]
    call platform_random

    add eax, ebx

    add rsp, 8
    pop rbx
    pop rbp
    ret
