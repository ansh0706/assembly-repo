; ==========================================
; syscall-tool
; Leitor de arquivos para Linux
; Arquitetura: x86-64
; Sintaxe: NASM
; Versao: 1.0
; ==========================================

global _start

section .data

    ; Mensagens do programa
    prompt db "Digite o caminho do arquivo: "
    prompt_len equ $ - prompt

    erro_uso db "Uso: ./syscall-tool [arquivo]", 10
    erro_uso_len equ $ - erro_uso

    erro_entrada db "Erro: nao foi possivel ler o caminho.", 10
    erro_entrada_len equ $ - erro_entrada

    erro_abertura db "Erro: nao foi possivel abrir o arquivo.", 10
    erro_abertura_len equ $ - erro_abertura

    erro_leitura db "Erro: falha ao ler o arquivo.", 10
    erro_leitura_len equ $ - erro_leitura

    erro_escrita db "Erro: falha ao escrever no terminal.", 10
    erro_escrita_len equ $ - erro_escrita

section .bss

    ; Buffer para armazenar o caminho
    path_buffer resb 4096

    ; Buffer para armazenar os dados do arquivo
    io_buffer resb 4096

section .text

; ==========================================
; write_all
; Escreve todos os bytes solicitados.
;
; Entrada:
; RDI = descritor de destino (arquivo ou terminal)
; RSI = endereco dos dados
; RDX = quantidade de bytes
; ==========================================

write_all:

    push r12
    push r13
    push r15

    mov r15, rdi
    mov r12, rsi
    mov r13, rdx

.write_loop:

    test r13, r13
    jz .write_success

    mov rax, 1
    mov rdi, r15
    mov rsi, r12
    mov rdx, r13
    syscall
     ; Verifica se a escrita retornou erro
    test rax, rax
    js .write_error
    ; Verifica se nenhum byte foi escrito
    test rax, rax
    jz .write_error

    add r12, rax
    sub r13, rax

    jmp .write_loop

.write_success:

    xor rax, rax
    jmp .write_end

.write_error:

    mov rax, -1

.write_end:

    pop r15
    pop r13
    pop r12

    ret

; ==========================================
; read_file
; Abre e le o arquivo informado.
; ==========================================

read_file:

    ; Abre o arquivo em modo somente leitura
    mov rax, 2
    mov rsi, 0
    mov rdx, 0
    syscall

    test rax, rax
    js .open_error

    ; Guarda o descritor do arquivo
    mov r14, rax

.read_loop:

    ; Le ate 4096 bytes
    mov rax, 0
    mov rdi, r14
    lea rsi, [rel io_buffer]
    mov rdx, 4096
    syscall

    test rax, rax
    js .read_error

    ; Zero significa fim do arquivo
    test rax, rax
    jz .read_finished

    ; Exibe os dados recebidos
    mov rdx, rax
    mov rdi, 1
    lea rsi, [rel io_buffer]
    call write_all

    test rax, rax
    js .write_error

    jmp .read_loop

.read_finished:

    ; Fecha o arquivo
    mov rax, 3
    mov rdi, r14
    syscall

    test rax, rax
    js .close_error

    xor rax, rax
    ret

.open_error:

    mov rdi, 2
    lea rsi, [rel erro_abertura]
    mov rdx, erro_abertura_len
    call write_all

    mov rax, -1
    ret

.read_error:

    ; Fecha o arquivo antes de informar o erro
    mov rax, 3
    mov rdi, r14
    syscall

    mov rdi, 2
    lea rsi, [rel erro_leitura]
    mov rdx, erro_leitura_len
    call write_all

    mov rax, -1
    ret

.write_error:

    mov rax, 3
    mov rdi, r14
    syscall

    mov rdi, 2
    lea rsi, [rel erro_escrita]
    mov rdx, erro_escrita_len
    call write_all

    mov rax, -1
    ret

.close_error:

    mov rdi, 2
    lea rsi, [rel erro_leitura]
    mov rdx, erro_leitura_len
    call write_all

    mov rax, -1
    ret

; ==========================================
; _start
; Ponto de entrada do programa.
; ==========================================

_start:

    ; Verifica a quantidade de argumentos
    mov rax, [rsp]

    cmp rax, 1
    je .interactive

    cmp rax, 2
    je .argument

    ; Quantidade invalida de argumentos
    mov rdi, 2
    lea rsi, [rel erro_uso]
    mov rdx, erro_uso_len
    call write_all

    jmp .exit_error

; ==========================================
; Caminho informado como argumento
; ==========================================

.argument:

    mov rdi, [rsp + 16]
    jmp .execute

; ==========================================
; Solicita o caminho ao usuario
; ==========================================

.interactive:

    mov rdi, 1
    lea rsi, [rel prompt]
    mov rdx, prompt_len
    call write_all

    test rax, rax
    js .exit_error

    ; Recebe o caminho digitado
    mov rax, 0
    mov rdi, 0
    lea rsi, [rel path_buffer]
    mov rdx, 4095
    syscall

    test rax, rax
    jle .input_error

    ; Evita aceitar um caminho truncado
    cmp rax, 4095
    je .input_error

    ; Adiciona terminador nulo
    mov rbx, rax
    lea rdi, [rel path_buffer]
    mov byte [rdi + rbx], 0

    ; Remove quebra de linha
    cmp byte [rdi + rbx - 1], 10
    jne .check_cr

    mov byte [rdi + rbx - 1], 0
    dec rbx

.check_cr:

    ; Remove o caractere CR '\r' (código 13 na tabela ASCII), usado em quebras de linha do Windows
    test rbx, rbx
    jz .input_error

    cmp byte [rdi + rbx - 1], 13
    jne .check_empty

    mov byte [rdi + rbx - 1], 0

.check_empty:

    cmp byte [rdi], 0
    je .input_error

    lea rdi, [rel path_buffer]

; ==========================================
; Executa a leitura
; ==========================================

.execute:

    call read_file

    test rax, rax
    js .exit_error

    jmp .exit_success

; ==========================================
; Tratamento de entrada invalida
; ==========================================

.input_error:

    mov rdi, 2
    lea rsi, [rel erro_entrada]
    mov rdx, erro_entrada_len
    call write_all

    jmp .exit_error

; ==========================================
; Encerramento do programa
; ==========================================

.exit_success:

    mov rax, 60
    xor rdi, rdi
    syscall

.exit_error:

    mov rax, 60
    mov rdi, 1
    syscall
