# Registros persistentes por sala: 4 slots de 32 bytes.
# 0: x/y (half), 4: HP, 8: tipo (1 perseguidor, 2 atirador, 3 boss),
# 12: cooldown do tiro, 16/20: ultima posicao nos frames 0/1.
# 24/28: dx/dy da aresta atual da rota. HP=0 significa inativo/morto.
.data
.align 2
ROOM_ENEMIES:
# Sala 1 (spawn): sem inimigos.
    .half 0,0
    .word 0,0,0,-1,-1,0,0
    .half 0,0
    .word 0,0,0,-1,-1,0,0
    .half 0,0
    .word 0,0,0,-1,-1,0,0
    .half 0,0
    .word 0,0,0,-1,-1,0,0
# Sala 2
    .half 240,28
    .word 3,1,0,-1,-1,0,0
    .half 16,156
    .word 3,1,0,-1,-1,0,0
    .half 256,140     # atirador afastado da coluna de pedras
    .word 3,2,48,-1,-1,0,0
    .half 0,0
    .word 0,0,0,-1,-1,0,0
# Sala 3
    .half 16,28
    .word 3,1,0,-1,-1,0,0
    .half 272,156
    .word 3,1,0,-1,-1,0,0
    .half 272,28
    .word 3,2,48,-1,-1,0,0
    .half 16,156
    .word 3,2,53,-1,-1,0,0
# Sala 4
    .half 0,0
    .word 0,0,0,-1,-1,0,0
    .half 0,0
    .word 0,0,0,-1,-1,0,0
    .half 0,0
    .word 0,0,0,-1,-1,0,0
    .half 0,0
    .word 0,0,0,-1,-1,0,0
# Sala 5
BOSS_POS: .half 208,72
BOSS_HP: .word 12,3,0,-1,-1,0,0
    .half 0,0
    .word 0,0,0,-1,-1,0,0
    .half 0,0
    .word 0,0,0,-1,-1,0,0
    .half 0,0
    .word 0,0,0,-1,-1,0,0

# 4 coordenadas de pedra por sala (32x32); -1 = slot vazio.
ROOM_ROCKS:
# Sala 1
    .half 80,72
    .half 208,136
    .half -1,-1
    .half -1,-1
# Sala 2
    .half 80,40
    .half 80,72
    .half 208,136
    .half 208,168
# Sala 3
    .half 112,72
    .half 240,72
    .half 48,136
    .half 176,136
# Sala 4
    .half -1,-1
    .half -1,-1
    .half -1,-1
    .half -1,-1
# Sala 5
    .half -1,-1
    .half -1,-1
    .half -1,-1
    .half -1,-1

ROOM_ENEMY_HP_MSG: .asciz "Inimigo HP: "
ROOM_ENEMY_DEAD_MSG: .asciz "Inimigo derrotado\n"
ROOM_SHOOTER_HP_MSG: .asciz "Atirador HP: "
ROOM_SHOOTER_DEAD_MSG: .asciz "Atirador derrotado\n"
.text
# Retorna em a0 o primeiro dos quatro registros da sala atual.
ROOM_ENEMY_BASE:
    la t0,CURRENT_ROOM
    lw t0,0(t0)
    addi t0,t0,-1
    slli t0,t0,7
    la a0,ROOM_ENEMIES
    add a0,a0,t0
    ret

# Colisao AABB dos pes (24x16) contra blocos de pedra de 32x32.
# a1/a2 = posicao candidata do sprite; a0 = 1 se bloqueado.
# Preserva t5, usado por MOVE para o passo diagonal.
ROCK_BLOCKED:
    addi a1,a1,HB_X
    addi a2,a2,HB_Y
    addi a3,a1,24
    addi a4,a2,16
# Entrada comum para uma caixa arbitraria: a1/a2 esquerda/topo, a3/a4 direita/base.
ROCK_BOX_BLOCKED:
    la t0,CURRENT_ROOM
    lw t0,0(t0)
    addi t0,t0,-1
    slli t0,t0,4
    la t1,ROOM_ROCKS
    add t0,t0,t1
    li t1,4
