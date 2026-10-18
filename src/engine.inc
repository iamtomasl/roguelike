%ifndef ENGINE_INC
%define ENGINE_INC

; struct EngineConfig { const char *title; i32 width; i32 height; u32 background_color; u32 padding; }
struc EngineConfig
    .title:            resq 1
    .width:            resd 1
    .height:           resd 1
    .background_color: resd 1
    .padding:          resd 1
endstruc

%endif
