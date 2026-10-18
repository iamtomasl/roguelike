default rel

%include "platform.inc"

SYS_EXIT_GROUP equ 231

SDL_INIT_VIDEO               equ 0x00000020
SDL_EVENT_QUIT               equ 0x100
SDL_EVENT_KEY_DOWN           equ 0x300
SDL_EVENT_SIZE               equ 128
SDL_LOG_CATEGORY_APPLICATION equ 0
SDL_SCALEMODE_NEAREST        equ 0
SDL_BLENDMODE_BLEND          equ 0x00000001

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
extern SDL_LogError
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
extern SDL_DestroyTexture
extern SDL_SetTextureScaleMode
extern SDL_SetTextureBlendMode
extern SDL_SetTextureColorMod
extern SDL_SetTextureAlphaMod
extern SDL_RenderTexture
extern IMG_LoadTexture
extern SDL_snprintf
extern SDL_rand_r
extern SDL_GetPerformanceCounter

global platform_init
global platform_shutdown
global platform_exit
global platform_poll_event
global platform_begin_render
global platform_end_render
global platform_fill_rect
global platform_load_texture
global platform_destroy_texture
global platform_draw_texture_region
global platform_format
global platform_random
global platform_time_seed

section .rodata
error_format:               db "%s failed: %s", 0
ctx_init:                   db "SDL_Init", 0
ctx_create_window:          db "SDL_CreateWindow", 0
ctx_create_renderer:        db "SDL_CreateRenderer", 0
ctx_set_render_vsync:       db "SDL_SetRenderVSync", 0
ctx_set_render_draw_color:  db "SDL_SetRenderDrawColor", 0
ctx_render_clear:           db "SDL_RenderClear", 0
ctx_render_present:         db "SDL_RenderPresent", 0
ctx_img_load_texture:       db "IMG_LoadTexture", 0
ctx_set_texture_scale_mode: db "SDL_SetTextureScaleMode", 0
ctx_set_texture_blend_mode: db "SDL_SetTextureBlendMode", 0

section .bss
alignb 8
window:   resq 1
renderer: resq 1
sdl_event:    resb SDL_EVENT_SIZE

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
    lea rdi, [ctx_init]
    test al, al
    jz .fail

    ; SDL_Window *SDL_CreateWindow(const char *title, int w, int h, SDL_WindowFlags flags)
    mov rdi, r12
    mov esi, r13d
    mov edx, r14d
    xor ecx, ecx
    call SDL_CreateWindow wrt ..plt
    lea rdi, [ctx_create_window]
    test rax, rax
    jz .fail
    mov [window], rax

    ; SDL_Renderer *SDL_CreateRenderer(SDL_Window *window, const char *name)
    mov rdi, [window]
    xor esi, esi
    call SDL_CreateRenderer wrt ..plt
    lea rdi, [ctx_create_renderer]
    test rax, rax
    jz .fail
    mov [renderer], rax

    ; bool SDL_SetRenderVSync(SDL_Renderer *renderer, int vsync)
    mov rdi, [renderer]
    mov esi, 1
    call SDL_SetRenderVSync wrt ..plt
    lea rdi, [ctx_set_render_vsync]
    test al, al
    jz .fail

    mov eax, 1
    jmp .exit

.fail:
    ; void log_sdl_error(const char *context)
    call log_sdl_error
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

; noreturn void platform_exit(i32 status)
platform_exit:
    ; void exit_group(int status)
    mov eax, SYS_EXIT_GROUP
    syscall

; bool platform_poll_event(PlatformEvent *event)
;   rbx = event
platform_poll_event:
    push rbp
    mov rbp, rsp
    push rbx
    sub rsp, 8

    mov rbx, rdi

.poll:
    ; bool SDL_PollEvent(SDL_Event *event)
    lea rdi, [sdl_event]
    call SDL_PollEvent wrt ..plt
    test al, al
    jz .exit

    mov eax, [sdl_event + SDL_CommonEvent.type]
    cmp eax, SDL_EVENT_QUIT
    je .quit
    cmp eax, SDL_EVENT_KEY_DOWN
    je .keydown
    jmp .poll

