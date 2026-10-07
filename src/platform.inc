%ifndef PLATFORM_INC
%define PLATFORM_INC

PLATFORM_EVENT_QUIT     equ 1
PLATFORM_EVENT_KEY_DOWN equ 2

; USB HID keyboard usage IDs
KEY_ESCAPE equ 41

; struct PlatformEvent { u32 type; u32 scancode; }
struc PlatformEvent
    .type:     resd 1
    .scancode: resd 1
endstruc

%endif
