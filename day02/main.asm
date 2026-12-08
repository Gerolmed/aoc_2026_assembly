%include "common.inc"

%ifndef INPUT_PATH
%define INPUT_PATH "input.txt"
%endif

section .rodata
default_input: db INPUT_PATH, 0

section .text
global main

main:
    sub rsp, 8




    add rsp, 8
    xor eax, eax ; exit code 0
    ret