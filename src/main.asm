default rel

%include "platform.inc"
%include "components.inc"
%include "game.inc"

SYS_EXIT_GROUP equ 231

WINDOW_WIDTH  equ 800
WINDOW_HEIGHT equ 600

MESSAGE_SIZE equ 64

PLAYER_VIEW_RADIUS equ 8
PLAYER_MAX_HP      equ 30
PLAYER_POWER       equ 5
PLAYER_DEFENSE     equ 2
GOBLIN_MAX_HP      equ 10
GOBLIN_POWER       equ 3
GOBLIN_DEFENSE     equ 0

extern platform_init
extern platform_shutdown
extern platform_load_texture
extern platform_destroy_texture
extern platform_time_seed
extern platform_format
extern platform_poll_event
extern platform_begin_render
extern platform_end_render
extern map_init
extern ecs_create_entity
extern ecs_attach_component
extern add_position
extern add_renderable
extern add_viewshed
extern add_health
extern add_combatant
extern add_name
extern input_handle_key
extern system_input
extern system_movement
extern system_fov
extern system_ai
extern system_combat
extern system_damage
extern system_cleanup
extern log_add
extern random_seed
extern render_map
extern render_log
extern system_render

section .rodata
window_title:    db "roguelike", 0
tile_sheet_path: db "assets/cp437_20x20.png", 0
welcome_message: db "Welcome to the dungeon.", 0
seed_format:     db "Seed: %llu", 0
player_name:     db "Player", 0
goblin_name:     db "Goblin", 0

section .bss
alignb 8
tile_sheet: resq 1
message:    resb MESSAGE_SIZE
event:      resb PlatformEvent_size

section .text
global _start

; noreturn void _start(void)
;   rbx = exit status, r12 = seed, then spawned entity id
_start:
    mov ebx, 1

    ; bool platform_init(const char *title, i32 width, i32 height)
    lea rsi, [window_title]
    mov esi, WINDOW_WIDTH
    mov edx, WINDOW_HEIGHT
    call platform_init
    test al, al
    jz .error

    ; void *platform_load_texture(const char *path)
    lea rdi, [tile_sheet_path]
    call platform_load_texture
    test rax, rax
    jz .error
    mov [tile_sheet], rax

    ; void map_init(void)
    call map_init

    ; void log_add(const char *text)
    lea rdi, [welcome_message]
    call log_add

    ; u64 platform_time_seed(void)
    call platform_time_seed
    mov r12, rax

    ; void random_seed(u64 seed)
    mov rdi, r12
    call random_seed

    ; u32 platform_format(char *buf, u32 size, const char *fmt, u64 a, u64 b, u64 c)
    lea rdi, [message]
    mov esi, MESSAGE_SIZE
    lea rdx, [seed_format]
    mov rcx, r12
    call platform_format

    ; void log_add(const char *text)
    lea rdi, [message]
    call log_add

    ; u32 ecs_create_entity(void)
    call ecs_create_entity
    mov r12d, eax

    ; void ecs_add_position(u32 id, i32 x, i32 y)
    mov edi, r12d
    mov esi, 5
    mov edx, 3
    call add_position

    ; void ecs_add_renderable(u32 id, u32 color, u32 glyph)
    mov edi, r12d
    mov esi, 0xf0d040ff
    mov edx, '@'
    call add_renderable

    ; bool ecs_attach_component(u32 id, u64 component)
    mov edi, r12d
    mov esi, COMPONENT_PLAYER
    call ecs_attach_component

    ; void add_viewshed(u32 id, u32 radius)
    mov edi, r12d
    mov esi, PLAYER_VIEW_RADIUS
    call add_viewshed

    ; bool esc_attach_component(u32 id, u64 component)
    mov edi, r12d
    mov esi, COMPONENT_BLOCKS_MOVEMENT
    call ecs_attach_component

    ; void add_health(u32 id, i32 max_hp)
    mov edi, r12d
    mov esi, PLAYER_MAX_HP
    call add_health

    ; void add_combatant(u32 id, i32 power, i32 defense)
    mov edi, r12d
    mov esi, PLAYER_POWER
    mov edx, PLAYER_DEFENSE
    call add_combatant

    ; void add_name(u32 id, const char *name)
    mov edi, r12d
    lea rsi, [player_name]
    call add_name

    ; u32 ecs_create_entity(void)
    call ecs_create_entity
    mov r12d, eax

    ; void ecs_add_position(u32 id, i32 x, i32 y)
    mov edi, r12d
    mov esi, 9
    mov edx, 4
    call add_position

    ; void ecs_add_renderable(u32 id, u32 color, u32 glyph)
    mov edi, r12d
    mov esi, 0x40c040ff
    mov edx, 'g'
    call add_renderable

    ; bool esc_attach_component(u32 id, u64 component)
    mov edi, r12d
    mov esi, COMPONENT_BLOCKS_MOVEMENT | COMPONENT_AI
    call ecs_attach_component

    ; void add_health(u32 id, i32 max_hp)
    mov edi, r12d
    mov esi, GOBLIN_MAX_HP
    call add_health

    ; void add_combatant(u32 id, i32 power, i32 defense)
    mov edi, r12d
    mov esi, GOBLIN_POWER
    mov edx, GOBLIN_DEFENSE
    call add_combatant

    ; void add_name(u32 id, const char *name)
    mov edi, r12d
    lea rsi, [goblin_name]
    call add_name

    ; u32 ecs_create_entity(void)
    call ecs_create_entity
    mov r12d, eax

    ; void ecs_add_position(u32 id, i32 x, i32 y)
    mov edi, r12d
    mov esi, 2
    mov edx, 7
    call add_position

    ; void ecs_add_renderable(u32 id, u32 color, u32 glyph)
    mov edi, r12d
    mov esi, 0xd04040ff
    mov edx, '!'
    call add_renderable

    ; void system_fov(void)
    call system_fov

