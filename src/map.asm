default rel

%include "map.inc"

MAP_SIZE      equ MAP_WIDTH * MAP_HEIGHT
ROOM_MIN_SIZE equ 6
ROOM_MAX_SIZE equ 10

; struct GenerateLocals { Point previous; Point current; }
struc GenerateLocals
    .previous: resb Point_size
    .current:  resb Point_size
endstruc

extern random_range

%macro tile_index 1
    cmp edi, MAP_WIDTH
    jae %1
    cmp esi, MAP_HEIGHT
    jae %1
    imul eax, esi, MAP_WIDTH
    add eax, edi
%endmacro

global map_tiles
global map_visibility
global tile_types
global map_rooms
global map_room_count
global map_generate
global map_room_center
global map_is_walkable
global map_is_transparent
global map_clear_visible
global map_mark_visible
global map_is_visible

section .rodata
align 4
tile_types:
    istruc TileType
        at TileType.color, dd 0x3c3c4aff
        at TileType.glyph, dw '.'
        at TileType.flags, dw TILE_FLAG_WALKABLE | TILE_FLAG_TRANSPARENT
    iend
    istruc TileType
        at TileType.color, dd 0x8c8ca0ff
        at TileType.glyph, dw '#'
        at TileType.flags, dw 0
    iend

section .bss
map_tiles:      resb MAP_SIZE
map_visibility: resb MAP_SIZE
alignb 4
map_room_count: resd 1
map_rooms:      resb MAP_MAX_ROOMS * Rect_size

section .text

; void map_generate(void)
;   rbx = room h, r12 = attempt, r13 = room x, r14 = room y, r15 = room w
map_generate:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, GenerateLocals_size + 8

    lea rdi, [map_tiles]
    lea rsi, [map_visibility]
    xor ecx, ecx

.fill:
    mov byte [rdi + rcx], TILE_WALL
    mov byte [rsi + rcx], 0
    inc ecx
    cmp ecx, MAP_SIZE
    jb .fill

    mov dword [map_room_count], 0
    xor r12d, r12d

.attempt:
    ; i32 random_range(i32 min, i32 max)
    mov edi, ROOM_MIN_SIZE
    mov esi, ROOM_MAX_SIZE
    call random_range
    mov r15d, eax

    ; i32 random_range(i32 min, i32 max)
    mov edi, ROOM_MIN_SIZE
    mov esi, ROOM_MAX_SIZE
    call random_range
    mov ebx, eax

    ; i32 random_range(i32 min, i32 max)
    mov edi, 1
    mov esi, MAP_WIDTH - 1
    sub esi, r15d
    call random_range
    mov r13d, eax

    ; i32 random_range(i32 min, i32 max)
    mov edi, 1
    mov esi, MAP_HEIGHT - 1
    sub esi, ebx
    call random_range
    mov r14d, eax

    lea rcx, [map_rooms]
    mov eax, [map_room_count]
    shl eax, 4
    lea rdx, [rcx + rax]

.overlap:
    cmp rcx, rdx
    jae .place

    mov eax, [rcx + Rect.x]
    add eax, [rcx + Rect.w]
    cmp r13d, eax
    jg .next_room
    lea eax, [r13 + r15]
    cmp eax, [rcx + Rect.x]
    jl .next_room
    mov eax, [rcx + Rect.y]
    add eax, [rcx + Rect.h]
    cmp r14d, eax
    jg .next_room
    lea eax, [r14 + rbx]
    cmp eax, [rcx + Rect.y]
    jl .next_room
    jmp .next_attempt

.next_room:
    add rcx, Rect_size
    jmp .overlap

.place:
    ; void carve_rect(i32 x, i32 y, i32 w, i32 h)
    mov edi, r13d
    mov esi, r14d
    mov edx, r15d
    mov ecx, ebx
    call carve_rect

    mov eax, r15d
    shr eax, 1
    add eax, r13d
    mov [rsp + GenerateLocals.current + Point.x], eax
    mov eax, ebx
    shr eax, 1
    add eax, r14d
    mov [rsp + GenerateLocals.current + Point.y], eax

    mov eax, [map_room_count]
    test eax, eax
    jz .append

    ; Point map_room_center(u32 index)
    lea edi, [rax - 1]
    call map_room_center
    mov [rsp + GenerateLocals.previous], rax

    ; i32 random_range(i32 min, i32 max)
    xor edi, edi
    mov esi, 1
    call random_range
    test eax, eax
    jz .vertical_first

    ; void carve_horizontal(i32 x1, i32 x2, i32 y)
    mov edi, [rsp + GenerateLocals.previous + Point.x]
    mov esi, [rsp + GenerateLocals.current + Point.x]
    mov edx, [rsp + GenerateLocals.previous + Point.y]
    call carve_horizontal

    ; void carve_vertical(i32 y1, i32 y2, i32 x)
    mov edi, [rsp + GenerateLocals.previous + Point.y]
    mov esi, [rsp + GenerateLocals.current + Point.y]
    mov edx, [rsp + GenerateLocals.current + Point.x]
    call carve_vertical
    jmp .append

