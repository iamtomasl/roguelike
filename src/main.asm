default rel

%include "game.inc"
%include "actions.inc"
%include "engine.inc"

WINDOW_WIDTH  equ 800
WINDOW_HEIGHT equ 600

MESSAGE_SIZE equ 64

GAME_STATE_PLAYING   equ INPUT_CONTEXT_PLAYING
GAME_STATE_GAME_OVER equ INPUT_CONTEXT_GAME_OVER
GAME_STATE_INVENTORY equ INPUT_CONTEXT_INVENTORY

extern platform_load_texture
extern platform_destroy_texture
extern platform_time_seed
extern platform_format
extern map_generate
extern map_room_center
extern spawn_player
extern populate_rooms
extern ecs_clear
extern log_clear
extern input_set_context
extern player_alive
extern render_game_over
extern render_inventory
extern system_input
extern system_movement
extern system_fov
extern system_ai
extern system_pickup
extern system_use_item
extern system_combat
extern system_damage
extern system_cleanup
extern log_add
extern random_seed
extern camera_update
extern render_map
extern render_log
extern render_status
extern system_render

global game_configure
global game_init
global game_handle_action
global game_render
global game_shutdown

section .rodata
window_title:    db "roguelike", 0
tile_sheet_path: db "assets/cp437_20x20.png", 0
welcome_message: db "Welcome to the dungeon.", 0
seed_format:     db "Seed: %llu", 0

section .bss
alignb 8
tile_sheet: resq 1
message:    resb MESSAGE_SIZE
alignb 4
game_state: resd 1

section .text

; void game_configure(EngineConfig *config)
game_configure:
    lea rax, [window_title]
    mov [rdi + EngineConfig.title], rax
    mov dword [rdi + EngineConfig.width], WINDOW_WIDTH
    mov dword [rdi + EngineConfig.height], WINDOW_HEIGHT
    mov dword [rdi + EngineConfig.background_color], BACKGROUND_COLOR
    ret

; bool game_init(void)
game_init:
    push rbp
    mov rbp, rsp

    ; void *platform_load_texture(const char *path)
    lea rdi, [tile_sheet_path]
    call platform_load_texture
    test rax, rax
    jz .fail
    mov [tile_sheet], rax

    ; void new_game(void)
    call new_game

    mov eax, 1
    pop rbp
    ret

.fail:
    xor eax, eax
    pop rbp
    ret

; void game_render(void)
game_render:
    push rbp
    mov rbp, rsp
    
    ; void camera_update(void)
    call camera_update
    
    ; void render_map(void *sheet)
    mov rdi, [tile_sheet]
    call render_map

    ; void system_render(void *sheet)
    mov rdi, [tile_sheet]
    call system_render

    ; void render_log(void *sheet)
    mov rdi, [tile_sheet]
    call render_log

    ; void render_status(void *sheet)
    mov rdi, [tile_sheet]
    call render_status

    cmp dword [game_state], GAME_STATE_INVENTORY
    jne .game_over_screen

    ; void render_inventory(void *sheet)
    mov rdi, [tile_sheet]
    call render_inventory

.game_over_screen:
    cmp dword [game_state], GAME_STATE_GAME_OVER
    jne .exit

    ; void render_game_over(void *sheet)
    mov rdi, [tile_sheet]
    call render_game_over

.exit:
    pop rbp
    ret

; void game_shutdown(void)
game_shutdown:
    push rbp
    mov rbp, rsp

    ; void platform_destroy_texture(void *texture)
    mov rdi, [tile_sheet]
    call  platform_destroy_texture

    pop rbp
    ret
    
; bool game_handle_action(const Action *action)
;   rbx = action
game_handle_action:
    push rbp
    mov rbp, rsp
    push rbx
    sub rsp, 8
    
    mov rbx, rdi
    mov eax, [rbx + Action.type]
    cmp eax, ACTION_QUIT
    je .quit

    mov ecx, [game_state]
    cmp ecx, GAME_STATE_PLAYING
    je .playing
    cmp ecx, GAME_STATE_INVENTORY
    je .inventory
    cmp ecx, GAME_STATE_GAME_OVER
    je .game_over
    jmp .keep_running

