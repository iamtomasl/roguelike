default rel

SYS_EXIT_GROUP equ 231

section .text
global _start

_start:
    ; void exit_group(int status)
    mov eax, SYS_EXIT_GROUP
    xor edi, edi
    syscall
