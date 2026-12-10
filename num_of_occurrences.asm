section .data
  msg db "Texto: "
  msg2 db "Procurar: "
  result db "Ocorrencias: "
  newline db 10
  inp times 256 db 0
  search times 64 db 0
  occ db '0'

section .text
  global _start

; Conta as ocorrencias do termo no texto
number_of_occurrences:
  xor rcx, rcx

search_loop:
  cmp rcx, r10
  ja count_end
  xor rdx, rdx

; Compara os caracteres do termo
compare:
  cmp rdx, r9
  je add_occ
  mov al, [inp + rcx + rdx]
  cmp al, [search + rdx]
  jne next
  inc rdx
  jmp compare

; Incrementa o contador de ocorrencias
add_occ:
  inc byte [occ]

next:
  inc rcx
  jmp search_loop

count_end:
  ret

; Entrada e saida do programa
_start:
  mov rax, 1
  mov rdi, 1
  mov rsi, msg
  mov rdx, 7
  syscall

  xor rax, rax
  mov rdi, 0
  mov rsi, inp
  mov rdx, 256
  syscall
  mov r8, rax
  dec r8

  mov rax, 1
  mov rdi, 1
  mov rsi, msg2
  mov rdx, 10
  syscall

  xor rax, rax
  mov rdi, 0
  mov rsi, search
  mov rdx, 64
  syscall
  mov r9, rax
  dec r9

  ; Calcula as posicoes possiveis para a busca
  mov r10, r8
  sub r10, r9
  jc finish
  call number_of_occurrences

  ; Exibe o resultado
  mov rax, 1
  mov rdi, 1
  mov rsi, result
  mov rdx, 13
  syscall

  mov rax, 1
  mov rdi, 1
  mov rsi, occ
  mov rdx, 1
  syscall

  mov rax, 1
  mov rdi, 1
  mov rsi, newline
  mov rdx, 1
  syscall

; Encerra o programa
finish:
  mov rax, 60
  xor rdi, rdi
  syscall
