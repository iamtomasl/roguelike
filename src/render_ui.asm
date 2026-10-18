default rel

%include "ecs.inc"
%include "game.inc"

GAME_OVER_X      equ 5
GAME_OVER_Y      equ 10
GAME_OVER_WIDTH  equ 30
GAME_OVER_HEIGHT equ 5
BOX_COLOR        equ 0x8c8ca0ff
DEATH_COLOR      equ 0xd04040ff
TEXT_COLOR       equ 0xc8c8c8ff
TITLE_COLOR      equ 0xf0d040ff
INVENTORY_X      equ 8
INVENTORY_Y      equ 4
INVENTORY_WIDTH  equ 24
MESSAGE_SIZE     equ 64

extern draw_box
extern draw_text
extern player_entity
extern backpack_count
extern backpack_nth
extern entity_name
extern platform_format

global render_game_over
global render_inventory

section .rodata
death_message:   db "You died.", 0
quit_hint:       db "R: new game, Esc: quit", 0
inventory_title: db " Backpack ", 0
empty_message:   db "(empty)", 0
close_hint:      db "Esc: close", 0
item_format:     db "%c) %s", 0

section .text

; void render_game_over(void *sheet)
;   rbx = sheet
render_game_over:
    push rbp
    mov rbp, rsp
    push rbx
    sub rsp, 8

    mov rbx, rdi

    ; void draw_box(void *sheet, i32 x, i32 y, i32 w, i32 h, u32 color)
    mov rdi, rbx
    mov esi, GAME_OVER_X
    mov edx, GAME_OVER_Y
    mov ecx, GAME_OVER_WIDTH
    mov r8d, GAME_OVER_HEIGHT
    mov r9d, BOX_COLOR
    call draw_box

    ; void draw_text(void *sheet, i32 x, i32 y, const char *text, u32 color)
    mov rdi, rbx
    mov esi, GAME_OVER_X + 2
    mov edx, GAME_OVER_Y + 1
    lea rcx, [death_message]
    mov r8d, DEATH_COLOR
    call draw_text

    ; void draw_text(void *sheet, i32 x, i32 y, const char *text, u32 color)
    mov rdi, rbx
    mov esi, GAME_OVER_X + 2
    mov edx, GAME_OVER_Y + 3
    lea rcx, [quit_hint]
    mov r8d, TEXT_COLOR
    call draw_text

    add rsp, 8
    pop rbx
    pop rbp
    ret

; void render_inventory(void *sheet)
;   rbx = item index, r12 = sheet, r13 = player, r14 = list rows, r15 = item
render_inventory:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, MESSAGE_SIZE + 8

    mov r12, rdi

    ; u32 player_entity(void)
    call player_entity
    cmp eax, INVALID_ENTITY
    je .exit
    mov r13d, eax

    ; u32 backpack_count(u32 owner)
    mov edi, r13d
    call backpack_count
    mov r14d, 1
    test eax, eax
    cmovnz r14d, eax

    ; void draw_box(void *sheet, i32 x, i32 y, i32 w, i32 h, u32 color)
    mov rdi, r12
    mov esi, INVENTORY_X
    mov edx, INVENTORY_Y
    mov ecx, INVENTORY_WIDTH
    lea r8d, [r14 + 4]
    mov r9d, BOX_COLOR
    call draw_box

    ; void draw_text(void *sheet, i32 x, i32 y, const char *text, u32 color)
    mov rdi, r12
    mov esi, INVENTORY_X + 2
    mov edx, INVENTORY_Y
    lea rcx, [inventory_title]
    mov r8d, TITLE_COLOR
    call draw_text

    ; void draw_text(void *sheet, i32 x, i32 y, const char *text, u32 color)
    mov rdi, r12
    mov esi, INVENTORY_X + 2
    lea edx, [r14 + INVENTORY_Y + 2]
    lea rcx, [close_hint]
    mov r8d, BOX_COLOR
    call draw_text

    xor ebx, ebx

.item:
    ; u32 backpack_nth(u32 owner, u32 n)
    mov edi, r13d
    mov esi, ebx
    call backpack_nth
    cmp eax, INVALID_ENTITY
    je .empty_check
    mov r15d, eax

    ; const char *entity_name(u32 id)
    mov edi, r15d
    call entity_name

    ; u32 platform_format(char *buf, u32 size, const char *fmt, u64 a, u64 b, u64 c)
    mov rdi, rsp
    mov esi, MESSAGE_SIZE
    lea rdx, [item_format]
    lea ecx, [rbx + 'a']
    mov r8, rax
    call platform_format

    ; void draw_text(void *sheet, i32 x, i32 y, const char *text, u32 color)
    mov rdi, r12
    mov esi, INVENTORY_X + 2
    lea edx, [rbx + INVENTORY_Y + 1]
    mov rcx, rsp
    mov r8d, TEXT_COLOR
    call draw_text

    inc ebx
    jmp .item

.empty_check:
    test ebx, ebx
    jnz .exit

    ; void draw_text(void *sheet, i32 x, i32 y, const char *text, u32 color)
    mov rdi, r12
    mov esi, INVENTORY_X + 2
    mov edx, INVENTORY_Y + 1
    lea rcx, [empty_message]
    mov r8d, BOX_COLOR
    call draw_text

.exit:
    add rsp, MESSAGE_SIZE + 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
