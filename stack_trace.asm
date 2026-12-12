; ==========================================
; stack-trace
; Rastreamento de pilha em assembly
; Arquitetura: x86-64
; Sintaxe: NASM
; Syscalls: Convenção de 64 bits
; ==========================================

section .text
    global _start

; Inicia a sequencia de chamadas e encerra
; o programa.
_start:
    xor rbp, rbp
    call teste1
    mov rdi, 0
    mov rax, 60
    syscall

; Exibe uma string no terminal.
; RSI = endereco da string
; RDX = quantidade de bytes

print_string:
    mov eax, 1
    mov edi, 1
    syscall
    ret

; Converte o valor de RAX para decimal
; e exibe o resultado.

int_to_string:
    push rbx
    lea rdi, [rel buffer + 20]
    mov rbx, 10

.convert_loop:
    xor edx, edx
    div rbx
    add dl, '0'
    dec rdi
    mov [rdi], dl
    test rax, rax
    jnz .convert_loop

    mov rsi, rdi
    lea rdx, [rel buffer + 20]
    sub rdx, rdi
    call print_string
    pop rbx
    ret

; Primeira funcao da cadeia de chamadas.
; Cria seu frame e chama teste2.

teste1:
    push rbp
    mov rbp, rsp
    call teste2
    pop rbp
    ret

; Segunda funcao da cadeia de chamadas.
; Chama stack_trace para iniciar o rastreamento.

teste2:
    push rbp
    mov rbp, rsp
    call stack_trace
    pop rbp
    ret

; Percorre a cadeia de frames da pilha
; e exibe os enderecos de retorno.

stack_trace:
    push rbp
    mov rbp, rsp
    sub rsp, 16

    ; Guarda o endereco do frame atual
    mov [rbp-8], rbp

.loop:
    mov rax, [rbp-8]
    test rax, rax
    jz .end

    ; Exibe o identificador da chamada
    mov rsi, msg1
    mov edx, len1
    call print_string

    ; Recupera e exibe o endereco de retorno
    mov rax, [rbp-8]
    mov rax, [rax+8]
    call int_to_string

    ; Exibe uma quebra de linha
    mov rsi, newline
    mov edx, 1
    call print_string

    ; Recupera o endereco do frame anterior
    mov rax, [rbp-8]
    mov rax, [rax]
    test rax, rax
    jz .end

    ; Interrompe o percurso se o frame anterior
    ; nao estiver em um endereco crescente
    cmp rax, [rbp-8]
    jbe .end

    ; Continua o rastreamento pelo frame anterior
    mov [rbp-8], rax
    jmp .loop

.end:
    ; Libera o espaco local e restaura o frame
    add rsp, 16
    pop rbp
    ret

section .data
; Mensagens utilizadas na exibicao
msg1 db "Call @"
len1 equ $ - msg1
newline db 10

section .bss
; Buffer para conversao de numeros
buffer resb 20
