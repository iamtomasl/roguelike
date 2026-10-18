default rel

%include "input.inc"

extern input_contexts

global input_handle_key
global input_take_action
global input_set_context

section .bss
alignb 4
current_context:    resd 1
pending_action:     resb Action_size
has_pending_action: resb 1

section .text

; void input_handle_key(u32 scancode, u32 key)
;   rbx = key, r12 = context
input_handle_key:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    mov ebx, esi
    mov eax, [current_context]
    shl eax, 4
    lea r12, [input_contexts]
    add r12, rax

    ; const KeyBinding *find_binding(const KeyBinding *start, const KeyBinding *end, u32 code)
    mov edx, edi
    lea rcx, [input_contexts]
    movsxd rdi, dword [r12 + InputContext.scancodes]
    add rdi, rcx
    movsxd rsi, dword [r12 + InputContext.scancodes_end]
    add rsi, rcx
    call find_binding
    test rax, rax
    jnz .found
    
    ; const KeyBinding *find_binding(const KeyBinding *start, const KeyBinding *end, u32 code)
    lea rcx, [input_contexts]
    movsxd rdi, dword [r12 + InputContext.keycodes]
    add rdi, rcx
    movsxd rsi, dword [r12 + InputContext.keycodes_end]
    add rsi, rcx
    mov edx, ebx
    call find_binding
    test rax, rax
    jz .exit
    
.found:
    mov ecx, [rax + KeyBinding.action + Action.type]
    mov [pending_action + Action.type], ecx
    mov ecx, [rax + KeyBinding.action + Action.arg1]
    mov [pending_action + Action.arg1], ecx
    mov ecx, [rax + KeyBinding.action + Action.arg2]
    mov [pending_action + Action.arg2], ecx
    mov byte [has_pending_action], 1

.exit:
    add rsp, 8
    pop rbx
    pop rbp
    ret

; void input_set_context(u32 context)
input_set_context:
    mov [current_context], edi
    mov byte [has_pending_action], 0
    ret

; bool input_take_action(Action *action)
input_take_action:
    cmp byte [has_pending_action], 0
    je .none

    mov eax, [pending_action + Action.type]
    mov [rdi + Action.type], eax
    mov eax, [pending_action + Action.arg1]
    mov [rdi + Action.arg1], eax
    mov eax, [pending_action + Action.arg2]
    mov [rdi + Action.arg2], eax
    mov byte [has_pending_action], 0

    mov eax, 1
    ret

.none:
    xor eax, eax
    ret

; const KeyBinding *find_binding(const KeyBinding *start, const KeyBinding *end, u32 code)
find_binding:
    cmp rdi, rsi
    jae .not_found
    cmp [rdi + KeyBinding.code], edx
    je .found
    add rdi, KeyBinding_size
    jmp find_binding

.found:
    mov rax, rdi
    ret

.not_found:
    xor eax, eax
    ret