RB_LOOP:
    lh t2,0(t0)
    blt t2,zero,RB_NEXT
    addi t3,t2,32
    bge a1,t3,RB_NEXT
    bge t2,a3,RB_NEXT
    lh t2,2(t0)
    addi t3,t2,32
    bge a2,t3,RB_NEXT
    bge t2,a4,RB_NEXT
    li a0,1
    ret
RB_NEXT:
    addi t0,t0,4
    addi t1,t1,-1
    bne t1,zero,RB_LOOP
    li a0,0
    ret

# IA: perseguidor aproxima; atirador foge/aproxima conforme
# distancia Manhattan e tem cooldown proprio. Segue rotas pre-calculadas.
MOVE_ROOM_ENEMIES:
    addi sp,sp,-32
    sw ra,28(sp)
    sw s2,24(sp)
    sw s3,20(sp)
    sw s4,16(sp)
    sw s5,12(sp)
    sw s6,8(sp)
    # 3 movimentos a cada 7 passos, fases distribuidas entre inimigos.
    la t0,ENEMY_PHASE
    lw t1,0(t0)
    addi t1,t1,3
    li t2,7
    blt t1,t2,MRE_PHASE_STORE
    addi t1,t1,-7
MRE_PHASE_STORE:
    sw t1,0(t0)
    sw t1,0(sp)             # fase global deste passo
    call ROOM_ENEMY_BASE
    mv s2,a0
    li s3,4
MRE_LOOP:
    lw t0,4(s2)
    beq t0,zero,MRE_NEXT
    lw t0,8(s2)
    li t1,3
    bne t0,t1,MRE_NORMAL
    mv a0,s2
    call BOSS_UPDATE
    j MRE_NEXT
MRE_NORMAL:
    # Offset de fase 0/2/4/6 por slot, sem alterar velocidade individual.
    lw t1,0(sp)
    li t2,4
    sub t2,t2,s3
    slli t2,t2,1
    add t1,t1,t2
    li t2,7
    blt t1,t2,MRE_SLOT_PHASE
    addi t1,t1,-7
MRE_SLOT_PHASE:
    li t2,3
    li t3,0
    bge t1,t2,MRE_SLOT_STORE
    li t3,1
MRE_SLOT_STORE:
    sw t3,4(sp)
    li s4,1
    lw t0,8(s2)
    li t1,2
    bne t0,t1,MRE_ROUTE_GATE
    lw t0,12(s2)
    beq t0,zero,MRE_FIRE
    addi t0,t0,-1
    sw t0,12(s2)
    j MRE_DISTANCE
MRE_FIRE:
    mv a0,s2
    call E2_SPAWN_PROJ
    li t0,E2_FIRE_CD
    sw t0,12(s2)
MRE_DISTANCE:
    lw t0,4(sp)
    beq t0,zero,MRE_NEXT
    la t0,CHAR_POS
    lh t1,0(t0)
    lh t2,0(s2)
    sub t1,t1,t2
    bge t1,zero,MRE_ABS_X
    neg t1,t1
MRE_ABS_X:
    lh t2,2(t0)
    lh t3,2(s2)
    sub t2,t2,t3
    bge t2,zero,MRE_ABS_Y
    neg t2,t2
MRE_ABS_Y:
    add t1,t1,t2
    li t2,E2_NEAR
    blt t1,t2,MRE_FLEE
    li t2,E2_FAR
    ble t1,t2,MRE_NEXT
    j MRE_ROUTE
MRE_FLEE:
    li s4,-1
    j MRE_ROUTE
MRE_ROUTE_GATE:
    lw t0,4(sp)
    beq t0,zero,MRE_NEXT
