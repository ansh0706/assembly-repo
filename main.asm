; ==========================================
; Hello World
; Arquitetura: x86-64 (64 bits)
; Sistema: Linux
; Sintaxe: NASM
; Syscalls: Convenção de 64 bits
; ==========================================

global _start

section .text
msg db 'Hello, World!', 0

_start:
    mov rax, 1          ; ID 1 da syscall write
    mov rdi, 1          ; Descritor 1: saída padrão (stdout)
    mov rsi, msg        ; Endereço da mensagem (buffer)
    mov rdx, 14         ; Quantidade de bytes a escrever
    syscall             ; Executa a chamada de sistema
    mov rax, 60         ; ID 60 da syscall exit
    xor rdi, rdi        ; Define o código de saída como zero
    syscall             ; Executa a chamada de sistema