.vertical_first:
    ; void carve_vertical(i32 y1, i32 y2, i32 x)
    mov edi, [rsp + GenerateLocals.previous + Point.y]
    mov esi, [rsp + GenerateLocals.current + Point.y]
    mov edx, [rsp + GenerateLocals.previous + Point.x]
    call carve_vertical

    ; void carve_horizontal(i32 x1, i32 x2, i32 y)
    mov edi, [rsp + GenerateLocals.previous + Point.x]
    mov esi, [rsp + GenerateLocals.current + Point.x]
    mov edx, [rsp + GenerateLocals.current + Point.y]
    call carve_horizontal

.append:
    mov eax, [map_room_count]
    shl eax, 4
    lea rcx, [map_rooms]
    add rcx, rax
    mov [rcx + Rect.x], r13d
    mov [rcx + Rect.y], r14d
    mov [rcx + Rect.w], r15d
    mov [rcx + Rect.h], ebx
    inc dword [map_room_count]

.next_attempt:
    inc r12d
    cmp r12d, MAP_MAX_ROOMS
    jb .attempt

    add rsp, GenerateLocals_size + 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
    
; Point map_room_center(u32 index)
map_room_center:
    mov eax, edi
    shl eax, 4
    lea rcx, [map_rooms]
    add rcx, rax

    mov eax, [rcx + Rect.w]
    shr eax, 1
    add eax, [rcx + Rect.x]
    mov edx, [rcx + Rect.h]
    shr edx, 1
    add edx, [rcx + Rect.y]

    shl rdx, 32
    or rax, rdx
    ret

; bool map_is_walkable(i32 x, i32 y)
map_is_walkable:
    push rbp
    mov rbp, rsp

    ; u32 tile_flags(i32 x, i32 y)
    call tile_flags
    test eax, TILE_FLAG_WALKABLE
    setnz al

    pop rbp
    ret

; bool map_is_transparent(i32 x, i32 y)
map_is_transparent:
    push rbp
    mov rbp, rsp

    ; u32 tile_flags(i32 x, i32 y)
    call tile_flags
    test eax, TILE_FLAG_TRANSPARENT
    setnz al

    pop rbp
    ret

; void map_clear_visible(void)
map_clear_visible:
    lea rdx, [map_visibility]
    xor ecx, ecx

.loop:
    and byte [rdx + rcx], ~VISIBILITY_VISIBLE
    inc ecx
    cmp ecx, MAP_SIZE
    jb .loop
    ret

; void map_mark_visible(i32 x, i32 y)
map_mark_visible:
    tile_index .outside
    lea rcx, [map_visibility]
    or byte [rcx + rax], VISIBILITY_VISIBLE | VISIBILITY_EXPLORED

.outside:
    ret

; bool map_is_visible(i32 x, i32 y)
map_is_visible:
    tile_index .outside
    lea rcx, [map_visibility]
    test byte [rcx + rax], VISIBILITY_VISIBLE
    setnz al
    ret

.outside:
    xor eax, eax
    ret

; u32 tile_flags(i32 x, i32 y)
tile_flags:
    tile_index .outside
    lea rcx, [map_tiles]
    movzx eax, byte [rcx + rax]
    lea rcx, [tile_types]
    movzx eax, word [rcx + rax*TileType_size + TileType.flags]
    ret

.outside:
    xor eax, eax
    ret

; void carve_rect(i32 x, i32 y, i32 w, i32 h)
carve_rect:
    imul eax, esi, MAP_WIDTH
    add eax, edi
    lea r8, [map_tiles]
    add r8, rax

.row:
    xor r9d, r9d

.column:
    mov byte [r8 + r9], TILE_FLOOR
    inc r9d
    cmp r9d, edx
    jb .column

    add r8, MAP_WIDTH
    dec ecx
    jnz .row
    ret

; void carve_horizontal(i32 x1, i32 x2, i32 y)
carve_horizontal:
    mov eax, edi
    cmp esi, edi
    cmovl eax, esi
    cmovl esi, edi

    imul ecx, edx, MAP_WIDTH
    add ecx, eax
    lea r8, [map_tiles]
    add r8, rcx

    mov ecx, esi
    sub ecx, eax
    inc ecx

.loop:
    mov byte [r8], TILE_FLOOR
    inc r8
    dec ecx
    jnz .loop
    ret

; void carve_vertical(i32 y1, i32 y2, i32 x)
carve_vertical:
    mov eax, edi
    cmp esi, edi
    cmovl eax, esi
    cmovl esi, edi

    imul ecx, eax, MAP_WIDTH
    add ecx, edx
    lea r8, [map_tiles]
    add r8, rcx

    mov ecx, esi
    sub ecx, eax
    inc ecx

.loop:
    mov byte [r8], TILE_FLOOR
    add r8, MAP_WIDTH
    dec ecx
    jnz .loop
    ret
