# Inicio, derrota e vitoria. Nenhum desenho ou simulacao continua nas telas.
.data
.align 2
# Reserva legada da V31 mantida para preservar enderecos dos dados.
# A V32 nao usa mais snapshot nem tabela de ranges para restaurar o jogo.
GAME_RESET_RANGES:
    .word CURRENT_ROOM,MAIN_STATE_END
    .word ROOM_ENEMIES,ROOM_ROCKS
    .word BOSS_MODE,BOSS_FAN_DIRS
    .word HUD_CACHE,EXP_SPRITES
    .word MUSICA_IDX,MUSICA_TAM
    .word SCENE_NOW,SCENE_STATE_END
    .word 0,0
GAME_SNAPSHOT: .space 3072

.text
GAME_BOOT:
    li s0,1
    la a0,tela_inicial
    call SCREEN_SHOW
    call SCREEN_WAIT
    j GAME_START

GAME_DEATH:
    la a0,tela_de_morte
    j GAME_END_SCREEN
GAME_VICTORY:
    # Se a ultima bomba matou o boss fora da sala 5, nao troca a sala.
    la t0,CURRENT_ROOM
    lw t1,0(t0)
    li t2,5
    bne t1,t2,VICTORY_SCREEN
    # Encerra os tiros; durante a animacao nenhum passo de simulacao roda.
    call RESET_ROOM_DRAW_STATE
    li a0,1
    li a1,120
    call VICTORY_BEAT
    li a0,0
    li a1,110
    call VICTORY_BEAT
    li a0,1
    li a1,120
    call VICTORY_BEAT
    li a0,0
    li a1,110
    call VICTORY_BEAT
    li a0,1
    li a1,120
    call VICTORY_BEAT
    li a0,2
    li a1,380
    call VICTORY_BEAT
    li a0,0
    li a1,220
    call VICTORY_BEAT
VICTORY_SCREEN:
    la a0,tela_de_vitoria
GAME_END_SCREEN:
    call SCREEN_SHOW
    call SCREEN_WAIT
    # Volta ao menu. GAME_START restaura todos os estados para uma nova partida.
    la a0,tela_inicial
    call SCREEN_SHOW
    call SCREEN_WAIT
    j GAME_START

# a0 = fase visual; a1 = intervalo em ms (apos apresentar o frame).
# O HP continua zero; nao executa MOVE, IA, dano, bomba ou teclado.
VICTORY_BEAT:
    addi sp,sp,-16
    sw ra,12(sp)
    sw a1,8(sp)
    la t0,BOSS_DEATH_VISUAL
    sw a0,0(t0)
    xori s0,s0,1
    call SCENE_RENDER
    li t0,0xFF200604
    sw s0,0(t0)
    lw a0,8(sp)
    li a7,32
    ecall
    lw ra,12(sp)
    addi sp,sp,16
    ret

# 0 = jogando; 1 = derrota; 2 = vitoria.
# Derrota tem prioridade se ambos morrerem no mesmo passo.
GAME_RESULT:
    la t0,PLAYER_HP
    lw t1,0(t0)
    ble t1,zero,GAME_RESULT_DEATH
    la t0,BOSS_HP
    lw t1,0(t0)
    ble t1,zero,GAME_RESULT_WIN
    li a0,0
    ret
GAME_RESULT_DEATH:
    li a0,1
    ret
GAME_RESULT_WIN:
    li a0,2
    ret

