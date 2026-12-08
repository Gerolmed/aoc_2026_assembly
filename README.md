# My Cheat Sheet

Just building this on the fly to relearn assembly after ages...
This is just for myself not explanatory in any way

### Alignment after call.

Be sure to run `sub rsp, 8` before a libc call to ensure stack alignment as call pushes 8. (This also needs to be popped
afterwards)

### Reset base pointer for function frames

This is convention only. It sets base rbp and moves rsp to base for a new pointer frame

```nasm
push rbp
mov rbp, rsp

;...

mov rsp, rbp
pop rbp
ret

```

### Calling convention (System V AMD64 ABI — Linux/macOS)

Applies to every C function call (libc or not).

| What                               | Where                                                       |
|------------------------------------|-------------------------------------------------------------|
| Integer/pointer args 1–6           | `rdi`, `rsi`, `rdx`, `rcx`, `r8`, `r9`                      |
| Float/double args 1–8              | `xmm0`–`xmm7` (counted separately from integer args)        |
| Further args                       | stack, pushed in reverse (arg 7 at `[rsp]` at the `call`)   |
| Return value                       | `rax` (`rdx:rax` for 128-bit), floats in `xmm0`             |
| Caller-saved (callee may clobber)  | `rax`, `rcx`, `rdx`, `rsi`, `rdi`, `r8`–`r11`, all `xmm`    |
| Callee-saved (must be preserved)   | `rbx`, `rbp`, `r12`–`r15`, `rsp`                            |
| Stack before `call`                | 16-byte aligned                                             |
| Variadic functions (`printf`, ...) | `al` = number of `xmm` registers used (`xor eax, eax` if 0) |

### Registers

| 128 bit        | 64 bit     | 32 bit       | 16 bit       | 8 bit MSB | 8 bit LSB    | Notes                                  |
|----------------|------------|--------------|--------------|-----------|--------------|----------------------------------------|
|                | `RAX`      | `EAX`        | `AX`         | `AH`      | `AL`         | Accumulator                            |
|                | `RBX`      | `EBX`        | `BX`         | `BH`      | `BL`         | Base index (arrays)                    |
|                | `RCX`      | `ECX`        | `CX`         | `CH`      | `CL`         | Counter (loops, strings)               |
|                | `RDX`      | `EDX`        | `DX`         | `DH`      | `DL`         | Extend accumulator                     |
|                | `RSI`      | `ESI`        | `SI`         |           | `SIL`        | Source index (strings)                 |
|                | `RDI`      | `EDI`        | `DI`         |           | `DIL`        | Destination index (strings)            |
|                | `RSP`      | `ESP`        | `SP`         |           | `SPL`        | Stack pointer (top of stack)           |
|                | `RBP`      | `EBP`        | `BP`         |           | `BPL`        | Base pointer (base of current frame)   |
|                | `R8`–`R15` | `R8D`–`R15D` | `R8W`–`R15W` |           | `R8B`–`R15B` | 8 additional general purpose registers |
|                | `RIP`      | `EIP`        | `IP`         |           |              | Instruction pointer (program counter)  |
|                | `RFLAGS`   | `EFLAGS`     | `FLAGS`      |           |              | Flags register                         |
| `XMM0`–`XMM15` |            |              |              |           |              | 16 floating-point / SIMD registers     |


rbx, rbp, rsp and r12–r15 => non-volatile (need push/pop)

Writing a 32-bit register zero-extends into the full 64-bit register (`mov esi, 1` → `rsi = 1`).
Writing an 8- or 16-bit register leaves the remaining bits unchanged.

At main startup rdi = argc, rsi = argv, rdx = envp

### BSS section

```nasm
section .bss
    addr_1: resb 64 ; 64 bytes
    
```

### memory directives

| BSS     |            |                     | Directive (data)    |                                                    |
|------|-----------------|---------------------------|---------|----------------------------------------------------|
| resb | 	Byte	       | 1 byte (8 bits)	     | db  | Characters, raw byte buffers, strings              |
| resw | 	Word	       | 2 bytes (16 bits)	   | dw	  | 16-bit integers, UTF-16 characters                 |
| resd | 	Doubleword | 	4 bytes (32 bits)	   | dd	  | 32-bit integers, single-precision float            |
| resq | 	Quadword   | 	8 bytes (64 bits)   | dq	  | 64-bit integers, pointers, double floats           |
| rest | 	Ten-byte   | 	10 bytes (80 bits)	  | dt	  | Legacy x87 extended-precision floats (long double) |
| reso | 	Octoword   | 	16 bytes (128 bits) | do	  | 128-bit integers, SSE/XMM registers                |
| resy | 	Yword	      | 32 bytes (256 bits) | dy 	 | AVX / YMM vector registers                         |
| resz | 	Zword	      | 64 bytes (512 bits) | dz  |                                                    |
