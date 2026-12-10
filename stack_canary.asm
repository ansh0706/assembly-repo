global _start

section .text

; Encerra o programa com erro
crash:
  mov rax, 60
  mov rdi, 1
  syscall

; Inicializa o valor do canary
init_canary:
  push 0x25
  pop rax
  ret

_start:
  ; Inicializa o canary e reserva espaço na pilha
  call init_canary
  sub rsp, 8
  mov qword [rsp], rax

  ; Verifica se o canary foi alterado
  cmp rax, qword [rsp]
  jne crash

  ; Encerra o programa sem erro
  mov rax, 60
  mov rdi, 0
  syscall"