.quit:
    mov dword [rbx + PlatformEvent.type], PLATFORM_EVENT_QUIT
    mov dword [rbx + PlatformEvent.scancode], 0
    mov dword [rbx + PlatformEvent.key], 0
    jmp .translated

.keydown:
    mov dword [rbx + PlatformEvent.type], PLATFORM_EVENT_KEY_DOWN
    mov eax, [sdl_event + SDL_KeyboardEvent.scancode]
    mov [rbx + PlatformEvent.scancode], eax
    mov eax, [sdl_event + SDL_KeyboardEvent.key]
    mov [rbx + PlatformEvent.key], eax
    
.translated:
    mov eax, 1

.exit:
    add rsp, 8
    pop rbx
    pop rbp
    ret

; bool platform_begin_render(u32 clear_color)
platform_begin_render:
    push rbp
    mov rbp, rsp

    ; bool set_draw_color(u32 color)
    call set_draw_color
    lea rdi, [ctx_set_render_draw_color]
    test al, al
    jz .fail

    ; bool SDL_RenderClear(SDL_Renderer *renderer)
    mov rdi, [renderer]
    call SDL_RenderClear wrt ..plt
    lea rdi, [ctx_render_clear]
    test al, al
    jz .fail

    mov eax, 1
    pop rbp
    ret

.fail:
    ; void log_sdl_error(const char *context)
    call log_sdl_error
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
    lea rdi, [ctx_render_present]
    test al, al
    jz .fail

    mov eax, 1
    pop rbp
    ret

.fail:
    ; void log_sdl_error(const char *context)
    call log_sdl_error
    xor eax, eax
    pop rbp
    ret

; void platform_fill_rect(float x, float y, float w, float h, u32 color)
platform_fill_rect:
    push rbp
    mov rbp, rsp
    sub rsp, SDL_FRect_size

    movss [rsp + SDL_FRect.x], xmm0
    movss [rsp + SDL_FRect.y], xmm1
    movss [rsp + SDL_FRect.w], xmm2
    movss [rsp + SDL_FRect.h], xmm3

    ; bool set_draw_color(u32 color)
    call set_draw_color

    ; bool SDL_RenderFillRect(SDL_Renderer *renderer, const SDL_FRect *rect)
    mov rdi, [renderer]
    mov rsi, rsp
    call SDL_RenderFillRect wrt ..plt

    leave
    ret

; void *platform_load_texture(const char *path)
platform_load_texture:
    push rbp
    mov rbp, rsp
    push rbx
    sub rsp, 8

    ; SDL_Texture *IMG_LoadTexture(SDL_Renderer *renderer, const char *file)
    mov rsi, rdi
    mov rdi, [renderer]
    call IMG_LoadTexture wrt ..plt
    lea rdi, [ctx_img_load_texture]
    test rax, rax
    jz .fail
    mov rbx, rax

    ; bool SDL_SetTextureScaleMode(SDL_Texture *texture, SDL_ScaleMode scaleMode)
    mov rdi, rbx
    mov esi, SDL_SCALEMODE_NEAREST
    call SDL_SetTextureScaleMode wrt ..plt
    lea rdi, [ctx_set_texture_scale_mode]
    test al, al
    jz .fail_destroy

    ; bool SDL_SetTextureBlendMode(SDL_Texture *texture, SDL_BlendMode blendMode)
    mov rdi, rbx
    mov esi, SDL_BLENDMODE_BLEND
    call SDL_SetTextureBlendMode wrt ..plt
    lea rdi, [ctx_set_texture_blend_mode]
    test al, al
    jz .fail_destroy

    mov rax, rbx
    jmp .exit