MRE_ROUTE:
    # So escolhe a proxima aresta ao chegar a um no da grade de 8 px.
    # Entre nos, termina a aresta atual (sem oscilacao junto a pedras).
    lh s5,0(s2)
    lh s6,2(s2)
    addi t0,s5,-16
    andi t0,t0,7
    bne t0,zero,MRE_EDGE
    addi t0,s6,-28
    andi t0,t0,7
    bne t0,zero,MRE_EDGE

    # Alvo normal = posicao do jogador; fuga = canto oposto ao jogador.
    la t0,CHAR_POS
    lh a1,0(t0)
    lh a2,2(t0)
    bgt s4,zero,MRE_CLAMP
    li t0,144
    blt a1,t0,MRE_FLEE_RIGHT
    li a1,16
    j MRE_FLEE_Y
MRE_FLEE_RIGHT:
    li a1,272
MRE_FLEE_Y:
    li t0,92
    blt a2,t0,MRE_FLEE_DOWN
    li a2,28
    j MRE_CLAMP
MRE_FLEE_DOWN:
    li a2,156
MRE_CLAMP:
    li t0,16
    bge a1,t0,MRE_CLAMP_X_MAX
    mv a1,t0
MRE_CLAMP_X_MAX:
    li t0,272
    ble a1,t0,MRE_CLAMP_Y_MIN
    mv a1,t0
MRE_CLAMP_Y_MIN:
    li t0,28
    bge a2,t0,MRE_CLAMP_Y_MAX
    mv a2,t0
MRE_CLAMP_Y_MAX:
    li t0,156
    ble a2,t0,MRE_LOOKUP
    mv a2,t0
MRE_LOOKUP:
    # destino = round((y-28)/8)*33 + round((x-16)/8)
    addi a1,a1,-12
    srli a1,a1,3
    addi a2,a2,-24
    srli a2,a2,3
    li t0,33
    mul a2,a2,t0
    add a1,a1,a2
    li t1,561
    mul a1,a1,t1
    # origem = ((y-28)/8)*33 + (x-16)/8
    addi t2,s5,-16
    srli t2,t2,3
    addi t3,s6,-28
    srli t3,t3,3
    mul t3,t3,t0
    add a1,a1,t2
    add a1,a1,t3
    la t0,CURRENT_ROOM
    lw t0,0(t0)
    addi t0,t0,-1
    slli t0,t0,2
    la t1,ROOM_NAV_PTRS
    add t0,t0,t1
    lw t0,0(t0)
    beq t0,zero,MRE_NEXT
    add t0,t0,a1
    lbu t0,0(t0)
    la t1,NAV_DX
    add t1,t1,t0
    lb t1,0(t1)
    sw t1,24(s2)
    la t1,NAV_DY
    add t1,t1,t0
    lb t1,0(t1)
    sw t1,28(s2)
MRE_EDGE:
    lw t0,24(s2)
    lw t1,28(s2)
    or t2,t0,t1
    beq t2,zero,MRE_NEXT
    add s5,s5,t0
    add s6,s6,t1
    # A grade valida cada pixel intermediario de cada aresta.
    # Teste adicional mantem as colisoes se o mapa for alterado.
    mv a1,s5
    mv a2,s6
    call BLOQUEADO
    bne a0,zero,MRE_NEXT
    sh s5,0(s2)
    sh s6,2(s2)
MRE_NEXT:
    addi s2,s2,32
    addi s3,s3,-1
    bne s3,zero,MRE_LOOP
    lw s6,8(sp)
    lw s5,12(sp)
    lw s4,16(sp)
    lw s3,20(sp)
    lw s2,24(sp)
    lw ra,28(sp)
    addi sp,sp,32
    ret

# a1/a2/a3/a4 = esquerda/topo/direita/base da caixa.
# a5 = filtro de tipo (0 todos, 1 perseguidores).
# a0 = ponteiro do primeiro inimigo vivo atingido, ou 0.
FIND_HIT_ENEMY:
    la t0,CURRENT_ROOM
    lw t0,0(t0)
    addi t0,t0,-1
    slli t0,t0,7
    la t1,ROOM_ENEMIES
    add t0,t0,t1
    li t1,4
