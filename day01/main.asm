%include "common.inc"

%ifndef INPUT_PATH
%define INPUT_PATH "input.txt"
%endif

;%define LARGEST

section .rodata
default_input: db INPUT_PATH, 0

%ifdef LARGEST
txt_label: db "Top", 0
%else
txt_label: db "Lowest", 0
%endif

fmt_result:  db "%s Result #%ld: %ld", LF, 0
fmt_final_mult:  db "%s Results Multiplied: %ld", LF, 0

section .bss
data_list: resq 1000 ; the occurrences of each number (max 999)
top_3: resq 3 ; top 3 IDS
cursor: resq 1 ; used for reading line by line

section .text
global main
main:
    push r12 ; input buffer
    sub rsp, 8 ; align stack to 16

    lea rax, [default_input]
    cmp edi, 2                  ; argc >= 2 → use argv[1]
    jl .load
    mov rax, [rsi + 8]
.load:
    mov rdi, rax
    call read_file
    mov r12, rax ; write buffer ptr to r12
    mov [cursor], rax

    xor ebx, ebx
.next:
    lea rdi, [cursor]
    call parse_int
    test rdx, rdx
    jz .done
    add qword [data_list + rax * 8], 1
    jmp .next

.done:
    ; Find largest/smallest
    mov rdi, 0
    mov rsi, 0
    call find_largest
    mov [top_3 + 0], rax

    mov rdi, 1
    call find_largest
    mov [top_3 + 1 * 8], rax
    mov rdi, 2
    call find_largest
    mov [top_3 + 2 * 8], rax


    ; Print all results
    push rbx

    lea rdi, [fmt_result]
    lea rsi, [txt_label]
    mov rdx, 1
    mov rcx, [top_3]
    call print_local

    lea rdi, [fmt_result]
    lea rsi, [txt_label]
    mov rdx, 2
    mov rcx, [top_3+1 * 8]
    call print_local


    lea rdi, [fmt_result]
    lea rsi, [txt_label]
    mov rdx, 3
    mov rcx, [top_3+2 * 8]
    call print_local

    ; Multiply top results
    mov rax, [top_3]
    mul qword [top_3+1 * 8]
    mul qword [top_3+2 * 8]
    mov rbx, rax

    mov rdi, rbx ; print sum of all three indices
    ;call print_top_mult

    lea rdi, [fmt_final_mult]
    lea rsi, [txt_label]
    mov rdx, rbx
    call print_local

    pop rbx

    mov rdi, r12
    call free
    xor eax, eax


    add rsp, 8
    pop r12
    ret


; find_largest(rdi = top_x_idx) -> rax = largest index
find_largest:
    sub rsp, 8
    push r12; largest index
    push r13; largest value
    xor r12, r12
    xor r13, r13
    xor ecx, ecx
.loop:
    mov r8, 0 ; check previous top values
.loop_top:
    ; check if already a top 1 or 2 value
    cmp r8, rdi
    jz .loop_compare

    cmp [top_3 + r8 * 8], ecx
    je .next ; skip if a match is found

    add r8, 1
    cmp r8, rdi
    jl .loop_top ; loop if less than nr 1000
.loop_compare:
    ; skip unused numbers
    mov r8, [data_list + ecx * 8]
    test r8, r8
    jz .next

    ; if unassigned use this as first value (prevents lowest always 0)
    test r12, r12
    jz .loop_assign

    ; check if larger/smaller skip
    cmp r13, [data_list + ecx * 8]
%ifdef LARGEST
    jge .next
%else
    jle .next
%endif

.loop_assign:
    ; new larger value deteced
    mov r12d, ecx
    mov r13, [data_list + ecx * 8]
.next:
    add ecx, 1
    cmp ecx, 1000
    jl .loop ; loop if less than nr 1000
.done:
    mov rax, r12
    pop r13
    pop r12
    add rsp, 8
    ret

print_local:
    sub rsp, 8
    xor eax, eax
    call printf
    add rsp, 8
    ret