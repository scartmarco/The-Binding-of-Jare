.data
.align 2
HUD_CACHE: .word -1,-1
# HP em meios-coracoes: 0..6, sete estados de arte.
HUD_HEARTS: .word display_coracao7,display_coracao6,display_coracao5,display_coracao4,display_coracao3,display_coracao2,display_coracao1
HUD_BOMBS: .word display_bomba1,display_bomba2,display_bomba3,display_bomba4
HUD_KEYS: .word display_chave1,display_chave2
PICKUP_DRAWN: .word 0,0
EXP_TIMER: .word 0
SECRET_PENDING: .word 0    # abre ao final da animacao
EXP_POS: .half 0,0
EXP_LAST_POS: .half -1,-1,-1,-1
EXP_SPRITES: .word explosion1_sprite,explosion2_sprite,explosion3_sprite,explosion4_sprite,explosion5_sprite,explosion6_sprite,explosion7_sprite

.text
# HUD: tres indicadores transparentes no topo; cache por buffer.
# A limpeza ocorre ANTES do desenho dos atores, evitando apagar partes
# de sprites que cruzam a HUD. O desenho final sobrepoe apenas pixels opacos.
HUD_PREPARE:
    la t0,PLAYER_HP
    lw t1,0(t0)
    la t0,BOMB_COUNT
    lw t2,0(t0)
    la t0,HAS_KEY
    lw t3,0(t0)
    slli t4,t2,3
    or t4,t4,t1
    slli t5,t3,5
    or t4,t4,t5
    la t0,HUD_CACHE
    slli t5,s0,2
    add t0,t0,t5
    lw t5,0(t0)
    beq t4,t5,HUD_PREP_END
    li t1,-1
    sw t1,0(t0)
    addi sp,sp,-16
    sw ra,12(sp)
    la a0,display_coracao1
    li a1,8
    li a2,5
    mv a3,s0
    call CLEAR_START
    la a0,display_bomba1
    li a1,76
    li a2,5
    mv a3,s0
    call CLEAR_START
    la a0,display_chave1
    li a1,144
    li a2,0
    mv a3,s0
    call CLEAR_START
    lw ra,12(sp)
    addi sp,sp,16
HUD_PREP_END:
    ret

HUD_DRAW:
    la t0,PLAYER_HP
    lw t1,0(t0)
    la t0,BOMB_COUNT
    lw t2,0(t0)
    la t0,HAS_KEY
    lw t3,0(t0)
    slli t4,t2,3
    or t4,t4,t1
    slli t5,t3,5
    or t4,t4,t5
    la t0,HUD_CACHE
    slli t5,s0,2
    add t0,t0,t5
    lw t5,0(t0)
    beq t4,t5,HUD_DONE
    sw t4,0(t0)
    addi sp,sp,-16
    sw ra,12(sp)
    sw t2,8(sp)
    sw t3,4(sp)
    slli t1,t1,2
    la t0,HUD_HEARTS
    add t0,t0,t1
    lw a0,0(t0)
    li a1,8
    li a2,5
    call HUD_BLIT
    lw t2,8(sp)
    slli t2,t2,2
    la t0,HUD_BOMBS
    add t0,t0,t2
    lw a0,0(t0)
    li a1,76
    li a2,5
    call HUD_BLIT
    lw t3,4(sp)
    slli t3,t3,2
    la t0,HUD_KEYS
    add t0,t0,t3
    lw a0,0(t0)
    li a1,144
    li a2,0
    call HUD_BLIT
    lw ra,12(sp)
    addi sp,sp,16
HUD_DONE:
    ret

# Usa comandos rapidos transparentes sem invalidar o proprio cache.
HUD_BLIT:
    mv a3,s0
    j PRINT_FIND_START

# Presente fixo da sala 2; apagamento apenas quando coletado neste buffer.
ERASE_PICKUP:
    la t0,CURRENT_ROOM
    lw t0,0(t0)
    li t1,2
    bne t0,t1,EPICK_END
    la t0,PICKUP_VISIBLE
    lw t0,0(t0)
    bne t0,zero,EPICK_END
    la t0,PICKUP_DRAWN
    slli t1,s0,2
    add t0,t0,t1
    lw t1,0(t0)
    beq t1,zero,EPICK_END
    sw zero,0(t0)
    la a0,bomba_sprite
    li a1,141
    li a2,49
    mv a3,s0
    j CLEAR
EPICK_END:
    ret
DRAW_PICKUP:
    la t0,CURRENT_ROOM
    lw t0,0(t0)
    li t1,2
    bne t0,t1,DPICK_END
    la t0,PICKUP_VISIBLE
    lw t0,0(t0)
    beq t0,zero,DPICK_END
    la t0,PICKUP_DRAWN
    slli t1,s0,2
    add t0,t0,t1
    li t1,1
    sw t1,0(t0)
    la a0,bomba_sprite
    li a1,141
    li a2,49
    mv a3,s0
    j PRINT
DPICK_END:
    ret

# Bombas plantadas: sprite 12x12, posicao e sala originais.
ERASE_BOMB:
    la t0,BOMB_LAST_POS
    slli t1,s0,2
    add t0,t0,t1
    lh a1,0(t0)
    blt a1,zero,EB_END
    lh a2,2(t0)
    li t1,-1
    sw t1,0(t0)
    la a0,bomba_sprite
    mv a3,s0
    j CLEAR
EB_END:
    ret
