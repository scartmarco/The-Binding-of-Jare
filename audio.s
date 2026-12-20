.data
.align 2
# Controle da musica de fundo (nao-bloqueante) - Valsa Natalina Original (3/4)
MUSICA_IDX:     .word 0         # Passo atual
MUSICA_PROX_T:  .word 0         # Horario (ms) do proximo passo
MUSICA_TAM:     .word 48        # 16 compassos x 3 tempos = 48 passos

# Formato de cada linha (16 bytes):
# .word nota_melodia, nota_baixo, duracao_passo_ms, duracao_baixo_ms
MUSICA_NOTAS:
    # --- Frase A: Caixinha de musica invernal (Am -> G -> F -> E7) ---
    # Compasso 1 (Am)
    .word 76, 45, 210, 630
    .word 81,  0, 210,   0
    .word 84,  0, 210,   0
    # Compasso 2 (G)
    .word 83, 55, 210, 630
    .word 79,  0, 210,   0
    .word 76,  0, 210,   0
    # Compasso 3 (F)
    .word 77, 53, 210, 630
    .word 81,  0, 210,   0
    .word 79,  0, 210,   0
    # Compasso 4 (E7)
    .word 76, 52, 210, 630
    .word 80,  0, 210,   0
    .word 83,  0, 210,   0

    # --- Frase A': Subida festiva (Am -> Dm -> E7 -> Am) ---
    # Compasso 5 (Am)
    .word 84, 45, 210, 630
    .word 83,  0, 210,   0
    .word 81,  0, 210,   0
    # Compasso 6 (Dm)
    .word 77, 50, 210, 630
    .word 81,  0, 210,   0
    .word 86,  0, 210,   0
    # Compasso 7 (E7)
    .word 84, 52, 210, 630
    .word 83,  0, 210,   0
    .word 80,  0, 210,   0
    # Compasso 8 (Am)
    .word 81, 45, 210, 630
    .word 76,  0, 210,   0
    .word  0,  0, 210,   0

    # --- Frase B: Abertura alegre de neve (C -> G -> F -> C) ---
    # Compasso 9 (C)
    .word 79, 48, 210, 630
    .word 84,  0, 210,   0
    .word 88,  0, 210,   0
    # Compasso 10 (G)
    .word 86, 55, 210, 630
    .word 83,  0, 210,   0
    .word 79,  0, 210,   0
    # Compasso 11 (F)
    .word 81, 53, 210, 630
    .word 84,  0, 210,   0
    .word 81,  0, 210,   0
    # Compasso 12 (C)
    .word 79, 48, 210, 630
    .word 76,  0, 210,   0
    .word 72,  0, 210,   0

    # --- Frase B': Retorno para a masmorra (Dm -> Am -> E7 -> Am) ---
    # Compasso 13 (Dm)
    .word 74, 50, 210, 630
    .word 77,  0, 210,   0
    .word 81,  0, 210,   0
    # Compasso 14 (Am)
    .word 84, 45, 210, 630
    .word 81,  0, 210,   0
    .word 76,  0, 210,   0
    # Compasso 15 (E7)
    .word 80, 52, 210, 630
    .word 83,  0, 210,   0
    .word 88,  0, 210,   0
    # Compasso 16 (Am)
    .word 81, 45, 210, 630
    .word  0,  0, 210,   0
    .word  0,  0, 210,   0

.text
ATUALIZAR_MUSICA:
    li a7, 30
    ecall                       # a0 = tempo atual (ms)
    la t0, MUSICA_PROX_T
    lw t1, 0(t0)
    beqz t1, TOCAR_NOTA
    sub t2, a0, t1
    bltz t2, MUSICA_RET

TOCAR_NOTA:
    mv t3, a0
    la t0, MUSICA_IDX
    lw t1, 0(t0)
    slli t2, t1, 4              # offset = indice * 16 bytes (4 words)
    la t4, MUSICA_NOTAS
    add t4, t4, t2

    lw t5, 8(t4)                # duracao do passo (ms)
    add t3, t3, t5
    la t2, MUSICA_PROX_T
    sw t3, 0(t2)


# 1) Melodia (caixinha de musica)
    lw a0, 0(t4)
    beqz a0, AVANCA_IDX
    mv a1, t5
    li a2, 10                   # 10 = Music Box
    li a3, 45
    li a7, 31
    ecall



AVANCA_IDX:
    addi t1, t1, 1
    la t2, MUSICA_TAM
    lw t2, 0(t2)
    blt t1, t2, SALVA_IDX
    li t1, 0
SALVA_IDX:
    sw t1, 0(t0)
MUSICA_RET:
    ret

# ---------------------------------------------------------
# Efeitos sonoros (todos nao-bloqueantes via ecall 31)
# ---------------------------------------------------------
SFX_TIRO:
    li a0, 68                   # tom medio-agudo bem audivel
    li a1, 180                  # 180 ms (nao corta no synth do RARS)
    li a2, 118                  # Synth Drum (som seco e forte de tiro)
    li a3, 127                  # volume maximo
    li a7, 31
    ecall
    ret

SFX_DANO:
    li a0, 55                   # tom medio-grave bem audivel em notebook
    li a1, 300
    li a2, 30                   # Distortion Guitar (ou teste 127 = Gunshot)
    li a3, 127
    li a7, 31
    ecall
    ret

SFX_BOMBA:
    li a0, 36                   # bem grave
    li a1, 450
    li a2, 127                  # Gunshot / explosao
    li a3, 127
    li a7, 31
    ecall
    ret

# ---------------------------------------------------------
# Som de derrota (bloqueante, para usar na tela de Game Over)
# ---------------------------------------------------------
SFX_GAMEOVER:
    li a0, 50
    li a1, 350
    li a2, 19                   # Church Organ
    li a3, 110
    li a7, 33
    ecall
    li a0, 45
    li a1, 700
    li a7, 33
    ecall
    ret