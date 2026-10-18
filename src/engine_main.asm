default rel

%include "platform.inc"
%include "input.inc"
%include "engine.inc"

extern platform_init
extern platform_shutdown
extern platform_exit
extern platform_poll_event
extern platform_begin_render
extern platform_end_render
extern input_handle_key
extern input_take_action
extern game_configure
extern game_init
extern game_handle_action
extern game_render
extern game_shutdown

global _start

section .bss
alignb 8
config: resb EngineConfig_size
event:  resb PlatformEvent_size
action: resb Action_size

section .text

; noreturn void _start(void)
;   rbx = exit status
_start:
    mov ebx, 1

    ; void game_configure(EngineConfig *config)
    lea rdi, [config]
    call game_configure
    
    ; bool platform_init(const char *title, i32 width, i32 height)
    mov rdi, [config + EngineConfig.title]
    mov esi, [config + EngineConfig.width]
    mov edx, [config + EngineConfig.height]
    call platform_init
    test al, al
    jz .shutdown_platform

    ; bool game_init(void)
    call game_init
    test al, al
    jz .shutdown_game

.frame:
    ; bool process_events(void)
    call process_events
    test al, al
    jz .done

    ; bool input_take_action(Action *action)
    lea rdi, [action]
    call input_take_action
    test al, al
    jz .render

    ; bool game_handle_action(const Action *action)
    lea rdi, [action]
    call game_handle_action
    test al, al
    jz .done

.render:
    ; bool platform_begin_render(u32 clear_color)
    mov edi, [config + EngineConfig.background_color]
    call platform_begin_render
    test al, al
    jz .shutdown_game

    ; void game_render(void)
    call game_render

    ; bool platform_end_render(void)
    call platform_end_render
    test al, al
    jz .shutdown_game

    jmp .frame

.done:
    xor ebx, ebx

.shutdown_game:
    ; void game_shutdown(void)
    call game_shutdown

.shutdown_platform:
    ; void platform_shutdown(void)
    call platform_shutdown

    ; noreturn void platform_exit(i32 status)
    mov edi, ebx
    call platform_exit

; bool process_events(void)
process_events:
    push rbp
    mov rbp, rsp

.poll:
    ; bool platform_poll_event(PlatformEvent *event)
    lea rdi, [event]
    call platform_poll_event
    test al, al
    jz .keep_running

    mov eax, [event + PlatformEvent.type]
    cmp eax, PLATFORM_EVENT_QUIT
    je .stop_running
    cmp eax, PLATFORM_EVENT_KEY_DOWN
    jne .poll

    ; void input_handle_key(u32 scancode, u32 key)
    mov edi, [event + PlatformEvent.scancode]
    mov esi, [event + PlatformEvent.key]
    call input_handle_key
    jmp .poll

.keep_running:
    mov eax, 1
    pop rbp
    ret

.stop_running:
    xor eax, eax
    pop rbp
    ret
