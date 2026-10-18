%ifndef PLATFORM_INC
%define PLATFORM_INC

PLATFORM_EVENT_QUIT     equ 1
PLATFORM_EVENT_KEY_DOWN equ 2

; USB HID keyboard usage IDs
KEY_A      equ 4
KEY_C      equ 6
KEY_D      equ 7
KEY_E      equ 8
KEY_Q      equ 20
KEY_S      equ 22
KEY_W      equ 26
KEY_X      equ 27
KEY_Z      equ 29
KEY_ESCAPE equ 41
KEY_RIGHT  equ 79
KEY_LEFT   equ 80
KEY_DOWN   equ 81
KEY_UP     equ 82

; struct PlatformEvent { u32 type; u32 scancode; u32 key; }
struc PlatformEvent
    .type:     resd 1
    .scancode: resd 1
    .key:      resd 1
endstruc

%endif
