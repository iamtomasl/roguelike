default rel

SDL_INIT_VIDEO     equ 0x00000020
SDL_EVENT_QUIT     equ 0x100
SDL_EVENT_KEY_DOWN equ 0x300
SDLK_ESCAPE        equ 0x1b
SDL_EVENT_SIZE     equ 128

CELL_SIZE     equ 20

; struct SDL_FRect { float x; float y; float w; float h; }
struc SDL_FRect
    .x: resd 1
    .y: resd 1
    .w: resd 1
    .h: resd 1
endstruc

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
extern SDL_RenderFillRect

global platform_init
global platform_shutdown
global platform_log_error
global platform_handle_events
global platform_begin_render
global platform_end_render
global platform_draw_cell

section .rodata
error_format: db "%s", 0

section .bss
alignb 8
window:   resq 1
renderer: resq 1
event:    resb SDL_EVENT_SIZE

section .text

; bool platform_init(const char *title, i32 width, i32 height)
platform_init:
    push rbp
    mov rbp, rsp
    push r12
    push r13
    push r14
    sub rsp, 8

    mov r12, rdi
    mov r13d, esi
    mov r14d, edx

    ; bool SDL_Init(SDL_InitFlags flags)
    mov edi, SDL_INIT_VIDEO
    call SDL_Init wrt ..plt
    test al, al
    jz .fail

    ; SDL_Window *SDL_CreateWindow(const char *title, int w, int h, SDL_WindowFlags flags)
    mov rdi, r12
    mov esi, r13d
    mov edx, r14d
    xor ecx, ecx
    call SDL_CreateWindow wrt ..plt
    test rax, rax
    jz .fail
    mov [window], rax

    ; SDL_Renderer *SDL_CreateRenderer(SDL_Window *window, const char *name)
    mov rdi, [window]
    xor esi, esi
    call SDL_CreateRenderer wrt ..plt
    test rax, rax
    jz .fail
    mov [renderer], rax

    ; bool SDL_SetRenderVSync(SDL_Renderer *renderer, int vsync)
    mov rdi, [renderer]
    mov esi, 1
    call SDL_SetRenderVSync wrt ..plt
    test al, al
    jz .fail

    mov eax, 1
    jmp .exit

.fail:
    xor eax, eax

.exit:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbp
    ret

; void platform_shutdown(void)
platform_shutdown:
    push rbp
    mov rbp, rsp

    mov rdi, [renderer]
    test rdi, rdi
    jz .destroy_window

    ; void SDL_DestroyRenderer(SDL_Renderer *renderer)
    call SDL_DestroyRenderer wrt ..plt
    mov qword [renderer], 0

.destroy_window:
    mov rdi, [window]
    test rdi, rdi
    jz .quit

    ; void SDL_DestroyWindow(SDL_Window *window)
    call SDL_DestroyWindow wrt ..plt
    mov qword [window], 0

.quit:
    ; void SDL_Quit(void)
    call SDL_Quit wrt ..plt

    pop rbp
    ret

; void platform_log_error(void)
platform_log_error:
    push rbp
    mov rbp, rsp

    ; const char *SDL_GetError(void)
    call SDL_GetError wrt ..plt

    ; void SDL_Log(const char *fmt, ...)
    lea rdi, [error_format]
    mov rsi, rax
    xor eax, eax
    call SDL_Log wrt ..plt

    pop rbp
    ret

; bool platform_handle_events(void)
platform_handle_events:
    push rbp
    mov rbp, rsp

.poll:
    ; bool SDL_PollEvent(SDL_Event *event)
    lea rdi, [event]
    call SDL_PollEvent wrt ..plt
    test al, al
    jz .keep_running

    mov eax, [event + SDL_CommonEvent.type]
    cmp eax, SDL_EVENT_QUIT
    je .stop_running
    cmp eax, SDL_EVENT_KEY_DOWN
    jne .poll
    cmp dword [event + SDL_KeyboardEvent.key], SDLK_ESCAPE
    je .stop_running
    jmp .poll

.keep_running:
    mov eax, 1
    pop rbp
    ret

.stop_running:
    xor eax, eax
    pop rbp
    ret

; bool platform_begin_render(u32 clear_color)
platform_begin_render:
    push rbp
    mov rbp, rsp

    ; bool set_draw_color(u32 color)
    call set_draw_color
    test al, al
    jz .fail

    ; bool SDL_RenderClear(SDL_Renderer *renderer)
    mov rdi, [renderer]
    call SDL_RenderClear wrt ..plt
    test al, al
    jz .fail

    mov eax, 1
    pop rbp
    ret

.fail:
    xor eax, eax
    pop rbp
    ret

; bool platform_end_render(void)
platform_end_render:
    push rbp
    mov rbp, rsp

    ; bool SDL_RenderPresent(SDL_Renderer *renderer)
    mov rdi, [renderer]
    call SDL_RenderPresent wrt ..plt

    pop rbp
    ret   

; void platform_draw_cell(i32 x, i32 y, u32 color)
platform_draw_cell:
    push rbp
    mov rbp, rsp
    sub rsp, SDL_FRect_size

    imul edi, edi, CELL_SIZE
    cvtsi2ss xmm0, edi
    movss [rsp + SDL_FRect.x], xmm0

    imul esi, esi, CELL_SIZE
    cvtsi2ss xmm0, esi
    movss [rsp + SDL_FRect.y], xmm0

    mov eax, CELL_SIZE
    cvtsi2ss xmm0, eax
    movss [rsp + SDL_FRect.w], xmm0
    movss [rsp + SDL_FRect.h], xmm0

    ; bool set_draw_color(u32 color)
    mov edi, edx
    call set_draw_color

    ; bool SDL_RenderFillRect(SDL_Renderer *renderer, const SDL_FRect *rect)
    mov rdi, [renderer]
    mov rsi, rsp
    call SDL_RenderFillRect wrt ..plt

    leave
    ret

; bool set_draw_color(u32 color)
set_draw_color:
    push rbp
    mov rbp, rsp

    mov eax, edi
    movzx r8d, al
    shr eax, 8
    movzx ecx, al
    shr eax, 8
    movzx edx, al
    shr eax, 8
    mov esi, eax

    ; bool SDL_SetRenderDrawColor(SDL_Renderer *renderer, Uint8 r, Uint8 g, Uint8 b, Uint8 a)
    mov rdi, [renderer]
    call SDL_SetRenderDrawColor wrt ..plt

    pop rbp
    ret
