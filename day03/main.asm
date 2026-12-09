%include "common.inc"

%ifndef INPUT_PATH
%define INPUT_PATH "input.txt"
%endif

%define OPTIMIZED_DISTANCE

section .rodata
default_input: db INPUT_PATH, 0

section .bss
    cursor: resq 1


section .text
global main

main:
    ;sub rsp, 8
    push rbx; rects found
    push r12; buffer
    push r13; grid width
    push r14; x
    push r15; y

    xor ebx, ebx
    xor r14d, r14d
    xor r15d, r15d


    lea rdi, [default_input]
    call_safe read_file
    mov r12, rax
    mov [cursor], rax

    mov rdi, r12
    call_safe get_line_width
    mov r13, rax

.next_find_rect_origin:
    lea rdi, [cursor]
    call_safe next_char

    test al, al
    jz .done ; file end
    cmp byte al, LF
    je .line_end ; line end, go to next line

    cmp byte al, '.'
    je .continue ; empty tile, ignored for "rect" start

    ; now find all valid rectangles with this tile at top left

    mov rdi, r12
    mov rsi , r14
    mov rdx , r15
    mov rcx , r13
    call_safe find_rects

    add rbx, rax ; accumulate rect count

.continue:
    inc r14 ; increment X
    jmp .next_find_rect_origin
.line_end:
    xor r14d, r14d
    inc r15 ; increment Y
    jmp .next_find_rect_origin

.done:
    mov rdi, rbx
    call_safe print_int

    ; free buffer
    mov rdi, r12
    call_safe free


    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ;add rsp, 8
    xor eax, eax ; exit code 0
    ret


; get_char_at(rdi = char *buffer, rsi = x, rdx = y, rcx = line_width) -> rax = rect count
find_rects:
    push rbp
    mov rbp, rsp
    sub rsp, 8 ; alignment push
    push rbx ; rect count
    push r12 ; line_width
    push r13 ; buffer
    push r14 ; x
    push r15 ; y

    ; init vars
    xor ebx, ebx
    xor eax, eax
    mov r12, rcx
    mov r13, rdi
    mov r14, rsi
    mov r15, rdx

    ; if y space is less then remaining x
    ; line width for x we can shorten line width
    cmp r14, r15
    jge .next

    sub r12, r15
    add r12, r14

.next: ; run rect detect, loop remaining x
    inc rax
    mov r8, rax
    add r8, r14
    cmp r8, r12
    jge .done ; reached end of line

    mov rdi, r13
    mov rsi, r14
    add rsi, rax ; add X offset
    mov rdx, r15
    push rcx ; rcs should already be correct to actual full line width
    push rax
    call_safe get_char_at
    mov rdx, rax
    pop rax
    pop rcx

    cmp rdx, '.'
    je .next

    ; left and right exist
    ; now check bottom left
    mov rdi, r13
    mov rsi, r14
    mov rdx, r15
    add rdx, rax ; add Y offset
    push rcx ; rcs should already be correct to actual full line width
    push rax
    call_safe get_char_at
    mov rdx, rax
    pop rax
    pop rcx

    cmp rdx, '.'
    je .next

    ; now check bottom right
    mov rdi, r13
    mov rsi, r14
    add rsi, rax ; add X offset
    mov rdx, r15
    add rdx, rax ; add Y offset
    push rcx ; rcs should already be correct to actual full line width
    push rax
    call_safe get_char_at
    mov rdx, rax
    pop rax
    pop rcx

    cmp rdx, '.'
    je .next

    ; found a rect
    inc rbx

    jmp .next
.done:
    mov rax, rbx
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    add rsp, 8
    pop rbp
    ret

; get_char_at(rdi = char *buffer, rsi = x, rdx = y, rcx = line_width) -> rax = char
get_char_at:
    inc rcx ; add \n to line width
    imul rdx, rcx
    add rdx, rsi

    movzx eax, byte [rdi + rdx]
    ret