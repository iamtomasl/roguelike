default rel

SYS_EXIT_GROUP equ 231

SDL_INIT_VIDEO     equ 0x00000020
SDL_EVENT_QUIT     equ 0x100
SDL_EVENT_KEY_DOWN equ 0x300
SDLK_ESCAPE        equ 0x1b
SDL_EVENT_SIZE     equ 128

WINDOW_WIDTH  equ 800
WINDOW_HEIGHT equ 600

; struct SDL_CommonEvent { Uint32 type; Uint32 reserved; Uint64 timestamp; }
struc SDL_CommonEvent
    .type:      resd 1
    .reserved:  resd 1
    .timestamp: resq 1
endstruc

; struct SDL_KeyboardEvent { Uint32 type; Uint32 reserved; Uint64 timestamp; SDL_WindowID windowID;
;                            SDL_KeyboardID which; SDL_Scancode scancode; SDL_Keycode key;
;                            SDL_Keymod mod; Uint16 raw; bool down; bool repeat; }
struc SDL_KeyboardEvent
    .type:      resd 1
    .reserved:  resd 1
    .timestamp: resq 1
    .windowID:  resd 1
    .which:     resd 1
    .scancode:  resd 1
    .key:       resd 1
    .mod:       resw 1
    .raw:       resw 1
    .down:      resb 1
    .repeat:    resb 1
endstruc

extern SDL_Init
extern SDL_Quit
extern SDL_GetError
extern SDL_Log
extern SDL_PollEvent
extern SDL_CreateWindow
extern SDL_DestroyWindow
extern SDL_CreateRenderer
extern SDL_DestroyRenderer
extern SDL_SetRenderVSync
extern SDL_SetRenderDrawColor
extern SDL_RenderClear
extern SDL_RenderPresent

section .rodata
window_title: db "roguelike", 0
error_format: db "%s", 0

section .bss
alignb 8
event: resb SDL_EVENT_SIZE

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

    ; bool SDL_SetRenderVSync(SDL_Renderer *renderer, int vsync)
    mov rdi, r13
    mov esi, 1
    call SDL_SetRenderVSync wrt ..plt
    test al, al
    jz .error

.frame:
.poll:
    ; bool SDL_PollEvent(SDL_Event *event)
    lea rdi, [event]
    call SDL_PollEvent wrt ..plt
    test al, al
    jz .render

    mov eax, [event + SDL_CommonEvent.type]
    cmp eax, SDL_EVENT_QUIT
    je .done
    cmp eax, SDL_EVENT_KEY_DOWN
    jne .poll
    cmp dword [event + SDL_KeyboardEvent.key], SDLK_ESCAPE
    je .done
    jmp .poll

.render:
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

    jmp .frame

.done:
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
    mov edi, ebx
    syscall
