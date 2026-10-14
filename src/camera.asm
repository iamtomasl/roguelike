default rel

%include "components.inc"
%include "map.inc"
%include "game.inc"

CAMERA_REQUIRED equ COMPONENT_PLAYER | COMPONENT_POSITION

extern ecs_masks
extern positions

global camera_x
global camera_y
global camera_update

section .bss
alignb 4
camera_x: resd 1
camera_y: resd 1

section .text

; void camera_update(void)
camera_update:
    lea rdx, [ecs_masks]
    xor ecx, ecx

.find_player:
    mov rax, [rdx + rcx*8]
    and rax, CAMERA_REQUIRED
    cmp rax, CAMERA_REQUIRED
    je .found_player
    inc ecx
    cmp ecx, MAX_ENTITIES
    jb .find_player
    ret

.found_player:
    lea rdx, [positions]
    xor r8d, r8d

    mov eax, [rdx + rcx*Position_size + Position.x]
    sub eax, VIEW_COLUMNS / 2
    cmp eax, 0
    cmovl eax, r8d
    mov r9d, MAP_WIDTH - VIEW_COLUMNS
    cmp eax, r9d
    cmovg eax, r9d
    mov [camera_x], eax

    mov eax, [rdx + rcx*Position_size + Position.y]
    sub eax, VIEW_ROWS / 2
    cmp eax, 0
    cmovl eax, r8d
    mov r9d, MAP_HEIGHT - VIEW_ROWS
    cmp eax, r9d
    cmovg eax, r9d
    mov [camera_y], eax
    ret
