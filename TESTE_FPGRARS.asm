# Teste independente: nao altera o jogo e nao usa a pilha do RISC-V.
# Executa 100.000 consultas ao relogio. Rode com TESTAR_FPGRARS.bat.
.data
TEST_OK: .asciz "OK: 100000 chamadas ecall 30 concluidas.\n"
.text
    li s0,100000
TESTE_LOOP:
    li a7,30
    ecall
    addi s0,s0,-1
    bne s0,zero,TESTE_LOOP
    la a0,TEST_OK
    li a7,4
    ecall
    li a0,0
    li a7,10
    ecall