FHE_LOOP:
    lw t2,4(t0)
    beq t2,zero,FHE_NEXT
    lw t2,8(t0)
    li t3,3
    beq t2,t3,FHE_BOSS
    beq a5,zero,FHE_BOX
    bne t2,a5,FHE_NEXT
    j FHE_BOX
FHE_BOSS:
    beq a5,zero,FHE_BOSS_BOX
    li t3,1
    bne a5,t3,FHE_NEXT
    la t3,BOSS_INVULN
    lw t3,0(t3)
    andi t3,t3,4
    bne t3,zero,FHE_NEXT     # nao recebe contato de sprite invisivel
    # Contato nos pes/tronco inferior, nao na cabeca.
    lh t2,0(t0)
    addi t2,t2,14
    addi t3,t2,36
    bge a1,t3,FHE_NEXT
    bge t2,a3,FHE_NEXT
    lh t2,2(t0)
    addi t2,t2,52
    addi t3,t2,28
    bge a2,t3,FHE_NEXT
    bge t2,a4,FHE_NEXT
    mv a0,t0
    ret
FHE_BOSS_BOX:
    lh t2,0(t0)
    addi t2,t2,BOSS_HX
    addi t3,t2,BOSS_HW
    bge a1,t3,FHE_NEXT
    bge t2,a3,FHE_NEXT
    lh t2,2(t0)
    addi t2,t2,BOSS_HY
    addi t3,t2,BOSS_HH
    bge a2,t3,FHE_NEXT
    bge t2,a4,FHE_NEXT
    mv a0,t0
    ret
FHE_BOX:
    lh t2,0(t0)
    addi t2,t2,EH_X
    addi t3,t2,EH_W
    bge a1,t3,FHE_NEXT
    bge t2,a3,FHE_NEXT
    lh t2,2(t0)
    addi t2,t2,EH_Y
    addi t3,t2,EH_H
    bge a2,t3,FHE_NEXT
    bge t2,a4,FHE_NEXT
    mv a0,t0
    ret
FHE_NEXT:
    addi t0,t0,32
    addi t1,t1,-1
    bne t1,zero,FHE_LOOP
    li a0,0
    ret

# Aplica 1 de dano apenas ao primeiro inimigo atingido.
# HP zero desativa IA, contato, tiros novos e desenho.
HIT_ROOM_ENEMY:
    addi a1,a1,PH_X
    addi a2,a2,PH_Y
    addi a3,a1,PH_W
    addi a4,a2,PH_H
    li a5,0
    addi sp,sp,-16
    sw ra,12(sp)
    call FIND_HIT_ENEMY
    beq a0,zero,HRE_END
    lw t0,8(a0)
    li t1,3
    bne t0,t1,HRE_NORMAL
    call BOSS_DAMAGE
    j HRE_END
HRE_NORMAL:
    lw t0,4(a0)
    addi t0,t0,-1
    sw t0,4(a0)
    li a0,1                 # HUD e sprites ja refletem HP/morte
HRE_END:
    lw ra,12(sp)
    addi sp,sp,16
    ret

# Apaga os sprites deste buffer, inclusive os que morreram neste quadro.
ERASE_ROOM_ENEMIES:
    addi sp,sp,-16
    sw ra,12(sp)
    sw s2,8(sp)
    sw s3,4(sp)
    call ROOM_ENEMY_BASE
    mv s2,a0
    li s3,4
ERE_LOOP:
    slli t0,s0,2
    add t0,s2,t0
    lh a1,16(t0)
    blt a1,zero,ERE_NEXT
    lh a2,18(t0)
    la a0,inimigo
    lw t0,8(s2)
    li t1,2
    bne t0,t1,ERE_SPRITE_OK
    la a0,inimigo_2
ERE_SPRITE_OK:
    mv a3,s0
    call CLEAR_SPRITE
    slli t0,s0,2
    add t0,s2,t0
    li t1,-1
    sw t1,16(t0)
