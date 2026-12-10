global main
extern usleep

section .data
  msg db 'Assembly Linux', 10
  len equ $ - msg
  clear db 27, '[', '2', 'J', 27, '[', 'H'
  clear_len equ $ - clear
  n dq 1

section .text

; Apaga a tela e escreve a mensagem
loop:
  mov rax, 1
  mov rdi, 1
  mov rsi, clear
  mov rdx, clear_len
  syscall

  mov rax, 1
  mov rdi, 1
  mov rsi, msg
  mov rdx, [n]
  syscall

  ; Aguarda 300 milissegundos
  mov rdi, 300000
  call usleep

  add qword [n], 1
  cmp qword [n], len
  jbe loop

  ; Retorna ao sistema operacional
  xor eax, eax
  ret

; Ponto de entrada do programa
main:
  mov qword [n], 1
  jmp loop