# V32: reinicializacao por constantes, independente de snapshot em RAM.
# Executada somente ao iniciar uma partida; nenhum ecall ou chamada interna.
# Mantem os valores de inicializacao da V31 e nao escreve em artes, mapas,
# tabelas de sprites, notas de musica ou geometria estatica.
GAME_RESTORE:
    # Sala inicial, mapa e imagem corretos.
    la t0,CURRENT_ROOM
    li t1,1
    sw t1,0(t0)
    la t0,CURRENT_MAP
    la t1,room1_collision
    sw t1,0(t0)
    la t0,CURRENT_GFX
    la t1,spawn_gfx
    sw t1,0(t0)

    # Chave, portas, cheat, simulacao e estado de vitoria.
    la t0,HAS_KEY
    sw zero,0(t0)
    la t0,KEY_COLLECTED
    sw zero,0(t0)
    la t0,SECRET_OPEN
    sw zero,0(t0)
    la t0,DOOR_UNLOCKED
    sw zero,0(t0)
    la t0,ROOM_CHANGED
    sw zero,0(t0)
    la t0,DEV_TELEPORTED
    sw zero,0(t0)
    la t0,BOSS_DEATH_VISUAL
    sw zero,0(t0)
    la t0,SIM_LAST_MS
    sw zero,0(t0)
    la t0,SIM_CLOCK_READY
    sw zero,0(t0)
    la t0,SIM_TICKS_LEFT
    sw zero,0(t0)
    la t0,WORLD_PHASE
    sw zero,0(t0)
    la t0,ENEMY_PHASE
    li t1,4
    sw t1,0(t0)
    la t0,LAST_PLAYER_SPRITE
    sw zero,0(t0)
    sw zero,4(t0)

    # Inventario e bomba armada.
    la t0,PICKUP_VISIBLE
    li t1,1
    sw t1,0(t0)
    la t0,BOMB_COUNT
    sw zero,0(t0)
    la t0,BOMB_REGEN_TMR
    sw zero,0(t0)
    la t0,BOMB_ACTIVE
    sw zero,0(t0)
    la t0,BOMB_ROOM
    sw zero,0(t0)
    la t0,BOMB_POS
    sh zero,0(t0)
    sh zero,2(t0)
    la t0,BOMB_LAST_POS
    li t1,-1
    sh t1,0(t0)
    sh t1,2(t0)
    sh t1,4(t0)
    sh t1,6(t0)
    la t0,BOMB_FUSE
    sw zero,0(t0)

    # Jogador: posicao inicial, 3 coracoes, direcao e timers limpos.
    la t0,CHAR_POS
    li t1,144
    li t2,98
    sh t1,0(t0)
    sh t2,2(t0)
    la t0,LAST_POS
    sh t1,0(t0)
    sh t2,2(t0)
    sh t1,4(t0)
    sh t2,6(t0)
    la t0,DIR_X
    sb zero,0(t0)
    la t0,DIR_Y
    sb zero,0(t0)
    la t0,TIMER_X
    sb zero,0(t0)
    la t0,TIMER_Y
    sb zero,0(t0)
    la t0,DIAG_PHASE
    sb zero,0(t0)
    la t0,SPRITE_DIR
    sb zero,0(t0)
    la t0,PLAYER_HP
    li t1,6
    sw t1,0(t0)
    la t0,INVULN_TIMER
    sw zero,0(t0)
    la t0,FIRE_DX
    sb zero,0(t0)
    la t0,FIRE_DY
    sb zero,0(t0)
    la t0,FIRE_TIMER
    sb zero,0(t0)
    la t0,ATTACK_ACTIVE
    sb zero,0(t0)
    la t0,FIRE_CD
    sb zero,0(t0)

    # Ordem de desenho e os dois pools de projeteis.
    la t0,DRAW_ORDER
    sw zero,0(t0)
    sw zero,4(t0)
    sw zero,8(t0)
    sw zero,12(t0)
    sw zero,16(t0)
    la t0,E2_PROJS
    li t1,E2_PROJ_MAX
    li t2,-1
RESET_E2_POOL:
    sw zero,0(t0)
    sw zero,4(t0)
    sw t2,8(t0)
    sw t2,12(t0)
    addi t0,t0,E2_PROJ_SIZE
    addi t1,t1,-1
    bne t1,zero,RESET_E2_POOL
    la t0,PROJS
    li t1,MAX_PROJ
