%ifndef COMMON_INC
%define COMMON_INC
%define DEBUG
[default rel]           ; bracketed form: same as `default rel`, but understood by the CLion plugin

; === utility macros

%macro call_safe 1
%ifdef DEBUG
    test spl, 0xf ; check if rsp mod 16 == 0. lower bits should be mod 16
    jz %%ok
    ud2 ; breaks gdb
    %%ok:
%endif
    call %1
%endmacro

; === libc
extern printf, puts, putchar
extern fopen, fclose, fseek, ftell, fread, perror
extern malloc, calloc, realloc, free, memset, memcpy
extern qsort, exit

; === common lib
%ifndef COMMON_IMPL

; --- IO

; print_int(rdi = int64)
extern print_int

; read_file(rdi = path) -> rax = buffer (NUL-terminated, caller frees), rdx = length
extern read_file


; --- PARSE

; parse_int(rdi = char** cursor) -> rax = value, rdx = 1 found / 0 end of input
; auto steps
extern parse_int
; next_char(rdi = char** cursor) -> rax = char, rdx = 1 found / 0 end of input
extern next_char
; next_line(rdi = char** cursor) -> rax = line start (0 at end), rdx = length
extern next_line

; next_line(rdi = char* buffer) -> rax = remaining chars in line (until line or file end)
extern get_line_width

%endif

; --- helpers
SEEK_SET equ 0
SEEK_END equ 2

LF equ 10

%endif