ERE_NEXT:
    addi s2,s2,32
    addi s3,s3,-1
    bne s3,zero,ERE_LOOP
    lw s3,4(sp)
    lw s2,8(sp)
    lw ra,12(sp)
    addi sp,sp,16
    ret

# Ordenacao por Y via insercao. ID 0 = jogador, outros = ponteiro.
# Sentinel -1 se houver menos de cinco itens.
BUILD_DRAW_ORDER:
    la t0,DRAW_ORDER
    sw zero,0(t0)
    li t1,-1
    sw t1,4(t0)
    sw t1,8(t0)
    sw t1,12(t0)
    sw t1,16(t0)
    la t1,CURRENT_ROOM
    lw t1,0(t1)
    addi t1,t1,-1
    slli t1,t1,7
    la t2,ROOM_ENEMIES
    add t1,t1,t2
    li t2,4
    li t3,1
    la a4,BOSS_DEATH_VISUAL
    lw a4,0(a4)
BDO_LOOP:
    lw t4,4(t1)
    bne t4,zero,BDO_ALIVE
    # Mantem somente o boss derrotado durante o efeito visual de vitoria.
    beq a4,zero,BDO_NEXT
    lw a0,8(t1)
    li a1,3
    bne a0,a1,BDO_NEXT
BDO_ALIVE:
    lh t4,2(t1)
    lw a0,8(t1)
    li a1,3
    bne a0,a1,BDO_Y_READY
    addi t4,t4,44
BDO_Y_READY:
    mv t5,t3
BDO_INSERT:
    beq t5,zero,BDO_STORE
    slli t6,t5,2
    add t6,t0,t6
    lw a0,-4(t6)
    bne a0,zero,BDO_ENEMY_Y
    la a1,CHAR_POS
    lh a1,2(a1)
    j BDO_COMPARE
BDO_ENEMY_Y:
    lh a1,2(a0)
    lw a2,8(a0)
    li a3,3
    bne a2,a3,BDO_COMPARE
    addi a1,a1,44
BDO_COMPARE:
    bge t4,a1,BDO_STORE
    sw a0,0(t6)
    addi t5,t5,-1
    j BDO_INSERT
BDO_STORE:
    slli t6,t5,2
    add t6,t0,t6
    sw t1,0(t6)
    addi t3,t3,1
BDO_NEXT:
    addi t1,t1,32
    addi t2,t2,-1
    bne t2,zero,BDO_LOOP
    ret

# Troca de sala: nao transfere tiros, nem posicoes antigas dos buffers.
# Posicao, HP e cooldown dos inimigos permanecem na sala de origem.
RESET_ROOM_DRAW_STATE:
    addi sp,sp,-16
    sw ra,12(sp)
    call ROOM_ENEMY_BASE
    li t0,4
    li t1,-1
RRDS_ENEMY:
    sw t1,16(a0)
    sw t1,20(a0)
    addi a0,a0,32
    addi t0,t0,-1
    bne t0,zero,RRDS_ENEMY
    la t0,PROJS
    li t2,MAX_PROJ
RRDS_PLAYER_PROJ:
    sb zero,6(t0)
    sw t1,8(t0)
    sw t1,12(t0)
    addi t0,t0,PROJ_SIZE
    addi t2,t2,-1
    bne t2,zero,RRDS_PLAYER_PROJ
    la t0,E2_PROJS
    li t2,E2_PROJ_MAX
RRDS_ENEMY_PROJ:
    sb zero,6(t0)
    sw t1,8(t0)
    sw t1,12(t0)
    addi t0,t0,E2_PROJ_SIZE
    addi t2,t2,-1
    bne t2,zero,RRDS_ENEMY_PROJ
    la t0,BOMB_LAST_POS
    sw t1,0(t0)
    sw t1,4(t0)
    la t0,EXP_LAST_POS
    sw t1,0(t0)
    sw t1,4(t0)
    la t0,PICKUP_DRAWN
    sw zero,0(t0)
    sw zero,4(t0)
    lw ra,12(sp)
    addi sp,sp,16
    ret
