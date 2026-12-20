.intel_syntax noprefix
.section .data
array:
    .long 7, 0, 42, 0xffffffff, 15
    .long 15, 0xffffffff, 42, 0, 7
result: .byte 0
output: .ascii "0\n"

.section .text
.global _start
_start:
    lea rsi, [rip + array]
    lea rdi, [rsi + 9*4]
    mov ecx, 5
    xor eax, eax
pair_loop:
    mov edx, [rsi]
    cmp edx, [rdi]
    jne save_result
    add rsi, 4
    sub rdi, 4
    dec ecx
    jnz pair_loop
    mov al, 1
save_result:
    mov [rip + result], al
show_result:
    add al, '0'
    mov [rip + output], al
    mov eax, 1                 # write(1, output, 2)
    mov edi, 1
    lea rsi, [rip + output]
    mov edx, 2
    syscall
    mov eax, 60                # exit(0)
    xor edi, edi
    syscall
.section .note.GNU-stack,"",@progbits
