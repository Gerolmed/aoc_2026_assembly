%include "common.inc"

%ifndef INPUT_PATH
%define INPUT_PATH "input.txt"
%endif

%define OPTIMIZED_DISTANCE

section .rodata
default_input: db INPUT_PATH, 0
fmt_char: db "%c", 0
fmt_result: db "Traveled Distance: %ld", 0

section .bss
cursor: resq 1
%ifdef OPTIMIZED_DISTANCE
steps_count: resq 6 ; steps to take for each checkpoint
%endif

section .text
global main

main:
    sub rsp, 8
    push rbx; step_acc
    push r12; buffer / step index for optimized path after initial count
    push r13; tmp_char
    push r14; optmized: step_idx

    xor rbx, rbx
    xor r13, r13
    xor r14, r14

    lea rdi, [default_input]
    call_safe read_file
    mov r12, rax
    mov [cursor], rax

%ifdef OPTIMIZED_DISTANCE
    call_safe count_checkpoints
%endif

.next:
%ifdef OPTIMIZED_DISTANCE
    cmp qword [steps_count + r14 * 8], 0
    je .next_idx
    dec qword [steps_count + r14 * 8]
    mov rax, r14
    jmp .do_step
.next_idx:
    test r14, r14
    jz .to_back
    ;step back

    dec r14
    test r14, r14
    jz .done

    jmp .next
.to_back:
    mov r14, 5 ; jump to last item
    jmp .next

%else
    lea rdi, byte [cursor]
    call_safe next_char
    test edx, edx
    jz .done
    ; interp char at rax
    mov rdi, rax
    call_safe char_to_step ; rax is now target_step
%endif
.do_step: ; expect next step at rax and current at r13
    ; actually step forward
    mov rdi, r13
    mov rsi, rax
    call_safe measure_step
    add rbx, rax
    mov r13, rdx

.post_step:
    ; just a debug print
    mov rdi, r13
    call_safe step_to_char
    mov rdi, rax
    call_safe print_append_char
    jmp .next
.done:


    mov rdi, LF
    call_safe print_append_char
    mov rdi, rbx
    call_safe print_result

    ; free buffer
    mov rdi, r12
    call_safe free


    pop r14
    pop r13
    pop r12
    pop rbx
    add rsp, 8
    xor eax, eax ; exit code 0
    ret

; char_to_step(rdi = char) -> rax = step_idx; roygbv
char_to_step:
    sub rsp, 8

    mov rax, 0
    cmp rdi, 'r'
    je .done

    inc rax
    cmp rdi, 'o'
    je .done

    inc rax
    cmp rdi, 'y'
    je .done

    inc rax
    cmp rdi, 'g'
    je .done

    inc rax
    cmp rdi, 'b'
    je .done

    inc rax
    cmp rdi, 'v'
    je .done

    ud2
.done:
    add rsp, 8
    ret

; step_to_char(rdi = step) -> rax = char
step_to_char:
    sub rsp, 8

    mov rax, 'r'
    cmp rdi, 0
    je .done

    mov rax, 'o'
    cmp rdi, 1
    je .done

    mov rax, 'y'
    cmp rdi, 2
    je .done

    mov rax, 'g'
    cmp rdi, 3
    je .done

    mov rax, 'b'
    cmp rdi, 4
    je .done

    mov rax, 'v'
    cmp rdi, 5
    je .done

    ud2
.done:
    add rsp, 8
    ret


; measure_step(rdi = step_start, rsi = step_next) -> rax = distance, rdx = new_step
measure_step:
    mov rdx, rsi ; new_step is guaranteed
    mov rax, rsi ; out distance

    cmp rdi, rsi
    jl .forward
    ; detected loop around
    add rax, 6
.forward:
    sub rax, rdi ; get distance
    ret


; print_append_char(rdi = char)
print_append_char:
    sub rsp, 8
    mov rsi, rdi
    lea rdi, [fmt_char]
    xor eax, eax
    call_safe printf
    add rsp, 8
    ret
; print_result(rdi = distance_traveled)
print_result:
    sub rsp, 8
    mov rsi, rdi
    lea rdi, [fmt_result]
    xor eax, eax
    call_safe printf
    add rsp, 8
    ret

; count_checkpoints() -> uses cursor, writes in steps_count
count_checkpoints:
    sub rsp, 8

.next:
    lea rdi, byte [cursor]
    call_safe next_char
    test edx, edx
    jz .done
    mov rdi, rax
    call_safe char_to_step ; rax is now target_step
    inc qword [steps_count + rax * 8]

    jmp .next
.done:
    add rsp, 8
    ret
