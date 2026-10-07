default rel

SYS_EXIT_GROUP equ 231

WINDOW_WIDTH  equ 800
WINDOW_HEIGHT equ 600
CLEAR_COLOR   equ 0x14141eff

extern platform_init
extern platform_shutdown
extern platform_log_error
extern platform_handle_events
extern platform_begin_render
extern platform_end_render
extern ecs_create_entity
extern ecs_add_position
extern ecs_add_renderable
extern system_render

section .rodata
window_title: db "roguelike", 0

section .text
global _start

_start:
    mov ebx, 1

    ; bool platform_init(const char *title, i32 width, i32 height)
    lea rsi, [window_title]
    mov esi, WINDOW_WIDTH
    mov edx, WINDOW_HEIGHT
    call platform_init
    test al, al
    jz .error

    ; u32 ecs_create_entity(void)
    call ecs_create_entity
    mov r12d, eax

    ; void ecs_add_position(u32 id, i32 x, i32 y)
    mov edi, r12d
    mov esi, 5
    mov edx, 3
    call ecs_add_position

    ; void ecs_add_renderable(u32 id, u32 color)
    mov edi, r12d
    mov esi, 0xf0d040ff
    call ecs_add_renderable

    ; u32 ecs_create_entity(void)
    call ecs_create_entity
    mov r12d, eax

    ; void ecs_add_position(u32 id, i32 x, i32 y)
    mov edi, r12d
    mov esi, 9
    mov edx, 4
    call ecs_add_position

    ; void ecs_add_renderable(u32 id, u32 color)
    mov edi, r12d
    mov esi, 0x40c040ff
    call ecs_add_renderable

    ; u32 ecs_create_entity(void)
    call ecs_create_entity
    mov r12d, eax

    ; void ecs_add_position(u32 id, i32 x, i32 y)
    mov edi, r12d
    mov esi, 2
    mov edx, 7
    call ecs_add_position

    ; void ecs_add_renderable(u32 id, u32 color)
    mov edi, r12d
    mov esi, 0xd04040ff
    call ecs_add_renderable

.frame:
    ; bool platform_handle_events(void)
    call platform_handle_events
    test al, al
    jz .done

    ; bool platform_begin_render(u32 clear_color)
    mov edi, CLEAR_COLOR
    call platform_begin_render
    test al, al
    jz .error

    ; void system_render(void)
    call system_render

    ; bool platform_end_render(void)
    call platform_end_render
    test al, al
    jz .error

    jmp .frame

.done:
    xor ebx, ebx
    jmp .shutdown

.error:
    ; void platform_log_error(void)
    call platform_log_error

.shutdown:
    ; void platform_shutdown(void)
    call platform_shutdown

    ; void exit_group(int status)
    mov eax, SYS_EXIT_GROUP
    mov edi, ebx
    syscall

