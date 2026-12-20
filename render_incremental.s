# Compositor incremental: 24 slots estaveis, ordem de desenho original.
# Registro de 16 bytes: sprite, posicao x/y (half), mascara X (tiles 16px),
# Y inicial/final em tiles (half). Cada buffer guarda seu proprio estado.
.data
.align 2
SCENE_NOW: .space 384
SCENE_OLD0: .space 384
SCENE_OLD1: .space 384
SCENE_TILES: .space 60
SCENE_STATE_END:

.text
# a0=sprite, a1=x, a2=y, a3=registro. Tiles de 16px, alinhados a palavras.
SCENE_PUT:
    sw a0,0(a3)
    sh a1,4(a3)
    sh a2,6(a3)
    lw t0,0(a0)
    add t0,t0,a1
    addi t0,t0,-1
    srli t0,t0,4
    srli t1,a1,4
    sub t0,t0,t1
    addi t0,t0,1
    li t2,1
    sll t2,t2,t0
    addi t2,t2,-1
    sll t2,t2,t1
    sw t2,8(a3)
    srli t0,a2,4
    sh t0,12(a3)
    lw t0,4(a0)
    add t0,t0,a2
    addi t0,t0,-1
    srli t0,t0,4
    sh t0,14(a3)
    ret

# Monta a cena sem escrever no bitmap. Slots de projeteis fixos,
# atores ordenados por Y, HUD e explosao nas mesmas camadas da V17.
SCENE_BUILD:
    addi sp,sp,-32
    sw ra,28(sp)
    sw s2,24(sp)
    sw s3,20(sp)
    sw s4,16(sp)
    sw s5,12(sp)
    la s2,SCENE_NOW
    mv t0,s2
    li t1,24
SCB_ZERO:
    sw zero,0(t0)
    addi t0,t0,16
    addi t1,t1,-1
    bne t1,zero,SCB_ZERO
    la t0,CURRENT_ROOM
    lw s5,0(t0)
    li t0,2
    bne s5,t0,SCB_BOMB
    la t0,PICKUP_VISIBLE
    lw t0,0(t0)
    beq t0,zero,SCB_BOMB
    la a0,bomba_sprite
    li a1,141
    li a2,49
    mv a3,s2
    call SCENE_PUT
SCB_BOMB:
    la t0,BOMB_ACTIVE
    lw t0,0(t0)
    beq t0,zero,SCB_PROJ
    la t0,BOMB_ROOM
    lw t0,0(t0)
    bne t0,s5,SCB_PROJ
    la t0,BOMB_POS
    lh a1,0(t0)
    lh a2,2(t0)
    la a0,bomba_sprite
    addi a3,s2,16
    call SCENE_PUT
SCB_PROJ:
    addi s2,s2,32
    la s3,PROJS
    li s4,MAX_PROJ
SCB_PLOOP:
    lbu t0,6(s3)
    beq t0,zero,SCB_PNEXT
    lh a1,0(s3)
    lh a2,2(s3)
    lb t2,4(s3)
    lb t3,5(s3)
    la a0,proj_cima
    blt t3,zero,SCB_PPUT
    la a0,proj_baixo
    bgt t3,zero,SCB_PPUT
    la a0,proj_dir
    bgt t2,zero,SCB_PPUT
    la a0,proj_esq
SCB_PPUT:
    mv a3,s2
    call SCENE_PUT
SCB_PNEXT:
    addi s2,s2,16
    addi s3,s3,PROJ_SIZE
    addi s4,s4,-1
    bne s4,zero,SCB_PLOOP
    la s3,E2_PROJS
    li s4,E2_PROJ_MAX
SCB_ELOOP:
    lbu t0,6(s3)
    beq t0,zero,SCB_ENEXT
    la a0,inimigo_projetil
    lh a1,0(s3)
    lh a2,2(s3)
    mv a3,s2
    call SCENE_PUT
SCB_ENEXT:
    addi s2,s2,16
    addi s3,s3,E2_PROJ_SIZE
    addi s4,s4,-1
    bne s4,zero,SCB_ELOOP
    call BUILD_DRAW_ORDER
    la s3,DRAW_ORDER
    li s4,5
SCB_ACTORS:
    lw t0,0(s3)
    li t1,-1
    beq t0,t1,SCB_ANEXT
    bne t0,zero,SCB_ENEMY
    call SELECT_PLAYER_SPRITE
    la t0,CHAR_POS
    lh a1,0(t0)
    lh a2,2(t0)
    add a1,a1,a4
    bge a1,zero,SCB_XMIN
    li a1,0
