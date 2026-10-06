default rel

SYS_EXIT_GROUP equ 231

SDL_INIT_VIDEO equ 0x00000020

WINDOW_WIDTH  equ 800
WINDOW_HEIGHT equ 600
PRESENT_MS    equ 2000

extern SDL_Init
extern SDL_Quit
extern SDL_GetError
extern SDL_Log
extern SDL_Delay
extern SDL_CreateWindow
extern SDL_DestroyWindow
extern SDL_CreateRenderer
extern SDL_DestroyRenderer
extern SDL_SetRenderDrawColor
extern SDL_RenderClear
extern SDL_RenderPresent

section .rodata
window_title: db "roguelike", 0
error_format: db "%s", 0

section .text
global _start

_start:
    mov ebx, 1
    xor r12d, r12d
    xor r13d, r13d

    ; bool SDL_Init(SDL_InitFlags flags)
    mov edi, SDL_INIT_VIDEO
    call SDL_Init wrt ..plt
    test al, al
    jz .error

    ; SDL_Window *SDL_CreateWindow(const char *title, int w, int h, SDL_WindowFlags flags)
    lea rdi, [window_title]
    mov esi, WINDOW_WIDTH
    mov edx, WINDOW_HEIGHT
    xor ecx, ecx
    call SDL_CreateWindow wrt ..plt
    test rax, rax
    jz .error
    mov r12, rax

    ; SDL_Renderer *SDL_CreateRenderer(SDL_Window *window, const char *name)
    mov rdi, r12
    xor esi, esi
    call SDL_CreateRenderer wrt ..plt
    test rax, rax
    jz .error
    mov r13, rax

    ; bool SDL_SetRenderDrawColor(SDL_Renderer *renderer, Uint8 r, Uint8 g, Uint8 b, Uint8 a)
    mov rdi, r13
    mov esi, 0x14
    mov edx, 0x14
    mov ecx, 0x1e
    mov r8d, 0xff
    call SDL_SetRenderDrawColor wrt ..plt
    test al, al
    jz .error

    ; bool SDL_RenderClear(SDL_Renderer *renderer)
    mov rdi, r13
    call SDL_RenderClear wrt ..plt
    test al, al
    jz .error

    ; bool SDL_RenderPresent(SDL_Renderer *renderer)
    mov rdi, r13
    call SDL_RenderPresent wrt ..plt
    test al, al
    jz .error

    ; void SDL_Delay(Uint32 ms)
    mov edi, PRESENT_MS
    call SDL_Delay wrt ..plt

    xor ebx, ebx
    jmp .cleanup

.error:
    ; const char *SDL_GetError(void)
    call SDL_GetError wrt ..plt

    ; void SDL_Log(const char *fmt, ...)
    lea rdi, [error_format]
    mov rsi, rax
    xor eax, eax
    call SDL_Log wrt ..plt

.cleanup:
    test r13, r13
    jz .destroy_window

    ; void SDL_DestroyRenderer(SDL_Renderer *renderer)
    mov rdi, r13
    call SDL_DestroyRenderer wrt ..plt

.destroy_window:
    test r12, r12
    jz .quit

    ; void SDL_DestroyWindow(SDL_Window *window)
    mov rdi, r12
    call SDL_DestroyWindow wrt ..plt
    
.quit:
    ; void SDL_Quit(void)
    call SDL_Quit wrt ..plt

    ; void exit_group(int status)
    mov eax, SYS_EXIT_GROUP
    xor edi, ebx
    syscall