DRAW_BOMB:
    la t0,BOMB_ACTIVE
    lw t0,0(t0)
    beq t0,zero,DB_END
    la t0,BOMB_ROOM
    lw t0,0(t0)
    la t1,CURRENT_ROOM
    lw t1,0(t1)
    bne t0,t1,DB_END
    la t0,BOMB_POS
    lw t1,0(t0)
    lh a1,0(t0)
    lh a2,2(t0)
    la t0,BOMB_LAST_POS
    slli t2,s0,2
    add t0,t0,t2
    sw t1,0(t0)
    la a0,bomba_sprite
    mv a3,s0
    j PRINT
DB_END:
    ret

# A detonacao inicia uma animacao e aplica dano uma unica vez.
START_EXPLOSION:
    addi sp,sp,-16
    sw ra,12(sp)
    la t0,EXP_TIMER
    li t1,EXPLOSION_TICKS
    sw t1,0(t0)
    la t0,BOMB_POS
    lh a1,0(t0)
    lh a2,2(t0)
    addi a1,a1,-18         # centra 48x48 sobre bomba 12x12
    addi a2,a2,-18
    bge a1,zero,EXP_X_MAX
    li a1,0
EXP_X_MAX:
    li t0,272
    ble a1,t0,EXP_Y_MIN
    mv a1,t0
EXP_Y_MIN:
    bge a2,zero,EXP_Y_MAX
    li a2,0
EXP_Y_MAX:
    li t0,192
    ble a2,t0,EXP_SAVE
    mv a2,t0
EXP_SAVE:
    la t0,EXP_POS
    sh a1,0(t0)
    sh a2,2(t0)
    addi a3,a1,48
    addi a4,a2,48

    # Destruir inimigos cujo corpo intersecta a caixa da explosao.
    # Usa sala onde a bomba foi plantada, inclusive se jogador saiu.
    la t0,BOMB_ROOM
    lw t0,0(t0)
    addi t0,t0,-1
    slli t0,t0,7
    la t1,ROOM_ENEMIES
    add t0,t0,t1
    li t1,4
EXP_HIT_LOOP:
    lw t2,4(t0)
    beq t2,zero,EXP_HIT_NEXT
    lw t2,8(t0)
    li t3,3
    bne t2,t3,EXP_NORMAL_HIT
    # Boss recebe somente meio coracao, nao morte instantanea.
    lh t2,0(t0)
    addi t2,t2,BOSS_HX
    addi t3,t2,BOSS_HW
    bge t2,a3,EXP_HIT_NEXT
    bge a1,t3,EXP_HIT_NEXT
    lh t2,2(t0)
    addi t2,t2,BOSS_HY
    addi t3,t2,BOSS_HH
    bge t2,a4,EXP_HIT_NEXT
    bge a2,t3,EXP_HIT_NEXT
    mv a0,t0
    call BOSS_DAMAGE          # preserva a caixa da explosao e o loop
    j EXP_HIT_NEXT
EXP_NORMAL_HIT:
    lh t2,0(t0)
    addi t2,t2,EH_X
    addi t3,t2,EH_W
    bge t2,a3,EXP_HIT_NEXT
    bge a1,t3,EXP_HIT_NEXT
    lh t2,2(t0)
    addi t2,t2,EH_Y
    addi t3,t2,EH_H
    bge t2,a4,EXP_HIT_NEXT
    bge a2,t3,EXP_HIT_NEXT
    sw zero,4(t0)
EXP_HIT_NEXT:
    addi t0,t0,32
    addi t1,t1,-1
    bne t1,zero,EXP_HIT_LOOP

    # Jogador recebe 1 HP (meio-coracao) de dano se estiver na mesma sala e na area.
    la t0,BOMB_ROOM
    lw t0,0(t0)
    la t1,CURRENT_ROOM
    lw t1,0(t1)
    bne t0,t1,EXP_DAMAGE_END
    la t0,CHAR_POS
    lh t2,0(t0)
    addi t2,t2,HB_X
    addi t3,t2,24
    bge t2,a3,EXP_DAMAGE_END
    bge a1,t3,EXP_DAMAGE_END
    lh t2,2(t0)
    addi t2,t2,HB_Y
    addi t3,t2,16
    bge t2,a4,EXP_DAMAGE_END
    bge a2,t3,EXP_DAMAGE_END
    call E2_PLAYER_DAMAGE
EXP_DAMAGE_END:
    lw ra,12(sp)
    addi sp,sp,16
    ret

ERASE_EXPLOSION:
    la t0,EXP_LAST_POS
    slli t1,s0,2
    add t0,t0,t1
    lh a1,0(t0)
    blt a1,zero,EXE_END
    lh a2,2(t0)
    li t1,-1
    sw t1,0(t0)
    la a0,explosion1_sprite
    mv a3,s0
    j CLEAR
EXE_END:
    ret

DRAW_EXPLOSION:
    la t0,EXP_TIMER
    lw t1,0(t0)
    beq t1,zero,EXD_END
    la t0,BOMB_ROOM
    lw t0,0(t0)
    la t2,CURRENT_ROOM
    lw t2,0(t2)
    bne t0,t2,EXD_END
    li t0,EXPLOSION_TICKS
    sub t0,t0,t1
    li t1,3
    div t0,t0,t1
    li t1,6
    beq t0,t1,EXD_END      # setimo frame totalmente transparente
    slli t0,t0,2
    la t1,EXP_SPRITES
    add t1,t1,t0
    lw a0,0(t1)
    la t0,EXP_POS
    lw t1,0(t0)
    lh a1,0(t0)
    lh a2,2(t0)
    la t0,EXP_LAST_POS
    slli t2,s0,2
    add t0,t0,t2
    sw t1,0(t0)
    mv a3,s0
    j PRINT
EXD_END:
    ret
