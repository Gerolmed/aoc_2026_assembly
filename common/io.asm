%define COMMON_IMPL
%include "common.inc"

section .rodata
mode_rb:  db "rb", 0
fmt_i64:  db "%ld", 10, 0

section .text

; read_file(rdi = path) -> rax = buffer (NUL-terminated, caller frees), rdx = length
global read_file
read_file:
    push rbx ; FILE*
    push r12 ; size
    push r13 ; path
    push r14 ; buffer
    sub rsp, 8 ; align stack to 16

    mov r13, rdi
    lea rsi, [mode_rb]
    call fopen
    test rax, rax
    jz .fail
    mov rbx, rax

    mov rdi, rbx
    xor esi, esi
    mov edx, SEEK_END
    call fseek
    mov rdi, rbx
    call ftell
    mov r12, rax
    mov rdi, rbx
    xor esi, esi
    mov edx, SEEK_SET
    call fseek

    lea rdi, [r12 + 1]
    call malloc
    test rax, rax
    jz .fail
    mov r14, rax

    mov rdi, r14
    mov esi, 1
    mov rdx, r12
    mov rcx, rbx
    call fread
    mov byte [r14 + r12], 0

    mov rdi, rbx
    call fclose

    mov rax, r14
    mov rdx, r12
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

.fail:
    mov rdi, r13
    call perror
    mov edi, 1
    call exit

; print_int(rdi = int64)
global print_int
print_int:
    sub rsp, 8
    mov rsi, rdi
    lea rdi, [fmt_i64]
    xor eax, eax
    call printf
    add rsp, 8
    ret