.fail_destroy:
    ; void log_sdl_error(const char *context)
    call log_sdl_error

    ; void SDL_DestroyTexture(SDL_Texture *texture)
    mov rdi, rbx
    call SDL_DestroyTexture wrt ..plt
    xor eax, eax
    jmp .exit

.fail:
    ; void log_sdl_error(const char *context)
    call log_sdl_error
    xor eax, eax

.exit:
    add rsp, 8
    pop rbx
    pop rbp
    ret

; void platform_destroy_texture(void *texture)
platform_destroy_texture:
    push rbp
    mov rbp, rsp

    test rdi, rdi
    jz .exit

    ; void SDL_DestroyTexture(SDL_Texture *texture)
    call SDL_DestroyTexture wrt ..plt

.exit:
    pop rbp
    ret

; void platfrom_draw_texture_region(void *texture, float sx, float sy, float sw, float sh,
;                                   float dx, float dy, float dw, float dh, u32 color)
platform_draw_texture_region:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    sub rsp, 2 * SDL_FRect_size

    mov rbx, rdi
    mov r12d, esi

    movss [rsp + SDL_FRect.x], xmm0
    movss [rsp + SDL_FRect.y], xmm1
    movss [rsp + SDL_FRect.w], xmm2
    movss [rsp + SDL_FRect.h], xmm3
    movss [rsp + SDL_FRect_size + SDL_FRect.x], xmm4
    movss [rsp + SDL_FRect_size + SDL_FRect.y], xmm5
    movss [rsp + SDL_FRect_size + SDL_FRect.w], xmm6
    movss [rsp + SDL_FRect_size + SDL_FRect.h], xmm7

    mov eax, r12d
    shr eax, 8
    movzx ecx, al
    shr eax, 8
    movzx edx, al
    shr eax, 8
    mov esi, eax

    ; bool SDL_SetTextureColorMod(SDL_Texture *texture, Uint8 r, Uint8 g, Uint8 b)
    mov rdi, rbx
    call SDL_SetTextureColorMod wrt ..plt

    ; bool SDL_SetTextureAlphaMod(SDL_Texture *texture, Uint8 alpha)
    mov rdi, rbx
    movzx esi, r12b
    call SDL_SetTextureAlphaMod wrt ..plt

    ; bool SDL_RenderTexture(SDL_Renderer *renderer, SDL_Texture *texture, const SDL_FRect *srcrect, const SDL_FRect *dstrect)
    mov rdi, [renderer]
    mov rsi, rbx
    lea rdx, [rsp]
    lea rcx, [rsp + SDL_FRect_size]
    call SDL_RenderTexture wrt ..plt

    add rsp, 2 * SDL_FRect_size
    pop r12
    pop rbx
    pop rbp
    ret

; u32 platform_format(char *buf, u32 size, const char *fmt, u64 a, u64 b, u64 c)
platform_format:
    mov esi, esi
    xor eax, eax

    ; int SDL_snprintf(char *text, size_t maxlen, const char *fmt, ...)
    jmp SDL_snprintf wrt ..plt

; i32 platform_random(u64 *state, i32 n)
platform_random:
    ; Sint32 SDL_rand_r(Uint64 *state, i32 n)
    jmp SDL_rand_r wrt ..plt

; u64 platform_time_seed(void)
platform_time_seed:
    ; Uint64 SDL_GetPerformanceCounter(void)
    jmp SDL_GetPerformanceCounter wrt ..plt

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

; void log_sdl_error(const char *context)
log_sdl_error:
    push rbp
    mov rbp, rsp
    push rbx
    sub rsp, 8

    mov rbx, rdi

    ; const char *SDL_GetError(void)
    call SDL_GetError wrt ..plt

    ; void SDL_LogError(int category, const char *fmt, ...)
    mov edi, SDL_LOG_CATEGORY_APPLICATION
    lea rsi, [error_format]
    mov rdx, rbx
    mov rcx, rax
    xor eax, eax
    call SDL_LogError wrt ..plt

    add rsp, 8
    pop rbx
    pop rbp
    ret
