global _start

section .data
  msg db 'Idade permitida', 10
  len equ $ - msg

section .text

; Encerra o programa
end:
  mov rax, 60
  xor rdi, rdi
  syscall

; Exibe a mensagem
print:
  mov rax, 1
  mov rdi, 1
  mov rsi, msg
  mov rdx, len
  syscall
  jmp end

; Repete ate atingir a idade minima
loop:
  sub edi, 1
  cmp edx, edi
  je print
  jmp loop

; Compara a idade inicial (20) com a idade minima (18)
_start:
  mov edx, 18
  mov edi, 20
  cmp edx, edi
  je print
  jmp loop
