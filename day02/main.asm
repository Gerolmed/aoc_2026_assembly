%include "common.inc"

%ifndef INPUT_PATH
%define INPUT_PATH "input.txt"
%endif

section .rodata
default_input: db INPUT_PATH, 0
fmt_char: db "%c", 0

section .bss
cursor: resq 1

section .text
global main

main:
    ;sub rsp, 8
    push r12 ; buffer

    lea rdi, [default_input]
    call_safe read_file
    mov r12, rax
    mov [cursor], rax

.next:
    lea rdi, byte [cursor]
    call_safe next_char
    test edx, edx
    jz .done

    mov rdi, rax
    call_safe print_char
    jmp .next
.done:
    mov rdi, r12
    call_safe free

    pop r12
    ;add rsp, 8
    xor eax, eax ; exit code 0
    ret

print_char:
    sub rsp, 8
    mov rsi, rdi
    lea rdi, [fmt_char]
    xor eax, eax
    call_safe printf
    add rsp, 8
    ret