SCB_XMIN:
    lw t2,0(a0)
    li t3,320
    sub t3,t3,t2
    ble a1,t3,SCB_APUT
    mv a1,t3
    j SCB_APUT
SCB_ENEMY:
    lh a1,0(t0)
    lh a2,2(t0)
    lw t0,8(t0)
    li t1,3
    bne t0,t1,SCB_NORMAL_ENEMY
    la t1,BOSS_DEATH_VISUAL
    lw t1,0(t1)
    beq t1,zero,SCB_BOSS_ACTIVE
    li t0,2
    la a0,boss_death_black
    beq t1,t0,SCB_APUT
    la a0,boss_sprite
    j SCB_APUT
SCB_BOSS_ACTIVE:
    la t1,BOSS_INVULN
    lw t1,0(t1)
    andi t1,t1,4
    bne t1,zero,SCB_ANEXT   # pisca com intervalos de 128 ms
    la a0,boss_sprite
    j SCB_APUT
SCB_NORMAL_ENEMY:
    li t1,2
    la a0,inimigo
    bne t0,t1,SCB_APUT
    la a0,inimigo_2
SCB_APUT:
    mv a3,s2
    call SCENE_PUT
SCB_ANEXT:
    addi s2,s2,16
    addi s3,s3,4
    addi s4,s4,-1
    bne s4,zero,SCB_ACTORS
    la t0,EXP_TIMER
    lw t1,0(t0)
    beq t1,zero,SCB_HUD
    la t0,BOMB_ROOM
    lw t0,0(t0)
    bne t0,s5,SCB_HUD
    li t0,EXPLOSION_TICKS
    sub t0,t0,t1
    li t1,3
    div t0,t0,t1
    li t1,6
    beq t0,t1,SCB_HUD
    slli t0,t0,2
    la t1,EXP_SPRITES
    add t1,t1,t0
    lw a0,0(t1)
    la t0,EXP_POS
    lh a1,0(t0)
    lh a2,2(t0)
    mv a3,s2
    call SCENE_PUT
SCB_HUD:
    la t0,PLAYER_HP
    lw t0,0(t0)
    slli t0,t0,2
    la t1,HUD_HEARTS
    add t1,t1,t0
    lw a0,0(t1)
    li a1,8
    li a2,5
    addi a3,s2,16
    call SCENE_PUT
    la t0,BOMB_COUNT
    lw t0,0(t0)
    slli t0,t0,2
    la t1,HUD_BOMBS
    add t1,t1,t0
    lw a0,0(t1)
    li a1,76
    li a2,5
    addi a3,s2,32
    call SCENE_PUT
    la t0,HAS_KEY
    lw t0,0(t0)
    slli t0,t0,2
    la t1,HUD_KEYS
    add t1,t1,t0
    lw a0,0(t1)
    li a1,144
    li a2,0
    addi a3,s2,48
    call SCENE_PUT
    # HUD do boss: slot proprio, so na sala final. Cache por framebuffer.
    li t0,5
    bne s5,t0,SCB_DONE
    la t0,BOSS_HP
    lw t0,0(t0)
    slli t0,t0,2
    la t1,BOSS_HUD_STATES
    add t1,t1,t0
    lw a0,0(t1)
    li a1,104
    li a2,218
    addi a3,s2,64
    call SCENE_PUT
SCB_DONE:
    lw s5,12(sp)
    lw s4,16(sp)
    lw s3,20(sp)
    lw s2,24(sp)
    lw ra,28(sp)
    addi sp,sp,32
    ret

# Inclui a caixa do registro a0 nas regioes sujas. Preserva registradores s.
SCENE_MARK:
    lw t0,0(a0)
    beq t0,zero,SCM_END
    lw t1,8(a0)
    lhu t2,12(a0)
    lhu t3,14(a0)
    slli t2,t2,2
    slli t3,t3,2
    la t4,SCENE_TILES
    add t2,t2,t4
    add t3,t3,t4
SCM_LOOP:
    lw t0,0(t2)
    or t0,t0,t1
    sw t0,0(t2)
    addi t2,t2,4
    ble t2,t3,SCM_LOOP
SCM_END:
    ret

# a0=registro. Retorna 1 se alguma de suas celulas ja estiver suja.
SCENE_TOUCH:
    lw t1,8(a0)
    lhu t2,12(a0)
    lhu t3,14(a0)
    slli t2,t2,2
    slli t3,t3,2
    la t4,SCENE_TILES
    add t2,t2,t4
    add t3,t3,t4
