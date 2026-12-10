global _start

section .data
    msg db "Digite seu nome: "
    len equ $ - msg

    saudacao db "Ola, "
    len_saudacao equ $ - saudacao

section .bss
    nome resb 64

section .text

_start:

    ; Exibe a mensagem
    mov rax, 1
    mov rdi, 1
    mov rsi, msg
    mov rdx, len
    syscall

    ; Lê o nome digitado
    mov rax, 0
    mov rdi, 0
    mov rsi, nome
    mov rdx, 64
    syscall

    ; Guarda a quantidade de bytes lidos
    mov r12, rax

    ; Exibe a saudação
    mov rax, 1
    mov rdi, 1
    mov rsi, saudacao
    mov rdx, len_saudacao
    syscall

    ; Exibe o nome digitado
    mov rax, 1
    mov rdi, 1
    mov rsi, nome
    mov rdx, r12
    syscall

    ; Encerra o programa
    mov rax, 60
    xor rdi, rdi
    syscall
