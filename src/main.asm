default rel

SYS_EXIT_GROUP equ 231

extern platform_init
extern platform_shutdown
extern platform_log_error
extern platform_handle_events
extern platform_begin_render
extern platform_end_render
extern ecs_create_entity
extern ecs_destroy_entity

section .text
global _start

_start:
    mov ebx, 1

    ; bool platform_init(void)
    call platform_init
    test al, al
    jz .error

    ; u32 ecs_create_entity(void)
    call ecs_create_entity
    call ecs_create_entity
    call ecs_create_entity

    ; void ecs_destroy_entity(u32 id)
    mov edi, 1
    call ecs_destroy_entity

    ; u32 ecs_create_entity(void)
    call ecs_create_entity
    
.frame:
    ; bool platform_handle_events(void)
    call platform_handle_events
    test al, al
    jz .done

    ; bool platform_begin_render(void)
    call platform_begin_render
    test al, al
    jz .error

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

