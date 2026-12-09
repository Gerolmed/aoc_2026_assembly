%define COMMON_IMPL
%include "common.inc"

section .text

; parse_int(rdi = char** cursor) -> rax = value, rdx = 1 found / 0 end of input
global parse_int
parse_int:
    mov rsi, [rdi]
.skip:
    movzx eax, byte [rsi]
    test al, al
    jz .eof
    cmp al, '-'
    jne .not_minus
    movzx ecx, byte [rsi + 1]   ; '-' only counts if a digit follows
    sub ecx, '0'
    cmp ecx, 9
    jbe .negative
.not_minus:
    sub eax, '0'
    cmp eax, 9
    jbe .positive
    inc rsi
    jmp .skip

.negative:
    mov r8d, 1
    inc rsi
    jmp .parse
.positive:
    xor r8d, r8d
.parse:
    xor eax, eax
.digit:
    movzx ecx, byte [rsi]
    sub ecx, '0'
    cmp ecx, 9
    ja .done
    imul rax, rax, 10
    add rax, rcx
    inc rsi
    jmp .digit
.done:
    test r8d, r8d ; check internal non zero flag
    jz .store
    neg rax
.store:
    mov [rdi], rsi
    mov edx, 1
    ret
.eof:
    mov [rdi], rsi
    xor eax, eax
    xor edx, edx
    ret

; next_char(rdi = char** cursor) -> rax = char, rdx = 1 found / 0 end of input
global next_char
next_char:
    mov rsi, [rdi]
    movzx eax, byte [rsi]
    test al, al
    jz .eof

    ;output result
    inc rsi
    mov [rdi], rsi
    mov edx, 1
    ret
.eof:
    xor eax, eax
    xor edx, edx
    ret

; next_line(rdi = char** cursor) -> rax = line start (0 at end), rdx = length
global next_line
next_line:
    mov rax, [rdi]
    cmp byte [rax], 0 ; check null termination
    je .eof
    mov rsi, rax
.scan:
    movzx ecx, byte [rsi]
    test cl, cl
    jz .last
    cmp cl, 10
    je .newline
    inc rsi
    jmp .scan
.newline:
    mov rdx, rsi
    sub rdx, rax
    inc rsi                     ; skip '\n'
    mov [rdi], rsi
    ret
.last:
    mov rdx, rsi
    sub rdx, rax
    mov [rdi], rsi
    ret
.eof:
    xor eax, eax
    xor edx, edx
    ret


; next_line(rdi = char* buffer) -> rax = remaining chars in line (until line or file end)
global get_line_width
get_line_width:
    xor eax, eax
.next:
    movzx ecx, byte [rdi]
    test cl, cl
    jz .done
    cmp cl, LF
    jz .done
    inc qword rax
    inc qword rdi
    jmp .next
.done:
    ret
