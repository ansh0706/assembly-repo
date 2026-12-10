section .data
  float_number1 dq 1.50
  float_number2 dq 2.50

section .text

global _start

_start:
  ; Carrega os valores na FPU
  fld qword [float_number1] ; ST0 = 1.50
  fld qword [float_number2] ; ST0 = 2.50, ST1 = 1.50

  ; Soma os valores
  faddp st1, st0            ; ST0 = 4.00

  ; Adiciona float_number2 novamente
  fld qword [float_number2] ; ST0 = 2.50, ST1 = 4.00
  faddp st1, st0            ; ST0 = 6.50
