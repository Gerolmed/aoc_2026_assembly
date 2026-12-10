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
    xor eax, eax ; x iterator
    mov r12, rcx
    mov r13, rdi
    mov r14, rsi
    mov r15, rdx
    xor ecx, ecx ; y iterator

.next: ; run rect detect, loop remaining x
    inc rax
    mov r8, rax
    add r8, r14
    cmp r8, r12
    jge .done_x ; reached end of line

    ; detect top right corner
    mov rdi, r13
    mov rsi, r14
    add rsi, rax ; x + dx
    mov rdx, r15
    add rdx, rcx ; y + dy
    push rcx
    push rax
    mov rcx, r12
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
    sub rsi, rcx ; x - dy
    mov rdx, r15
    add rdx, rax ; y + dx
    push rcx
    push rax
    mov rcx, r12
    call_safe get_char_at
    mov rdx, rax
    pop rax
    pop rcx

    cmp rdx, '.'
    je .next

    ; now check bottom right
    mov rdi, r13
    mov rsi, r14
    add rsi, rax ; x + dx
    sub rsi, rcx ; (x + dx) - dy
    mov rdx, r15
    add rdx, rcx ; y + dy
    add rdx, rax ; (y + dy) + dx
    push rcx
    push rax
    mov rcx, r12
    call_safe get_char_at
    mov rdx, rax
    pop rax
    pop rcx

    cmp rdx, '.'
    je .next

    ; found a rect
    inc rbx

    jmp .next
.done_x:
    xor rax, rax ; reset X
    inc rcx ; increment Y
    mov r8, rcx
    add r8, r15
    cmp r8, r12
    jge .done ; reached end of line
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
    cmp rsi, rcx
    jge .out_of_bounds
    cmp rsi, 0
    jl .out_of_bounds

    cmp rdx, rcx
    jge .out_of_bounds
    cmp rdx, 0
    jl .out_of_bounds

    inc rcx ; add \n to line width
    imul rdx, rcx
    add rdx, rsi

    movzx eax, byte [rdi + rdx]
    ret
.out_of_bounds:
    mov eax, '.'
    ret