.frame:
    ; bool process_events(void)
    call process_events
    test al, al
    jz .done

    ; bool system_input(void)
    call system_input
    test al, al
    jz .render

    ; void resolve_actions(void)
    call resolve_actions

    ; void system_fov(void)
    call system_fov

    ; void system_ai(void)
    call system_ai
    
    ; void resolve_actions(void)
    call resolve_actions

.render:
    ; bool platform_begin_render(u32 clear_color)
    mov edi, BACKGROUND_COLOR
    call platform_begin_render
    test al, al
    jz .error

    ; void render_map(void *sheet)
    mov rdi, [tile_sheet]
    call render_map

    ; void system_render(void *sheet)
    mov rdi, [tile_sheet]
    call system_render

    ; void render_log(void *sheet)
    mov rdi, [tile_sheet]
    call render_log

    ; bool platform_end_render(void)
    call platform_end_render
    test al, al
    jz .error

    jmp .frame

.done:
    xor ebx, ebx
    jmp .shutdown

.error:
.shutdown:
    ; void platform_destroy_texture(void *texture)
    mov rdi, [tile_sheet]
    call  platform_destroy_texture
    
    ; void platform_shutdown(void)
    call platform_shutdown

    ; void exit_group(int status)
    mov eax, SYS_EXIT_GROUP
    mov edi, ebx
    syscall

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
    mov edi, [event + PlatformEvent.scancode]
    cmp edi, KEY_ESCAPE
    je .stop_running

    ; void input_handle_key(u32 scancode)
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

; void resolve_actions(void)
resolve_actions:
    push rbp
    mov rbp, rsp

    ; void system_movement(void)
    call system_movement

    ; void system_combat(void)
    call system_combat

    ; void system_damage(void)
    call system_damage

    ; void system_cleanup(void)
    call system_cleanup

    pop rbp
    ret