.game_over:
    cmp eax, ACTION_RESTART
    jne .keep_running

    ; void new_game(void)
    call new_game
    jmp .keep_running

.playing:
    cmp eax, ACTION_OPEN_INVENTORY
    jne .world

    ; void set_game_state(u32 state)
    mov edi, GAME_STATE_INVENTORY
    call set_game_state
    jmp .keep_running

.inventory:
    cmp eax, ACTION_CLOSE
    jne .world

    ; void set_game_state(u32 state)
    mov edi, GAME_STATE_PLAYING
    call set_game_state
    jmp .keep_running

.world:
    cmp eax, WORLD_ACTION_COUNT
    jae .keep_running

    ; bool system_input(const Action *action)
    mov rdi, rbx
    call system_input
    test al, al
    jz .keep_running

    ; void set_game_state(u32 state)
    mov edi, GAME_STATE_PLAYING
    call set_game_state

    ; void run_turn(void)
    call run_turn

    ; bool player_alive(void)
    call player_alive
    test al, al
    jnz .keep_running

    ; void set_game_state(u32 state)
    mov edi, GAME_STATE_GAME_OVER
    call set_game_state

.keep_running:
    mov eax, 1
    jmp .exit

.quit:
    xor eax, eax

.exit:
    add rsp, 8
    pop rbx
    pop rbp
    ret

; void set_game_state(u32 state)
set_game_state:
    mov [game_state], edi

    ; void input_set_context(u32 context)
    jmp input_set_context

; void run_turn(void)
run_turn:
    push rbp
    mov rbp, rsp

    ; void resolve_actions(void)
    call resolve_actions

    ; void system_fov(void)
    call system_fov

    ; void system_ai(void)
    call system_ai
    
    ; void resolve_actions(void)
    call resolve_actions

    pop rbp
    ret

; void resolve_actions(void)
resolve_actions:
    push rbp
    mov rbp, rsp

    ; void system_movement(void)
    call system_movement

    ; void system_pickup(void)
    call system_pickup

    ; void system_use_item(void)
    call system_use_item

    ; void system_combat(void)
    call system_combat

    ; void system_damage(void)
    call system_damage

    ; void system_cleanup(void)
    call system_cleanup

    pop rbp
    ret

; void new_game(void)
;   rbx = seed
new_game:
    push rbp
    mov rbp, rsp
    push rbx
    sub rsp, 8

    ; void ecs_clear(void)
    call ecs_clear

    ; void log_clear(void)
    call log_clear

    ; void log_add(const char *text)
    lea rdi, [welcome_message]
    call log_add

    ; u64 platform_time_seed(void)
    call platform_time_seed
    mov rbx, rax

    ; void random_seed(u64 seed)
    mov rdi, rbx
    call random_seed

    ; u32 platform_format(char *buf, u32 size, const char *fmt, u64 a, u64 b, u64 c)
    lea rdi, [message]
    mov esi, MESSAGE_SIZE
    lea rdx, [seed_format]
    mov rcx, rbx
    call platform_format

    ; void log_add(const char *text)
    lea rdi, [message]
    call log_add

    ; void map_generate(void)
    call map_generate

    ; Point map_room_center(u32 index)
    xor edi, edi
    call map_room_center

    ; u32 spawn_player(i32 x, i32 y)
    mov edi, eax
    shr rax, 32
    mov esi, eax
    call spawn_player

    ; void populate_rooms(void)
    call populate_rooms

    ; void system_fov(void)
    call system_fov

    ; void set_game_state(u32 state)
    mov edi, GAME_STATE_PLAYING
    call set_game_state

    add rsp, 8
    pop rbx
    pop rbp
    ret