RESET_PLAYER_POOL:
    sw zero,0(t0)
    sw zero,4(t0)
    sw t2,8(t0)
    sw t2,12(t0)
    addi t0,t0,PROJ_SIZE
    addi t1,t1,-1
    bne t1,zero,RESET_PLAYER_POOL

    # Todos os 20 slots (5 salas x 4) voltam ao estado vazio.
    # Recria depois os 7 inimigos e o boss nas posicoes da V31.
    la t0,ROOM_ENEMIES
    li t1,20
    li t2,-1
RESET_ENEMY_POOL:
    sw zero,0(t0)
    sw zero,4(t0)
    sw zero,8(t0)
    sw zero,12(t0)
    sw t2,16(t0)
    sw t2,20(t0)
    sw zero,24(t0)
    sw zero,28(t0)
    addi t0,t0,32
    addi t1,t1,-1
    bne t1,zero,RESET_ENEMY_POOL

    la t0,ROOM_ENEMIES
    # Sala 2, slot 1
    li t1,240
    sh t1,128(t0)
    li t1,28
    sh t1,130(t0)
    li t1,3
    sw t1,132(t0)
    li t1,1
    sw t1,136(t0)
    # Sala 2, slot 2
    li t1,16
    sh t1,160(t0)
    li t1,156
    sh t1,162(t0)
    li t1,3
    sw t1,164(t0)
    li t1,1
    sw t1,168(t0)
    # Sala 2, slot 3
    li t1,256
    sh t1,192(t0)
    li t1,140
    sh t1,194(t0)
    li t1,3
    sw t1,196(t0)
    li t1,2
    sw t1,200(t0)
    li t1,48
    sw t1,204(t0)
    # Sala 3, slot 1
    li t1,16
    sh t1,256(t0)
    li t1,28
    sh t1,258(t0)
    li t1,3
    sw t1,260(t0)
    li t1,1
    sw t1,264(t0)
    # Sala 3, slot 2
    li t1,272
    sh t1,288(t0)
    li t1,156
    sh t1,290(t0)
    li t1,3
    sw t1,292(t0)
    li t1,1
    sw t1,296(t0)
    # Sala 3, slot 3
    li t1,272
    sh t1,320(t0)
    li t1,28
    sh t1,322(t0)
    li t1,3
    sw t1,324(t0)
    li t1,2
    sw t1,328(t0)
    li t1,48
    sw t1,332(t0)
    # Sala 3, slot 4
    li t1,16
    sh t1,352(t0)
    li t1,156
    sh t1,354(t0)
    li t1,3
    sw t1,356(t0)
    li t1,2
    sw t1,360(t0)
    li t1,53
    sw t1,364(t0)

    # Boss: 6 coracoes e estado inicial de combate.
    la t0,BOSS_POS
    li t1,208
    sh t1,0(t0)
    li t1,72
    sh t1,2(t0)
    la t0,BOSS_HP
    li t1,12
    sw t1,0(t0)
    li t1,3
    sw t1,4(t0)
    la t0,BOSS_MODE
    sw zero,0(t0)
    la t0,BOSS_PHASE_LEFT
    li t1,BOSS_PHASE_TICKS
    sw t1,0(t0)
    la t0,BOSS_SHOT_LEFT
    sw zero,0(t0)
    la t0,BOSS_INVULN
    sw zero,0(t0)
    la t0,BOSS_ENRAGED
    sw zero,0(t0)
    la t0,BOSS_CHARGE_DX
    sw zero,0(t0)
    la t0,BOSS_CHARGE_DY
    sw zero,0(t0)

    # HUD, explosao, cache de desenho e relogio da musica.
    la t0,HUD_CACHE
    li t1,-1
    sw t1,0(t0)
    sw t1,4(t0)
    la t0,PICKUP_DRAWN
    sw zero,0(t0)
    sw zero,4(t0)
    la t0,EXP_TIMER
    sw zero,0(t0)
    la t0,SECRET_PENDING
    sw zero,0(t0)
    la t0,EXP_POS
    sh zero,0(t0)
    sh zero,2(t0)
    la t0,EXP_LAST_POS
    sh t1,0(t0)
    sh t1,2(t0)
    sh t1,4(t0)
    sh t1,6(t0)
    la t0,MUSICA_IDX
    sw zero,0(t0)
    la t0,MUSICA_PROX_T
    sw zero,0(t0)

    # 3 listas de 384 bytes + 60 bytes de tiles. Tudo alinhado.
    la t0,SCENE_NOW
    li t1,303
