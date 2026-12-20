# Boss: 3 padroes de combate, transicao unica ao perder metade da vida.
.data
.align 2
BOSS_MODE: .word 0             # 0 pressao, 1 esquiva/rajada, 2 investida
BOSS_PHASE_LEFT: .word 96
BOSS_SHOT_LEFT: .word 0
BOSS_INVULN: .word 0
BOSS_ENRAGED: .word 0
BOSS_CHARGE_DX: .word 0
BOSS_CHARGE_DY: .word 0
# Direcoes adjacentes ao tiro central; indice (dx+1)*3+(dy+1).
BOSS_FAN_DIRS:
.byte 0,-1,-1,0, -1,-1,-1,1, -1,0,0,1
.byte 1,-1,-1,-1, 0,-1,0,1, -1,1,1,1
.byte 1,0,0,-1, 1,1,1,-1, 0,1,1,0

.text
# a0 = registro. Dano de meio coracao. Preserva t0/t1 e a1..a4
# para poder ser chamado da explosao sem destruir a sua caixa.
# Retorna 1, inclusive quando o tiro foi absorvido pela invulnerabilidade.
BOSS_DAMAGE:
    la t2,BOSS_INVULN
    lw t3,0(t2)
    bne t3,zero,BOSS_DAMAGE_DONE
    lw t3,4(a0)
    beq t3,zero,BOSS_DAMAGE_DONE
    addi t3,t3,-1
    sw t3,4(a0)
    li t4,6
    bne t3,t4,BOSS_DAMAGE_DONE
    la t3,BOSS_ENRAGED
    lw t4,0(t3)
    bne t4,zero,BOSS_DAMAGE_DONE
    li t4,1
    sw t4,0(t3)
    li t4,BOSS_INVULN_TICKS
    sw t4,0(t2)
    la t3,BOSS_MODE
    sw zero,0(t3)
    la t3,BOSS_PHASE_LEFT
    li t4,BOSS_PHASE_TICKS
    sw t4,0(t3)
    la t3,BOSS_SHOT_LEFT
    sw zero,0(t3)
BOSS_DAMAGE_DONE:
    li a0,1
    ret

# Chamado de MOVE_ROOM_ENEMIES apenas enquanto vivo na sala final.
BOSS_UPDATE:
    la t0,BOSS_INVULN
    lw t1,0(t0)
    beq t1,zero,BOSS_ACTIVE
    addi t1,t1,-1
    sw t1,0(t0)
    # Invulnerabilidade nao interrompe a luta.
BOSS_ACTIVE:
    addi sp,sp,-32
    sw ra,28(sp)
    sw s1,24(sp)
    sw s2,20(sp)
    sw s3,16(sp)
    sw s4,12(sp)
    sw s5,8(sp)
    sw s6,4(sp)
    mv s1,a0                 # registro (preserva estado do loop de inimigos)
    la t0,BOSS_MODE
    lw s2,0(t0)
    la t1,BOSS_PHASE_LEFT
    lw t2,0(t1)
    bne t2,zero,BOSS_PHASE_TICK
    addi s2,s2,1
    li t2,3
    blt s2,t2,BOSS_MODE_STORE
    li s2,0
BOSS_MODE_STORE:
    sw s2,0(t0)
    li t2,96
    beq s2,zero,BOSS_PHASE_TICK
    li t2,80
    li t3,1
    beq s2,t3,BOSS_PHASE_TICK
    li t2,48
BOSS_PHASE_TICK:
    addi t2,t2,-1
    sw t2,0(t1)
    mv s6,t2
    la t0,BOSS_ENRAGED
    lw s3,0(t0)
    # Diferenca entre centro/base dos personagens, com alvo dentro da arena.
    la t0,CHAR_POS
    lh t1,0(t0)
    addi t1,t1,-16
    lh t2,2(t0)
    addi t2,t2,-44
    lh s4,0(s1)
    lh s5,2(s1)
    sub t1,t1,s4
    sub t2,t2,s5
    # t3/t4 = direcoes de aproximacao, t5/t6 = distancias absolutas.
    li t3,0
    mv t5,t1
    beq t1,zero,BOSS_DY
    li t3,1
    bgt t1,zero,BOSS_DY
    li t3,-1
    neg t5,t1
BOSS_DY:
    li t4,0
    mv t6,t2
    beq t2,zero,BOSS_PATTERN
    li t4,1
    bgt t2,zero,BOSS_PATTERN
    li t4,-1
    neg t6,t2
BOSS_PATTERN:
    li a3,1
    beq s3,zero,BOSS_SPEED_READY
    andi t0,s6,1
    add a3,a3,t0           # enfurecido: 1/2 px, jogador ainda consegue fugir
BOSS_SPEED_READY:
    li t0,2
    beq s2,t0,BOSS_CHARGE
    # Ambos os modos de pressao guardam uma distancia minima.
    # Rajada recua ainda mais longe; nao gruda no jogador.
    add t0,t5,t6
    li t1,68
    beq s2,zero,BOSS_RANGE_READY
    li t1,96
BOSS_RANGE_READY:
    bgt t0,t1,BOSS_MOVE
    li t1,48
    beq s2,zero,BOSS_NEAR_READY
    li t1,60