SCT_LOOP:
    lw t0,0(t2)
    and t0,t0,t1
    bne t0,zero,SCT_YES
    addi t2,t2,4
    ble t2,t3,SCT_LOOP
    li a0,0
    ret
SCT_YES:
    li a0,1
    ret

# Compara o buffer de destino com a cena corrente. Apaga somente sprites
# alterados/removidos. Sprites intactos mas tocados por uma regiao suja
# sao redesenhados em ordem; propaga sobreposicoes ate estabilizar.
SCENE_RENDER:
    addi sp,sp,-48
    sw ra,44(sp)
    sw s1,40(sp)
    sw s2,36(sp)
    sw s3,32(sp)
    sw s4,28(sp)
    sw s5,24(sp)
    sw s6,20(sp)
    sw s7,16(sp)
    sw s8,12(sp)
    sw s9,8(sp)
    call SCENE_BUILD
    la s1,SCENE_NOW
    la s2,SCENE_OLD0
    li t0,384
    mul t0,t0,s0
    add s2,s2,t0
    la t0,SCENE_TILES
    li t1,15
SCR_ZERO:
    sw zero,0(t0)
    addi t0,t0,4
    addi t1,t1,-1
    bne t1,zero,SCR_ZERO
    li s4,0                   # mascara de registros alterados
    mv s6,s1
    mv s7,s2
    li s8,1
    li s9,24
SCR_COMPARE:
    lw t0,0(s6)
    lw t1,0(s7)
    bne t0,t1,SCR_CHANGE
    beq t0,zero,SCR_CNEXT
    lw t0,4(s6)
    lw t1,4(s7)
    beq t0,t1,SCR_CNEXT
SCR_CHANGE:
    or s4,s4,s8
    mv a0,s7
    call SCENE_MARK
    mv a0,s6
    call SCENE_MARK
SCR_CNEXT:
    addi s6,s6,16
    addi s7,s7,16
    slli s8,s8,1
    addi s9,s9,-1
    bne s9,zero,SCR_COMPARE
    beq s4,zero,SCR_END
    mv s5,s4                  # mascara de desenho (inclui intactos tocados)
SCR_PROPAGATE:
    li s3,0
    mv s6,s1
    li s8,1
    li s9,24
SCR_PLOOP:
    and t0,s5,s8
    bne t0,zero,SCR_PNEXT
    lw t0,0(s6)
    beq t0,zero,SCR_PNEXT
    mv a0,s6
    call SCENE_TOUCH
    beq a0,zero,SCR_PNEXT
    or s5,s5,s8
    mv a0,s6
    call SCENE_MARK
    li s3,1
SCR_PNEXT:
    addi s6,s6,16
    slli s8,s8,1
    addi s9,s9,-1
    bne s9,zero,SCR_PLOOP
    bne s3,zero,SCR_PROPAGATE
    mv s7,s2
    mv s8,s4
SCR_ERASE:
    andi t0,s8,1
    beq t0,zero,SCR_ENEXT
    lw a0,0(s7)
    beq a0,zero,SCR_ENEXT
    lh a1,4(s7)
    lh a2,6(s7)
    mv a3,s0
    call CS_FIND_START       # HUD e mais uma camada no compositor
SCR_ENEXT:
    addi s7,s7,16
    srli s8,s8,1
    bne s8,zero,SCR_ERASE
    mv s6,s1
    mv s7,s2
    li s8,1
    mv s9,s5
SCR_DRAW:
    andi t0,s9,1
    beq t0,zero,SCR_DNEXT
    lw a0,0(s6)
    beq a0,zero,SCR_SAVE
    lh a1,4(s6)
    lh a2,6(s6)
    mv a3,s0
    call PRINT_FIND_START
SCR_SAVE:
    # Copia apenas registros alterados; intactos ja estao atualizados.
    and t0,s4,s8
    beq t0,zero,SCR_DNEXT
    lw t0,0(s6)
    lw t1,4(s6)
    lw t2,8(s6)
    lw t3,12(s6)
    sw t0,0(s7)
    sw t1,4(s7)
    sw t2,8(s7)
    sw t3,12(s7)
SCR_DNEXT:
    addi s6,s6,16
    addi s7,s7,16
    slli s8,s8,1
    srli s9,s9,1
    bne s9,zero,SCR_DRAW
SCR_END:
    lw s9,8(sp)
    lw s8,12(sp)
    lw s7,16(sp)
    lw s6,20(sp)
    lw s5,24(sp)
    lw s4,28(sp)
    lw s3,32(sp)
    lw s2,36(sp)
    lw s1,40(sp)
    lw ra,44(sp)
    addi sp,sp,48
    ret
