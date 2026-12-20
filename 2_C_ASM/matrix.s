.intel_syntax noprefix
.text
.global multiply
.type multiply, @function
# System V: RDI=A, RSI=B, RDX=C, RCX=m, R8=n, R9=l
# All dimensions are positive. Each result occupies 16 bytes.
multiply:
    push rbx
    push rbp
    push r12
    push r13
    mov r12, rdx                # next output address
    mov r13, rcx                # rows remaining
row_loop:
    xor ebx, ebx                # j = 0
col_loop:
    lea rbp, [rsi + rbx*4]      # B[0][j]
    xor ecx, ecx                # k = 0
    xor r10d, r10d              # low half
    xor r11d, r11d              # high half
dot_loop:
    movsxd rax, DWORD PTR [rdi + rcx*4]
    movsxd rdx, DWORD PTR [rbp]
    imul rax, rdx
    cqo                         # sign extend to RDX:RAX
    add r10, rax
    adc r11, rdx
accumulated:
    lea rbp, [rbp + r9*4]       # next row in B
    inc rcx
    cmp rcx, r8
    jb dot_loop
    mov [r12], r10
    mov [r12 + 8], r11
    add r12, 16
    inc rbx
    cmp rbx, r9
    jb col_loop
    lea rdi, [rdi + r8*4]       # next row in A
    dec r13
    jnz row_loop
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.size multiply, .-multiply
.section .note.GNU-stack,"",@progbits
