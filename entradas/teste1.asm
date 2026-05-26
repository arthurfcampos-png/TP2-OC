lb x1, 32(x0)
add x2, x1, x0
add x1, x1, x2
and x1, x1, x2
bne x1, x2, SAIDA
sll x1, x1, x2
sb x1, 0(x0)
SAIDA:
ori x1, x1, 1
sb x1, 0(x0)