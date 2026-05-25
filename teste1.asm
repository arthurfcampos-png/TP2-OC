# Estado inicial da memoria: mem[4] = 0x07 (7 decimal, 1 byte)
# Todos os registradores iniciam em 0

lb   x1, 4(x0)      # x1 = sext(mem[4]) = 7
add  x2, x1, x0     # x2 = 7 + 0 = 7
add  x1, x1, x2     # x1 = 7 + 7 = 14
and  x1, x1, x2     # x1 = 14 & 7 = 6   (x1 agora difere de x2)
bne  x1, x2, SAIDA  # x1(6) != x2(7): DESVIA para SAIDA

# Se chegar aqui, o BNE esta errado
sll  x1, x1, x2     # executado erroneamente - resultado corrompido
sb   x1, 0(x0)      # armazena resultado errado

SAIDA:
ori  x1, x1, 1      # x1 = 6 | 1 = 7
sb   x1, 0(x0)      # mem[0] = 7 (byte menos significativo de x1)

# Resultado correto: x1=7, x2=7, mem[0]=0x07