RESET_SCENE_LOOP:
    sw zero,0(t0)
    addi t0,t0,4
    addi t1,t1,-1
    bne t1,zero,RESET_SCENE_LOOP

    ret

# a0=tela RLE. Desenha primeiro o buffer oculto, troca e atualiza o outro.
SCREEN_SHOW:
    addi sp,sp,-16
    sw ra,12(sp)
    sw a0,8(sp)
    xori s0,s0,1
    mv a3,s0
    call SCREEN_DECODE
    li t0,0xFF200604
    sw s0,0(t0)
    lw a0,8(sp)
    xori a3,s0,1
    call SCREEN_DECODE
    lw ra,12(sp)
    addi sp,sp,16
    ret

# a0=paleta+RLE, a3=frame. Cada token: cor nos 4 bits altos;
# tamanho nos 4 baixos (0 = proximo byte + 16). Exatamente 76800 pixels.
SCREEN_DECODE:
    addi t0,a0,16
    li t1,0xFF0
    add t1,t1,a3
    slli t1,t1,20
    li t2,76800
    add t2,t2,t1
SCREEN_TOKEN:
    lbu t3,0(t0)
    addi t0,t0,1
    srli t4,t3,4
    add t4,t4,a0
    lbu t4,0(t4)
    andi t3,t3,15
    bne t3,zero,SCREEN_RUN
    lbu t3,0(t0)
    addi t0,t0,1
    addi t3,t3,16
SCREEN_RUN:
    # Alinha destino antes de gravar palavras; nunca cruza o fim do run.
    andi t5,t1,3
    beq t5,zero,SCREEN_WORD_PREP
    sb t4,0(t1)
    addi t1,t1,1
    addi t3,t3,-1
    bne t3,zero,SCREEN_RUN
    j SCREEN_NEXT
SCREEN_WORD_PREP:
    li t5,4
    blt t3,t5,SCREEN_TAIL
    li t6,0x01010101
    mul t6,t4,t6
SCREEN_WORD:
    sw t6,0(t1)
    addi t1,t1,4
    addi t3,t3,-4
    bge t3,t5,SCREEN_WORD
SCREEN_TAIL:
    beq t3,zero,SCREEN_NEXT
    sb t4,0(t1)
    addi t1,t1,1
    addi t3,t3,-1
    j SCREEN_TAIL
SCREEN_NEXT:
    bltu t1,t2,SCREEN_TOKEN
    ret

# Drena eventos anteriores para evitar iniciar/reiniciar com entrada velha.
SCREEN_FLUSH_KEYS:
    li t0,0xFF200000
SFK_LOOP:
    lw t1,0(t0)
    andi t1,t1,1
    beq t1,zero,SFK_END
    lw t1,4(t0)
    j SFK_LOOP
SFK_END:
    ret

# Aguarda ENTER ou ESPACO. Sleep evita loop ocupado; ignora teclas de jogo.
SCREEN_WAIT:
    addi sp,sp,-16
    sw ra,12(sp)
    call SCREEN_FLUSH_KEYS
SW_WAIT:
    li t0,0xFF200000
    lw t1,0(t0)
    andi t1,t1,1
    beq t1,zero,SW_SLEEP
    lw t1,4(t0)
    li t2,13
    beq t1,t2,SW_DONE
    li t2,10
    beq t1,t2,SW_DONE
    li t2,32
    beq t1,t2,SW_DONE
    j SW_WAIT
SW_SLEEP:
    li a0,16
    li a7,32
    ecall
    j SW_WAIT
SW_DONE:
    call SCREEN_FLUSH_KEYS
    lw ra,12(sp)
    addi sp,sp,16
    ret