BOSS_NEAR_READY:
    blt t0,t1,BOSS_RETREAT
    mv t0,t3
    neg t3,t4
    mv t4,t0
    andi t0,s6,32
    bne t0,zero,BOSS_MOVE
BOSS_RETREAT:
    or t0,t3,t4
    bne t0,zero,BOSS_RETREAT_AWAY
    # Sobreposicao exata: escolhe um lado livre em vez de ficar parado.
    li t3,-1
    li t0,128
    blt s4,t0,BOSS_RETREAT_AWAY
    li t3,1
BOSS_RETREAT_AWAY:
    neg t3,t3
    neg t4,t4
    j BOSS_MOVE
BOSS_CHARGE:
    # 10 ticks de preparacao: trava a direcao no ultimo.
    li t0,38
    bgt s6,t0,BOSS_FIRE_CHECK
    bne s6,t0,BOSS_CHARGE_RUN
    la t0,BOSS_CHARGE_DX
    sw t3,0(t0)
    la t0,BOSS_CHARGE_DY
    sw t4,0(t0)
    j BOSS_FIRE_CHECK
BOSS_CHARGE_RUN:
    # Investida curta (18 ticks), sem perseguicao teleguiada.
    li t0,20
    blt s6,t0,BOSS_CHARGE_RECOVER
    la t0,BOSS_CHARGE_DX
    lw t3,0(t0)
    la t0,BOSS_CHARGE_DY
    lw t4,0(t0)
    li a3,2
    add a3,a3,s3
    j BOSS_MOVE
BOSS_CHARGE_RECOVER:
    # Recupera recuando se estiver perto, abrindo espaco de esquiva.
    li a3,1
    add t0,t5,t6
    li t1,76
    blt t0,t1,BOSS_RETREAT
    j BOSS_FIRE_CHECK
BOSS_MOVE:
    mul t3,t3,a3
    mul t4,t4,a3
    add s4,s4,t3
    add s5,s5,t4
    li t0,44
    bge s4,t0,BOSS_X_MAX
    mv s4,t0
BOSS_X_MAX:
    li t0,212
    ble s4,t0,BOSS_Y_MIN
    mv s4,t0
BOSS_Y_MIN:
    li t0,48
    bge s5,t0,BOSS_Y_MAX
    mv s5,t0
BOSS_Y_MAX:
    li t0,96
    ble s5,t0,BOSS_POS_SAVE
    mv s5,t0
BOSS_POS_SAVE:
    sh s4,0(s1)
    sh s5,2(s1)
BOSS_FIRE_CHECK:
    la t0,BOSS_SHOT_LEFT
    lw t1,0(t0)
    beq t1,zero,BOSS_FIRE_NOW
    addi t1,t1,-1
    sw t1,0(t0)
    bne t1,zero,BOSS_END
BOSS_FIRE_NOW:
    li t1,24                # pressao / investida: 768 ms
    li t2,1
    bne s2,t2,BOSS_CD_ENRAGE
    li t1,36                # rajada de 3: 1,152 s
BOSS_CD_ENRAGE:
    beq s3,zero,BOSS_CD_STORE
    addi t1,t1,-8           # enfurecido: 512 ms ou 896 ms
BOSS_CD_STORE:
    sw t1,0(t0)
    lh a1,0(s1)
    addi a1,a1,26
    lh a2,2(s1)
    addi a2,a2,34
    call E2_SPAWN_AT
    beq a0,zero,BOSS_END
    li t0,1
    bne s2,t0,BOSS_END
    # Tiro central ja criado. Adiciona dois vizinhos angulares.
    lb t1,4(a0)
    lb t2,5(a0)
    addi t1,t1,1
    addi t2,t2,1
    li t3,3
    mul t1,t1,t3
    add t1,t1,t2
    slli t1,t1,2
    la s6,BOSS_FAN_DIRS
    add s6,s6,t1
    lh a1,0(s1)
    addi a1,a1,26
    lh a2,2(s1)
    addi a2,a2,34
    lb a3,0(s6)
    lb a4,1(s6)
    call BOSS_SPAWN_DIR
    lh a1,0(s1)
    addi a1,a1,26
    lh a2,2(s1)
    addi a2,a2,34
    lb a3,2(s6)
    lb a4,3(s6)
    call BOSS_SPAWN_DIR
BOSS_END:
    lw s6,4(sp)
    lw s5,8(sp)
    lw s4,12(sp)
    lw s3,16(sp)
    lw s2,20(sp)
    lw s1,24(sp)
    lw ra,28(sp)
    addi sp,sp,32
    ret

# Snowball with explicit direction, same pool and lifetime as normal shooters.
BOSS_SPAWN_DIR:
    la t0,E2_PROJS
    li t1,E2_PROJ_MAX
BOSS_SLOT_LOOP:
    lbu t2,6(t0)
    beq t2,zero,BOSS_SLOT_FOUND
    addi t0,t0,E2_PROJ_SIZE
    addi t1,t1,-1
    bne t1,zero,BOSS_SLOT_LOOP
    ret
BOSS_SLOT_FOUND:
    sh a1,0(t0)
    sh a2,2(t0)
    sb a3,4(t0)
    sb a4,5(t0)
    li t2,1
    sb t2,6(t0)
    li t2,E2_PROJ_LIFE
    sb t2,7(t0)
    ret
