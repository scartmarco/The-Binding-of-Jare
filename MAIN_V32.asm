.eqv STEP     1                 # alterna 1/2 px: 93,75 px/s
.eqv DIAG_STEP 1                 # diagonal 1 px por eixo (88,4 px/s total)
.eqv TIMEOUT  12                # repeticao: 192 ms sem evento
.eqv TIMEOUT_FIRST 34           # primeiro evento: 544 ms, cobre atraso inicial
.eqv FIRE_TIMEOUT 8             # tiro continua no relogio de 32 ms
.eqv SIM_TICK_MS 16             # passo logico fixo (ms), independente do desenho
.eqv MAX_SIM_TICKS 4             # limita saltos depois de atrasos (>64 ms)
.eqv MAX_X    288			# 320 - largura do sprite (32)
.eqv MAX_Y    196			# 240 - altura do sprite (44)
.eqv HB_X     4				# caixa dos pes: deslocamento x dentro do sprite (largura 24)
.eqv HB_Y     28			# caixa dos pes: deslocamento y dentro do sprite (altura 16)
.eqv COR_PAREDE 7			# pixel vermelho puro do mapa = parede (BGR332)
 
# ---- projetil ----
.eqv MAX_PROJ  6			# projeteis ao mesmo tempo na tela (antes: 4; alcance 40 quadros / intervalo 12 = 4 vivos)
.eqv PROJ_SIZE 16			# bytes de cada projetil em PROJS
.eqv PROJ_STEP 5			# pixels por quadro
.eqv PROJ_LIFE 40			# quadros de vida (alcance = 40 * 5 = 200 px)
.eqv FIRE_CD_FRAMES 12          # intervalo minimo 384 ms (antes 256)
.eqv SPAWN_X   12			# onde o projetil nasce no sprite do jogador (centro da cabeca)
.eqv SPAWN_Y   14			#   32/2 - 9/2 = 12   e   18 - 9/2 = 14
.eqv PH_X      1			# caixa de colisao do projetil (4 sprites 9x9): deslocamento x
.eqv PH_Y      1			#   deslocamento y
.eqv PH_W      7			#   largura  (caixa quadrada: serve para as 4 rotacoes)
.eqv PH_H      7			#   altura
.eqv PH_DX     6			#   PH_W - 1 (canto direito)
.eqv PH_DY     1920			#   (PH_H - 1) * 320 (canto de baixo)
.eqv EH_X      6			# caixa do corpo do inimigo (sprite 32x44): deslocamento x
.eqv EH_Y      6			#   deslocamento y
.eqv EH_W      20			#   largura  (usada nos acertos do projetil e no contato com o jogador)
.eqv EH_H      30			#   altura
.eqv ENEMY_STEP  1			# pixels por movimento do inimigo (antes: 2 por quadro)
.eqv NEG_ENEMY_STEP -1			# passo negativo (compatibilidade com FPGRARS)
.eqv ENEMY_MAX_HP 3			# acertos para derrotar um perseguidor
.eqv ENEMY2_MAX_HP 3			# vida do inimigo atirador
.eqv E2_MIN_X 16			# limites internos da arena (sprite 32x44)
.eqv E2_MIN_Y 28
.eqv E2_MAX_X 272
.eqv E2_MAX_Y 156
.eqv E2_PROJ_MAX 6			# pool de tiros: suporta dois atiradores
.eqv E2_PROJ_SIZE 16			# x,y,dx,dy,ativo,vida,posicoes antigas
.eqv E2_PROJ_STEP 3			# velocidade dos tiros inimigos
.eqv E2_PROJ_LIFE 70			# alcance maximo dos tiros
.eqv E2_FIRE_CD 48              # recarga 48 ticks (antes 35)
.eqv E2_NEAR 70				# abaixo disso, o atirador foge
.eqv E2_FAR 125				# acima disso, o atirador se aproxima

# ---- bomba ----
.eqv BOMB_MAX        3			# maximo de bombas no inventario
.eqv BOMB_REGEN_TIME 300		# quadros ate reaparecer o presente
.eqv BOMB_FUSE_TIME  75			# quadros (~2,4 s) ate explodir
.eqv EXPLOSION_TICKS 21       # 7 frames x 3 quadros
.eqv HUD_Y_MAX 24
.eqv DEV_CHEAT 1              # 1 = V teleporta para boss com 1 HP; 0 = desativado
.eqv BOSS_MAX_HP 12
.eqv BOSS_PHASE_TICKS 96        # fase de pressao
.eqv BOSS_INVULN_TICKS 94        # ~3 segundos de transicao
.eqv BOSS_HX 10
.eqv BOSS_HY 8
.eqv BOSS_HW 44
.eqv BOSS_HH 72
 
.data
.align 2
CURRENT_ROOM: .word 1
CURRENT_MAP: .word room1_collision
CURRENT_GFX: .word spawn_gfx
HAS_KEY: .word 0             # chave disponivel no inventario
KEY_COLLECTED: .word 0       # chave retirada do pedestal (persistente)
SECRET_OPEN: .word 0
DOOR_UNLOCKED: .word 0
ROOM_CHANGED: .word 0
DEV_TELEPORTED: .word 0
BOSS_DEATH_VISUAL: .word 0 # 0 normal/oculto, 1 original, 2 silhueta preta
SIM_LAST_MS: .word 0
SIM_CLOCK_READY: .word 0
SIM_TICKS_LEFT: .word 0
WORLD_PHASE: .word 0             # mundo a cada 2 passos do jogador
ENEMY_PHASE: .word 4             # acumulador: 3 movimentos a cada 7 passos de mundo
LAST_PLAYER_SPRITE: .word 0,0

# Estado da bomba
PICKUP_VISIBLE: .word 1            # presente disponivel na sala 2
BOMB_COUNT:     .word 0			# inventario atual de bombas (0..3)
BOMB_REGEN_TMR: .word 0			# temporizador de recarga
BOMB_ACTIVE:    .word 0			# 1 = bomba armada no chao
BOMB_ROOM:      .word 0			# sala onde a bomba foi plantada
BOMB_POS:       .half 0, 0		# x, y da bomba armada
BOMB_LAST_POS:  .half -1,-1, -1,-1	# ultima posicao desenhada por frame (0 e 1)
BOMB_FUSE:      .word 0			# quadros restantes para explodir

.align 2
CHAR_POS:	.half 144,98			# x, y atuais do personagem (centro da tela)
LAST_POS:	.half 144,98, 144,98		# ultima posicao desenhada em cada frame: (x,y) frame 0, (x,y) frame 1
DIR_X:		.byte 0				# direcao em x: -1, 0 ou 1
DIR_Y:		.byte 0				# direcao em y: -1, 0 ou 1
TIMER_X:	.byte 0				# quadros restantes andando em x
TIMER_Y:	.byte 0				# quadros restantes andando em y
DIAG_PHASE: .byte 0             # alternancia de passo reto
SPRITE_DIR:	.byte 0				# 0 = frente (char_frente), 1 = costas (char_verso), 2 = direita (char_dir), 3 = esquerda (char_esq)
 
# Estado individual dos inimigos: definido em inimigos_salas.s.
.align 2
DRAW_ORDER: .space 20           # jogador + ate 4 inimigos
E2_PROJS:
	.half 0,0
	.byte 0,0,0,0
	.half -1,-1,-1,-1
	.half 0,0
	.byte 0,0,0,0
	.half -1,-1,-1,-1
	.half 0,0
	.byte 0,0,0,0
	.half -1,-1,-1,-1
	.half 0,0
	.byte 0,0,0,0
	.half -1,-1,-1,-1
	.half 0,0
	.byte 0,0,0,0
	.half -1,-1,-1,-1
	.half 0,0
	.byte 0,0,0,0
	.half -1,-1,-1,-1
.align 2
PLAYER_HP:	.word 6			# vida em meios-coracoes (6 = 3 coracoes)
INVULN_TIMER:	.word 0			# quadros restantes de invulnerabilidade
HP_MSG:	.asciz "HP: "
MSG_GOT_BOMB:   .asciz "Pegou a bomba!\n"
MSG_NO_BOMB:    .asciz "Sem bombas ou bomba ja ativa!\n"
MSG_BOMB_PLANT: .asciz "Bomba plantada!\n"
MSG_BOMB_BOOM:  .asciz "BUM!\n"
MSG_SECRET_OPEN:.asciz "Passagem secreta aberta!\n"
MSG_GOT_KEY:    .asciz "Chave coletada!\n"
MSG_DOOR_OPEN:  .asciz "Porta destrancada!\n"
.align 2
 
# Projetil: direcao do tiro, timer e intervalo entre tiros
FIRE_DX:	.byte 0				# direcao do tiro em x (FIRE_DX e FIRE_DY precisam ficar juntos)
FIRE_DY:	.byte 0				# direcao do tiro em y
FIRE_TIMER:	.byte 0				# quadros restantes "segurando" o botao de tiro
ATTACK_ACTIVE: .byte 0           # tiro ativo neste passo, inclusive o ultimo
FIRE_CD:	.byte 0				# quadros ate poder atirar de novo
.align 2
# 6 projeteis de 16 bytes: x(2) y(2) dx(1) dy(1) ativo(1) vida(1) ultima pos frame0 (x,y) ultima pos frame1 (x,y)
# a ultima posicao x = -1 significa "nao desenhado neste frame"
PROJS:		.half 0,0
		.byte 0,0,0,0
		.half -1,-1,-1,-1
		.half 0,0
		.byte 0,0,0,0
		.half -1,-1,-1,-1
		.half 0,0
		.byte 0,0,0,0
		.half -1,-1,-1,-1
		.half 0,0
		.byte 0,0,0,0
		.half -1,-1,-1,-1
		.half 0,0
		.byte 0,0,0,0
		.half -1,-1,-1,-1
		.half 0,0
		.byte 0,0,0,0
		.half -1,-1,-1,-1
 
.align 2
MAIN_STATE_END:
.text
        j GAME_BOOT
GAME_START:
        call GAME_RESTORE
		li s0,0				# frame inicial
 
		li a3,0
		call DRAW_MAP			# fundo (mapa) no frame 0
		li a3,1
		call DRAW_MAP			# fundo (mapa) no frame 1
 
        # Mostra a cena inicial nos dois buffers antes de iniciar o relogio.
        call SCENE_RENDER
        li s0,1
        call SCENE_RENDER
        li t0,0xFF200604
        sw s0,0(t0)
        call SCREEN_FLUSH_KEYS
GAME_LOOP:
        li a7,30
        ecall
        call SIM_PLAN
        bne a0,zero,GAME_SIM_READY
        mv a0,a1
        li a7,32
        ecall
        j GAME_LOOP
GAME_SIM_READY:
        la t0,SIM_TICKS_LEFT
        sw a0,0(t0)
SIM_STEP_LOOP:
        # Passos atrasados usam estado anterior; teclado novo apenas no ultimo.
        la t0,SIM_TICKS_LEFT
        lw t1,0(t0)
        li t2,1
        bne t1,t2,SIM_PLAYER_STEP
        call KEY2
SIM_PLAYER_STEP:
		call MOVE			# movimenta o protagonista
		call ROOM_CHECK			# verifica troca de sala e redesenha se mudou
        call WORLD_STEP_DUE
        beq a0,zero,SIM_STEP_END
        call BOMB_UPDATE		# recarga da bomba e contagem da bomba plantada
		call MOVE_ROOM_ENEMIES		# movimenta todos os inimigos vivos
		call MOVE_E2_PROJS		# move tiros do atirador e verifica acertos
		call FIRE_UPDATE		# cria projeteis novos (se estiver atirando)
		call MOVE_PROJ			# move projeteis e trata colisoes
		call CHECK_CONTACT		# colisao, dano e invulnerabilidade
SIM_STEP_END:
        # Resolve ambos os resultados em cada passo, sem executar passos extras.
        call GAME_RESULT
        beq a0,zero,GAME_RESULT_CONTINUE
        li t0,1
        bne a0,t0,GAME_RESULT_JUMP_WIN
        j GAME_DEATH
GAME_RESULT_JUMP_WIN:
        j GAME_VICTORY
GAME_RESULT_CONTINUE:
        la t0,SIM_TICKS_LEFT
        lw t1,0(t0)
        addi t1,t1,-1
        sw t1,0(t0)
        bne t1,zero,SIM_STEP_LOOP
        # Renderiza somente o estado final, mesmo quando houve varios passos.

 
        xori s0,s0,1
        call SCENE_RENDER
		li t0,0xFF200604		# endereco de troca de frame
		sw s0,0(t0)			# mostra o frame pronto
 
		call ATUALIZAR_MUSICA
        j GAME_LOOP

# Retorna 1 no primeiro passo e, depois, a cada 32 ms.
WORLD_STEP_DUE:
        la t0,WORLD_PHASE
        lw t1,0(t0)
        xori a0,t1,1
        sw a0,0(t0)
        ret

# SIM_PLAN(a0=tempo atual ms): a0=passos de simulacao, a1=espera se zero.
# A aritmetica modular de 32 bits suporta o contador de tempo circular.
SIM_PLAN:
        la t0,SIM_CLOCK_READY
        lw t1,0(t0)
        la t2,SIM_LAST_MS
        bne t1,zero,SIM_PLAN_DELTA
        li t1,1
        sw t1,0(t0)
        sw a0,0(t2)
        li a0,1
        ret
SIM_PLAN_DELTA:
        lw t1,0(t2)
        sub t3,a0,t1
        blt t3,zero,SIM_PLAN_RESET
        li t4,SIM_TICK_MS
        bge t3,t4,SIM_PLAN_TICKS
        sub a1,t4,t3
        li a0,0
        ret
SIM_PLAN_TICKS:
        div t5,t3,t4
        li t6,MAX_SIM_TICKS
        bgt t5,t6,SIM_PLAN_CAP
        mul t3,t5,t4
        add t1,t1,t3
        sw t1,0(t2)
        mv a0,t5
        ret
SIM_PLAN_CAP:
        sw a0,0(t2)             # descarta atraso extremo para evitar espiral
        mv a0,t6
        ret
SIM_PLAN_RESET:
        sw a0,0(t2)             # relogio retrocedeu: reinicia referencia
        li a0,1
        ret

# Retorna a0=sprite e a4=deslocamento X. Tiro tem prioridade sobre andar.
# A direcao do movimento e a caixa de colisao nao sao alteradas.
SELECT_PLAYER_SPRITE:
        li a4,0
        la t0,ATTACK_ACTIVE
        lbu t1,0(t0)
        beq t1,zero,PLAYER_WALK_SPRITE
        la t0,FIRE_DX
        lb t1,0(t0)
        blt t1,zero,PLAYER_ATTACK_LEFT
        bgt t1,zero,PLAYER_ATTACK_RIGHT
        lb t1,1(t0)
        blt t1,zero,PLAYER_BACK_SPRITE
        la a0,char_frente_atirando
        ret
PLAYER_ATTACK_LEFT:
        la a0,char_esq_atirando
        ret
PLAYER_ATTACK_RIGHT:
        la a0,char_dir_atirando
        li a4,-8
        ret
PLAYER_WALK_SPRITE:
        la t0,SPRITE_DIR
        lbu t1,0(t0)
        la a0,char_frente
        beq t1,zero,PLAYER_SPRITE_RETURN
        li t2,1
        beq t1,t2,PLAYER_BACK_SPRITE
        li t2,2
        beq t1,t2,PLAYER_RIGHT_SPRITE
        la a0,char_esq
        ret
PLAYER_BACK_SPRITE:
        la a0,char_verso         # nao foi fornecida pose de ataque para cima
        ret
PLAYER_RIGHT_SPRITE:
        la a0,char_dir
        li a4,-8
PLAYER_SPRITE_RETURN:
        ret

#################################################
#	TECLADO: nao move o personagem, so	#
#	grava a direcao e reinicia o timer	#
#	w a s d = andar    i j k l = atirar	#
#	e = interagir      b = plantar bomba	#
#################################################
KEY2:
KEY2_READ:	li t1,0xFF200000		# recarrega a base do KDMMIO a cada evento
		lw t0,0(t1)			# verifica se ha evento pendente
		andi t0,t0,0x0001
		beq t0,zero,KEY2_END		# fila vazia: terminou
		lw t2,4(t1)			# le o codigo (consome o evento)
 
		li t0,'w'
		beq t2,t0,TECLA_CIMA
		li t0,'a'
		beq t2,t0,TECLA_ESQ
		li t0,'s'
		beq t2,t0,TECLA_BAIXO
		li t0,'d'
		beq t2,t0,TECLA_DIR
		li t0,'i'
		beq t2,t0,TIRO_CIMA
		li t0,'k'
		beq t2,t0,TIRO_BAIXO
		li t0,'j'
		beq t2,t0,TIRO_ESQ
		li t0,'l'
		beq t2,t0,TIRO_DIR
		li t0,'e'
		beq t2,t0,KEY_INTERACT
		li t0,'b'
		beq t2,t0,KEY_USE_BOMB
        li t0,'v'
        bne t2,t0,KEY2_READ
        li t0,DEV_CHEAT
        beq t0,zero,KEY2_READ
        # Tail-call: preserva ra do KEY2, transicao retorna ao loop normal.
        j DEV_TELEPORT_BOSS
 
# O teclado fornece eventos, nao estado de tecla sustentada.
# A primeira pressao recebe a margem do atraso inicial do autorepeat.
# Eventos consecutivos da mesma direcao encurtam a margem de soltura.
TECLA_ESQ:
        li t0,-1
        la t1,DIR_X
        la t2,TIMER_X
        li t3,3
        la t4,TIMER_Y
        j MOVE_KEY_SET
TECLA_DIR:
        li t0,1
        la t1,DIR_X
        la t2,TIMER_X
        li t3,2
        la t4,TIMER_Y
        j MOVE_KEY_SET
TECLA_CIMA:
        li t0,-1
        la t1,DIR_Y
        la t2,TIMER_Y
        li t3,1
        la t4,TIMER_X
        j MOVE_KEY_SET
TECLA_BAIXO:
        li t0,1
        la t1,DIR_Y
        la t2,TIMER_Y
        li t3,0
        la t4,TIMER_X
MOVE_KEY_SET:
        lb t5,0(t1)
        lbu t6,0(t2)
        li a0,TIMEOUT_FIRST
        beq t6,zero,MOVE_KEY_COMMIT
        bne t5,t0,MOVE_KEY_COMMIT
        li a0,TIMEOUT
MOVE_KEY_COMMIT:
        sb t0,0(t1)
        sb a0,0(t2)
        # Troca de eixo: reduz a cauda do eixo anterior para 96 ms.
        # Repeticoes no mesmo eixo nao alteram o outro timer.
        la t5,SPRITE_DIR
        lbu t5,0(t5)
        srli t5,t5,1
        srli t6,t3,1
        beq t5,t6,MOVE_KEY_SPRITE
        lbu t5,0(t4)
        li t6,6
        ble t5,t6,MOVE_KEY_SPRITE
        sb t6,0(t4)
MOVE_KEY_SPRITE:
        la t1,SPRITE_DIR
        sb t3,0(t1)
        j KEY2_READ

# Teclas de tiro: so gravam a direcao do tiro e reinicia o timer de tiro
TIRO_CIMA:	li t3,0
		li t4,-1
		j TIRO_SET
TIRO_BAIXO:	li t3,0
		li t4,1
		j TIRO_SET
TIRO_ESQ:	li t3,-1
		li t4,0
		j TIRO_SET
TIRO_DIR:	li t3,1
		li t4,0
TIRO_SET:	la t0,FIRE_DX
		sb t3,0(t0)			# FIRE_DX
		sb t4,1(t0)			# FIRE_DY (byte seguinte)
		li t0,FIRE_TIMEOUT
		la t3,FIRE_TIMER
		sb t0,0(t3)
        la t3,ATTACK_ACTIVE
        sb t0,0(t3)
		li t1,0xFF200000
		j KEY2_READ
 
KEY_INTERACT:
		# E coleta o presente (bomba) na sala 2, coleta a chave na sala 4,
		# ou destranca a porta direita da sala 3.
		la t0,CURRENT_ROOM
		lw t1,0(t0)

		# --- SALA 2: pegar o presente (bomba) ---
		li t2,2
		bne t1,t2,KEY_CHECK_ROOM4
		la t0,PICKUP_VISIBLE
		lw t1,0(t0)
		beq t1,zero,KEY2_READ
        la t0,BOMB_COUNT
        lw t1,0(t0)
        li t2,BOMB_MAX
        bge t1,t2,KEY2_READ

		la t0,CHAR_POS
		lh t1,0(t0)
		lh t2,2(t0)
		# Area ao redor do presente no topo central da sala 2
		li t3,84
		blt t1,t3,KEY2_READ
		li t3,212
		bgt t1,t3,KEY2_READ
		li t3,12
		blt t2,t3,KEY2_READ
		li t3,128
		bgt t2,t3,KEY2_READ

        la t0,PICKUP_VISIBLE
        sw zero,0(t0)
        la t0,BOMB_COUNT
        lw t1,0(t0)
        addi t1,t1,1
        sw t1,0(t0)
		la t0,BOMB_REGEN_TMR
		li t1,BOMB_REGEN_TIME
		sw t1,0(t0)

		# Sem log de console: evita falha de I/O no FPGRARS grafico.
		j KEY2_READ

		# --- SALA 4: coletar a chave ---
KEY_CHECK_ROOM4:
		li t2,4
		bne t1,t2,KEY_TRY_DOOR
		la t0,KEY_COLLECTED
		lw t1,0(t0)
		bne t1,zero,KEY2_READ
		la t0,CHAR_POS
		lh t1,0(t0)
		lh t2,2(t0)
		# Area de coleta ampla ao redor da chave no centro da sala 4
		li t3,108
		blt t1,t3,KEY2_READ
		li t3,204
		bgt t1,t3,KEY2_READ
		li t3,76
		blt t2,t3,KEY2_READ
		li t3,172
		bgt t2,t3,KEY2_READ

		li t1,1
		la t0,HAS_KEY
		sw t1,0(t0)
        la t0,KEY_COLLECTED
        sw t1,0(t0)
		la t0,CURRENT_GFX
		la t1,fourth_keyless_gfx
		sw t1,0(t0)
		la t0,ROOM_CHANGED
		li t1,1
		sw t1,0(t0)

		# Sem log de console: evita falha de I/O no FPGRARS grafico.
		j KEY2_READ

		# --- SALA 3: abrir porta direita com a chave ---
KEY_TRY_DOOR:
		li t2,3
		bne t1,t2,KEY2_READ
		la t0,HAS_KEY
		lw t1,0(t0)
		beq t1,zero,KEY2_READ
		la t0,DOOR_UNLOCKED
		lw t1,0(t0)
		bne t1,zero,KEY2_READ		# ja destrancada

		la t0,CHAR_POS
		lh t1,0(t0)
		lh t2,2(t0)
		li t3,248
		blt t1,t3,KEY2_READ
		li t3,296
		bgt t1,t3,KEY2_READ
		li t3,72
		blt t2,t3,KEY2_READ
		li t3,168
		bgt t2,t3,KEY2_READ

		li t1,1
		la t0,DOOR_UNLOCKED
		sw t1,0(t0)
        la t0,HAS_KEY
        sw zero,0(t0)       # consome a chave ao abrir a porta
		# Atualiza o mapa de colisao e o desenho da sala 3.
		la t0,CURRENT_MAP
		la t1,room3_unlocked_collision
		sw t1,0(t0)
		la t0,CURRENT_GFX
		la t1,third_open_gfx
		sw t1,0(t0)
		li t1,1
		la t0,ROOM_CHANGED
		sw t1,0(t0)

		# Sem log de console: evita falha de I/O no FPGRARS grafico.
		j KEY2_READ

KEY_USE_BOMB:
        la t0,EXP_TIMER
        lw t1,0(t0)
        bne t1,zero,KEY_BOMB_BUSY
		la t0,BOMB_ACTIVE
		lw t1,0(t0)
		bne t1,zero,KEY_BOMB_BUSY

		la t0,BOMB_COUNT
		lw t1,0(t0)
		beq t1,zero,KEY_BOMB_BUSY

		# Consome 1 bomba
		addi t1,t1,-1
		sw t1,0(t0)

		# Arma a bomba na posicao atual do personagem
		la t0,BOMB_ACTIVE
		li t1,1
		sw t1,0(t0)

		la t0,CURRENT_ROOM
		lw t1,0(t0)
		la t0,BOMB_ROOM
		sw t1,0(t0)

		la t0,CHAR_POS
		lh t1,0(t0)
		addi t1,t1,12			# centro X do sprite
		lh t2,2(t0)
		addi t2,t2,28			# altura dos pes
		la t0,BOMB_POS
		sh t1,0(t0)
		sh t2,2(t0)

		la t0,BOMB_FUSE
		li t1,BOMB_FUSE_TIME
		sw t1,0(t0)

		# Sem log de console: evita falha de I/O no FPGRARS grafico.
		j KEY2_READ

KEY_BOMB_BUSY:

		# Sem log de console: evita falha de I/O no FPGRARS grafico.
		j KEY2_READ

KEY2_END:	ret

#################################################
# BOMB_UPDATE: gerencia a recarga periodica de
# bombas (ate 3) e a detonacao da bomba armada.
#################################################
BOMB_UPDATE:
		addi sp,sp,-16
		sw ra,12(sp)

        # Atualiza uma explosao existente (nao depende da sala atual).
        la t0,EXP_TIMER
        lw t1,0(t0)
        beq t1,zero,BU_PICKUP
        addi t1,t1,-1
        sw t1,0(t0)
        bne t1,zero,BU_PICKUP
        la t0,SECRET_PENDING
        lw t1,0(t0)
        beq t1,zero,BU_PICKUP
        sw zero,0(t0)
        call OPEN_SECRET_PASSAGE  # somente depois de terminar a animacao
BU_PICKUP:
        # O presente volta apos a coleta; inventario so aumenta com E.
        la t0,PICKUP_VISIBLE
        lw t1,0(t0)
        bne t1,zero,BU_CHECK_ACTIVE
        la t0,BOMB_REGEN_TMR
        lw t1,0(t0)
        addi t1,t1,-1
        sw t1,0(t0)
        bgt t1,zero,BU_CHECK_ACTIVE
        la t0,PICKUP_VISIBLE
        li t1,1
        sw t1,0(t0)
BU_CHECK_ACTIVE:
		# 2. Contagem regressiva da bomba plantada
		la t0,BOMB_ACTIVE
		lw t1,0(t0)
		beq t1,zero,BU_END

		la t0,BOMB_FUSE
		lw t1,0(t0)
		addi t1,t1,-1
		sw t1,0(t0)
		bgt t1,zero,BU_END

		# Detona a bomba
		la t0,BOMB_ACTIVE
		sw zero,0(t0)

		# Sem log de console: evita falha de I/O no FPGRARS grafico.
		call SFX_BOMBA
        call START_EXPLOSION

		# Verifica se foi plantada perto da parede marcada (X) na sala 3
		la t0,BOMB_ROOM
		lw t1,0(t0)
		li t2,3
		bne t1,t2,BU_END
        la t0,SECRET_OPEN
        lw t1,0(t0)
        bne t1,zero,BU_END

		la t0,BOMB_POS
		lh t1,0(t0)			# x da bomba
		lh t2,2(t0)			# y da bomba
		li t3,104
		blt t1,t3,BU_END
		li t3,216
		bgt t1,t3,BU_END
		li t3,136			# margem ampla para alcancar a parede inferior
		blt t2,t3,BU_END

		la t0,SECRET_PENDING
        li t1,1
        sw t1,0(t0)         # vidro permanece ate concluir os quadros

BU_END:
		lw ra,12(sp)
		addi sp,sp,16
		ret

#################################################
# Cria um tiro na direcao do jogador.
E2_SPAWN_PROJ:
        lh a1,0(a0)
        addi a1,a1,10
        lh a2,2(a0)
        addi a2,a2,16
# a1/a2 = origem do projetil (top-left), reutilizado pelo boss.
E2_SPAWN_AT:
        la t0,E2_PROJS
        li t1,E2_PROJ_MAX
E2_FIND_SLOT:
        lbu t2,6(t0)
        beq t2,zero,E2_SLOT_FOUND
        addi t0,t0,E2_PROJ_SIZE
        addi t1,t1,-1
        bne t1,zero,E2_FIND_SLOT
        li a0,0
        ret
E2_SLOT_FOUND:
        sh a1,0(t0)
        sh a2,2(t0)
		la t2,CHAR_POS
		lh t3,0(t2)
		lh t4,2(t2)
		lh t5,0(t0)
		lh t6,2(t0)
		sub t3,t3,t5			# delta x
		sub t4,t4,t6			# delta y
		# escolhe direcao horizontal, vertical ou diagonal
		bge t3,zero,E2_DX_POS
		neg a1,t3
		j E2_DX_ABS
E2_DX_POS:
		mv a1,t3
E2_DX_ABS:
		bge t4,zero,E2_DY_POS
		neg a2,t4
		j E2_DY_ABS
E2_DY_POS:
		mv a2,t4
E2_DY_ABS:
		slli a3,a2,1			# 2*abs(dy)
		slli t5,a1,1			# 2*abs(dx)
		li t6,0				# dx inicial
		li a4,0				# dy inicial
		bgt a1,a3,E2_AIM_X
		bgt a2,t5,E2_AIM_Y
		# diagonal
		blt t3,zero,E2_DIAG_LEFT
		li t6,1
		j E2_DIAG_DY
E2_DIAG_LEFT:
		li t6,-1
E2_DIAG_DY:
		blt t4,zero,E2_DIAG_UP
		li a4,1
		j E2_AIM_SAVE
E2_DIAG_UP:
		li a4,-1
		j E2_AIM_SAVE
E2_AIM_X:
		blt t3,zero,E2_AIM_LEFT
		li t6,1
		j E2_AIM_SAVE
E2_AIM_LEFT:
		li t6,-1
		j E2_AIM_SAVE
E2_AIM_Y:
		blt t4,zero,E2_AIM_UP
		li a4,1
		j E2_AIM_SAVE
E2_AIM_UP:
		li a4,-1
E2_AIM_SAVE:
		sb t6,4(t0)
		sb a4,5(t0)
		li t2,1
		sb t2,6(t0)			# ativo
		li t2,E2_PROJ_LIFE
		sb t2,7(t0)			# alcance
        mv a0,t0
		ret

#################################################
# MOVE_E2_PROJS: move os tiros inimigos, verifica
# paredes/limites e colisao com o protagonista.
#################################################
MOVE_E2_PROJS:
		mv s10,ra
		la s7,E2_PROJS
		li s6,E2_PROJ_MAX
E2_MP_LOOP:
		lbu t0,6(s7)
		beq t0,zero,E2_MP_NEXT
		lbu t1,7(s7)
		addi t1,t1,-1
		sb t1,7(s7)
		beq t1,zero,E2_MP_KILL
		lh s8,0(s7)
		lh s9,2(s7)
		lb t2,4(s7)
		li t3,E2_PROJ_STEP
		mul t2,t2,t3
		add s8,s8,t2
		lb t2,5(s7)
		mul t2,t2,t3
		add s9,s9,t2
		# E2_PROJ_PAREDE testa limites, paredes e pedras em uma chamada.
		mv a1,s8
		mv a2,s9
		call E2_PROJ_PAREDE
		bne a0,zero,E2_MP_KILL
		sh s8,0(s7)
		sh s9,2(s7)
		mv a1,s8
		mv a2,s9
		call E2_PROJ_HIT_PLAYER
		beq a0,zero,E2_MP_NEXT
		call E2_PLAYER_DAMAGE
E2_MP_KILL:
		sb zero,6(s7)
E2_MP_NEXT:
		addi s7,s7,E2_PROJ_SIZE
		addi s6,s6,-1
		bne s6,zero,E2_MP_LOOP
		mv ra,s10
		ret

#################################################
# E2_PROJ_PAREDE: verifica a caixa 12x12 do tiro
# contra os pixels vermelhos do mapa.
# a1 = x do projetil, a2 = y do projetil
# retorna a0 = 1 se tocar parede, 0 caso contrario
#################################################
E2_PROJ_PAREDE:
        blt a1,zero,E2_PP_SIM
        blt a2,zero,E2_PP_SIM
        li t0,308
        bgt a1,t0,E2_PP_SIM
        li t0,228
        bgt a2,t0,E2_PP_SIM
        la a0,EPC_MAPS
        la a5,EPC_ROWS
        li a6,1
        j PROJ_COLLISION_LOOKUP
E2_PROJ_PAREDE_LEGACY:
		la t0,CURRENT_MAP
		lw t0,0(t0)
		addi t0,t0,8			# pula cabecalho do mapa
		addi a1,a1,1			# margem interna da caixa
		addi a2,a2,1
		li t1,320
		mul t1,t1,a2
		add t0,t0,t1
		add t0,t0,a1			# canto superior esquerdo
		li t2,COR_PAREDE
		lbu t3,0(t0)			# superior esquerdo
		beq t3,t2,E2_PP_SIM
		lbu t3,10(t0)			# superior direito
		beq t3,t2,E2_PP_SIM
		li t1,3200			# 10 linhas abaixo
		add t0,t0,t1
		lbu t3,0(t0)			# inferior esquerdo
		beq t3,t2,E2_PP_SIM
		lbu t3,10(t0)			# inferior direito
		beq t3,t2,E2_PP_SIM
		addi a3,a1,11
		addi a4,a2,11
		j ROCK_BOX_BLOCKED
E2_PP_SIM:
		li a0,1
		ret

# a1/a2 = posicao do tiro; retorna a0=1 se sobrepoe ao corpo do jogador.
E2_PROJ_HIT_PLAYER:
		addi t1,a1,1			# tiro 12x12
		addi t2,t1,10
		addi t3,a2,1
		addi t4,t3,10
		la t0,CHAR_POS
		lh t5,0(t0)
		addi t5,t5,4			# esquerda jogador
		addi t6,t5,24
		bge t1,t6,E2_HIT_NO
		bge t5,t2,E2_HIT_NO
		lh t5,2(t0)
		addi t5,t5,8			# topo do corpo (evita acertar so os pes)
		addi t6,t5,32
		bge t3,t6,E2_HIT_NO
		bge t5,t4,E2_HIT_NO
		li a0,1
		ret
E2_HIT_NO:
		mv a0,zero
		ret

E2_PLAYER_DAMAGE:
		la t0,INVULN_TIMER
		lw t1,0(t0)
		bne t1,zero,E2_DAMAGE_END
		la t0,PLAYER_HP
		lw t1,0(t0)
		beq t1,zero,E2_DAMAGE_END
		addi t1,t1,-1
		sw t1,0(t0)
		la t0,INVULN_TIMER
		li t1,20
		sw t1,0(t0)
		j SFX_DANO
E2_DAMAGE_END:
		ret

ERASE_E2_PROJS:
		mv s10,ra
		la s7,E2_PROJS
		li s6,E2_PROJ_MAX
		slli s8,s0,2
E2_EP_LOOP:
		add t0,s7,s8
		lh a1,8(t0)
		blt a1,zero,E2_EP_NEXT
		lh a2,10(t0)
		la a0,inimigo_projetil
		mv a3,s0
		call CLEAR
		add t0,s7,s8
		li t1,-1
		sh t1,8(t0)
E2_EP_NEXT:
		addi s7,s7,E2_PROJ_SIZE
		addi s6,s6,-1
		bne s6,zero,E2_EP_LOOP
		mv ra,s10
		ret

DRAW_E2_PROJS:
		mv s10,ra
		la s7,E2_PROJS
		li s6,E2_PROJ_MAX
		slli s8,s0,2
E2_DP_LOOP:
		lbu t0,6(s7)
		beq t0,zero,E2_DP_NEXT
		lh a1,0(s7)
		lh a2,2(s7)
		la a0,inimigo_projetil
		mv a3,s0
		call PRINT
		add t0,s7,s8
		lw t1,0(s7)
		sw t1,8(t0)
E2_DP_NEXT:
		addi s7,s7,E2_PROJ_SIZE
		addi s6,s6,-1
		bne s6,zero,E2_DP_LOOP
		mv ra,s10
		ret

#################################################
CHECK_CONTACT:
        la t0,INVULN_TIMER
        lw t1,0(t0)
        beq t1,zero,CONTACT_CHECK
        addi t1,t1,-1
        sw t1,0(t0)
        ret
CONTACT_CHECK:
        # Mantem contato do perseguidor (atirador causa dano com seus tiros).
        la t0,CHAR_POS
        lh a1,0(t0)
        addi a1,a1,HB_X
        lh a2,2(t0)
        addi a2,a2,HB_Y
        addi a3,a1,24
        addi a4,a2,16
        li a5,1
        addi sp,sp,-16
        sw ra,12(sp)
        call FIND_HIT_ENEMY
        lw ra,12(sp)
        addi sp,sp,16
        beq a0,zero,CONTACT_END
        j E2_PLAYER_DAMAGE
CONTACT_END:
        ret

#################################################
#	MOVE: roda todo quadro. Para cada eixo	#
#	com timer > 0, calcula a nova posicao,	#
#	limita a tela e SO anda se a caixa dos	#
#	pes nao encostar em parede.		#
#	(um eixo por vez: assim ele desliza	#
#	ao longo da parede)			#
#	s2 = ra salvo, s3 = &CHAR_POS,		#
#	s4 = novo valor candidato		#
#################################################
MOVE:		mv s2,ra			# MOVE chama BLOQUEADO, entao guarda o ra
		la s3,CHAR_POS
        # Passo reto alterna 1 e 2; diagonal usa 1 em ambos os eixos.
        # Nenhum passo depende de quantos quadros foram desenhados.
        la t0,TIMER_X
        lbu t1,0(t0)
        la t0,TIMER_Y
        lbu t2,0(t0)
        or t0,t1,t2
        beq t0,zero,MOVE_FIM
        beq t1,zero,MOVE_STRAIGHT
        beq t2,zero,MOVE_STRAIGHT
        li t5,DIAG_STEP
        j MOVE_DIAG_READY
MOVE_STRAIGHT:
        la t0,DIAG_PHASE
        lbu t5,0(t0)
        xori t1,t5,1
        sb t1,0(t0)
        addi t5,t5,STEP
MOVE_DIAG_READY:
 
		# ---- eixo X ----
		la t1,TIMER_X
		lbu t2,0(t1)
		beq t2,zero,MOVE_Y		# timer zerado: nao anda em x
		addi t2,t2,-1
		sb t2,0(t1)			# gasta um quadro do timer
		la t1,DIR_X
		lb t2,0(t1)			# -1 ou 1 (lb: com sinal)
		mv t3,t5
MOVE_X_STEP:	mul t2,t2,t3			# deslocamento = direcao * passo
		lh t3,0(s3)
		add s4,t3,t2			# novo x
		bge s4,zero,MX_MAX
		mv s4,zero			# passou da esquerda: x = 0
MX_MAX:		li t4,MAX_X
		ble s4,t4,MX_TESTA
		mv s4,t4			# passou da direita: x = MAX_X
MX_TESTA:	mv a1,s4			# testa a caixa dos pes no novo x (y atual)
		lh a2,2(s3)
		call BLOQUEADO
		bne a0,zero,MOVE_Y		# parede: nao anda em x
		sh s4,0(s3)
 
		# ---- eixo Y ----
MOVE_Y:		la t1,TIMER_Y
		lbu t2,0(t1)
		beq t2,zero,MOVE_FIM		# timer zerado: nao anda em y
		addi t2,t2,-1
		sb t2,0(t1)
		la t1,DIR_Y
		lb t2,0(t1)
		mv t3,t5
MOVE_Y_STEP:	mul t2,t2,t3
		lh t3,2(s3)
		add s4,t3,t2			# novo y
		bge s4,zero,MY_MAX
		mv s4,zero			# passou do topo: y = 0
MY_MAX:		li t4,MAX_Y
		ble s4,t4,MY_TESTA
		mv s4,t4			# passou da base: y = MAX_Y
MY_TESTA:	lh a1,0(s3)			# testa a caixa dos pes no novo y (x atual)
		mv a2,s4
		call BLOQUEADO
		bne a0,zero,MOVE_FIM		# parede: nao anda em y
		sh s4,2(s3)
 
MOVE_FIM:	mv ra,s2
		ret
 
#################################################
#	BLOQUEADO: testa a caixa dos pes (24x16)#
#	do personagem contra o mapa		#
#	a1 = x do sprite, a2 = y do sprite	#
#	retorna a0 = 1 se algum dos 4 cantos	#
#	da caixa estiver sobre pixel de parede	#
#	(COR_PAREDE), 0 caso contrario		#
#################################################
BLOQUEADO:
        blt a1,zero,BLOQ_SIM
        blt a2,zero,BLOQ_SIM
        li t0,MAX_X
        bgt a1,t0,BLOQ_SIM
        li t0,MAX_Y
        bgt a2,t0,BLOQ_SIM
        la t0,CURRENT_ROOM
        lw t0,0(t0)
        addi t0,t0,-1
        slli t0,t0,3
        la t1,WALK_MAPS
        add t0,t0,t1
        lw t1,0(t0)
        la t2,CURRENT_MAP
        lw t2,0(t2)
        beq t1,t2,BLOQ_FAST_MAP
        la t0,WALK_MAP_UNLOCKED
        lw t1,0(t0)
        bne t1,t2,BLOQUEADO_LEGACY
BLOQ_FAST_MAP:
        lw t0,4(t0)             # ponteiro da tabela de linhas
        slli t1,a2,1
        add t0,t0,t1
        lhu t0,0(t0)            # id da linha deduplicada
        li t1,40
        mul t0,t0,t1
        la t1,WALK_ROWS
        add t0,t0,t1
        srli t1,a1,5
        slli t1,t1,2
        add t0,t0,t1
        lw t0,0(t0)
        andi t1,a1,31
        srl t0,t0,t1
        andi a0,t0,1
        ret
BLOQUEADO_LEGACY:
        mv a5,a1
		mv a6,a2
		la t0,CURRENT_MAP
		lw t0,0(t0)
		addi t0,t0,8			# pula o cabecalho
		addi a1,a1,HB_X			# x da caixa dos pes
		addi a2,a2,HB_Y			# y da caixa dos pes
		li t1,320
		mul t1,t1,a2
		add t0,t0,t1
		add t0,t0,a1			# t0 = pixel do canto superior esquerdo
		li t2,COR_PAREDE
 
		lbu t3,0(t0)			# superior esquerdo
		beq t3,t2,BLOQ_SIM
		lbu t3,23(t0)			# superior direito (largura 24 - 1)
		beq t3,t2,BLOQ_SIM
 
		li t1,4800			# 15 linhas * 320 (altura 16 - 1)
		add t0,t0,t1
		lbu t3,0(t0)			# inferior esquerdo
		beq t3,t2,BLOQ_SIM
		lbu t3,23(t0)			# inferior direito
		beq t3,t2,BLOQ_SIM
 
		mv a1,a5
		mv a2,a6
		j ROCK_BLOCKED
BLOQ_SIM:	li a0,1				# bloqueado
		ret
 
# ===== PROJETIL: INICIO =====
#################################################
#	FIRE_UPDATE: roda todo quadro. Se o	#
#	botao de tiro esta "segurado" (timer)	#
#	e o intervalo acabou, cria um projetil	#
#	no primeiro slot livre de PROJS.	#
#################################################
FIRE_UPDATE:	la t0,FIRE_CD
		lbu t1,0(t0)
		beq t1,zero,FU_CD_OK
		addi t1,t1,-1
		sb t1,0(t0)			# intervalo entre tiros diminui
FU_CD_OK:	la t2,FIRE_TIMER
		lbu t3,0(t2)
        la t1,ATTACK_ACTIVE
        sb t3,0(t1)             # guarda se havia tiro ativo neste passo
		beq t3,zero,FU_FIM		# botao de tiro nao esta segurado
		addi t3,t3,-1
		sb t3,0(t2)
		lbu t1,0(t0)
		bne t1,zero,FU_FIM		# ainda esperando o intervalo
 
		la t4,PROJS			# procura slot livre
		li t5,MAX_PROJ
FU_ACHA:	lbu t6,6(t4)			# ativo?
		beq t6,zero,FU_SPAWN
		addi t4,t4,PROJ_SIZE
		addi t5,t5,-1
		bne t5,zero,FU_ACHA
		ret				# sem slot livre: nao atira
 
FU_SPAWN:	la t0,CHAR_POS
		lh t1,0(t0)
		addi t1,t1,SPAWN_X
		sh t1,0(t4)			# x inicial
		lh t1,2(t0)
		addi t1,t1,SPAWN_Y
		sh t1,2(t4)			# y inicial
		la t0,FIRE_DX
		lb t1,0(t0)
		sb t1,4(t4)			# dx
		lb t1,1(t0)
		sb t1,5(t4)			# dy
		li t1,1
		sb t1,6(t4)			# ativo
		li t1,PROJ_LIFE
		sb t1,7(t4)			# vida
		la t0,FIRE_CD
		li t1,FIRE_CD_FRAMES
		sb t1,0(t0)			# reinicia o intervalo
		j SFX_TIRO
FU_FIM:		ret
 
#################################################
#	MOVE_PROJ: move cada projetil ativo	#
#	PROJ_STEP pixels. O projetil some se:	#
#	 - acabar o alcance (vida)		#
#	 - a caixa dele tocar parede		#
#	 - acertar o inimigo (causa dano)	#
#	s6 = contador, s7 = ponteiro,		#
#	s8/s9 = x/y candidatos, s10 = ra	#
#################################################
MOVE_PROJ:	mv s10,ra
		la s7,PROJS
		li s6,MAX_PROJ
MP_LOOP:	lbu t0,6(s7)
		beq t0,zero,MP_PROX		# slot livre
		lbu t1,7(s7)
		addi t1,t1,-1
		sb t1,7(s7)
		beq t1,zero,MP_MORRE		# acabou o alcance
 
		li t3,PROJ_STEP
		lb t2,4(s7)			# dx
		mul t2,t2,t3
		lh s8,0(s7)
		add s8,s8,t2			# novo x
		lb t2,5(s7)			# dy
		mul t2,t2,t3
		lh s9,2(s7)
		add s9,s9,t2			# novo y
 
		mv a1,s8
		mv a2,s9
		call PROJ_PAREDE
		bne a0,zero,MP_MORRE		# bateu na parede
		sh s8,0(s7)
		sh s9,2(s7)
 
		mv a1,s8
		mv a2,s9
        call HIT_ROOM_ENEMY
        beq a0,zero,MP_PROX
MP_MORRE:	sb zero,6(s7)			# desativa (a posicao antiga e apagada no desenho)
MP_PROX:	addi s7,s7,PROJ_SIZE
		addi s6,s6,-1
		bne s6,zero,MP_LOOP
		mv ra,s10
		ret
 
#################################################
#	PROJ_PAREDE: testa os 4 cantos da caixa	#
#	do projetil contra o mapa		#
#	a1 = x do sprite, a2 = y do sprite	#
#	retorna a0 = 1 se tocar parede		#
#################################################
PROJ_PAREDE:	blt a1,zero,PP_SIM
		blt a2,zero,PP_SIM
		li t0,311
		bgt a1,t0,PP_SIM
		li t0,231
		bgt a2,t0,PP_SIM
        la a0,PC_MAPS
        la a5,PC_ROWS
        li a6,0
        j PROJ_COLLISION_LOOKUP
PROJ_PAREDE_LEGACY:
		la t0,CURRENT_MAP
		lw t0,0(t0)
		addi t0,t0,8
		addi a1,a1,PH_X
		addi a2,a2,PH_Y
		li t1,320
		mul t1,t1,a2
		add t0,t0,t1
		add t0,t0,a1			# canto superior esquerdo da caixa
		li t2,COR_PAREDE
 
		lbu t3,0(t0)
		beq t3,t2,PP_SIM
		lbu t3,PH_DX(t0)		# superior direito
		beq t3,t2,PP_SIM
		li t1,PH_DY
		add t0,t0,t1
		lbu t3,0(t0)			# inferior esquerdo
		beq t3,t2,PP_SIM
		lbu t3,PH_DX(t0)		# inferior direito
		beq t3,t2,PP_SIM
		addi a3,a1,PH_W
		addi a4,a2,PH_H
		j ROCK_BOX_BLOCKED
PP_SIM:		li a0,1
		ret

# Bit de colisao pre-calculado. Mesmos quatro cantos + AABB das pedras.
PROJ_COLLISION_LOOKUP:
        la t0,CURRENT_ROOM
        lw t0,0(t0)
        addi t0,t0,-1
        slli t0,t0,3
        add t0,t0,a0
        lw t1,0(t0)
        la t2,CURRENT_MAP
        lw t2,0(t2)
        beq t1,t2,PCL_MAP
        addi t0,a0,40
        lw t1,0(t0)
        beq t1,t2,PCL_MAP
        beq a6,zero,PCL_PLAYER_LEGACY
        j E2_PROJ_PAREDE_LEGACY
PCL_PLAYER_LEGACY:
        j PROJ_PAREDE_LEGACY
PCL_MAP:
        lw t0,4(t0)
        slli t1,a2,1
        add t0,t0,t1
        lhu t0,0(t0)
        li t1,40
        mul t0,t0,t1
        add t0,t0,a5
        srli t1,a1,5
        slli t1,t1,2
        add t0,t0,t1
        lw t0,0(t0)
        andi t1,a1,31
        srl t0,t0,t1
        andi a0,t0,1
        ret
 
#################################################
#	ERASE_PROJS: restaura o fundo onde cada	#
#	projetil foi desenhado NESTE frame	#
#	(s0 = frame). Usa o CLEAR.		#
#################################################
ERASE_PROJS:	mv s10,ra
		la s7,PROJS
		li s6,MAX_PROJ
		slli s8,s0,2			# 0 (frame 0) ou 4 (frame 1)
EP_LOOP:	add t0,s7,s8
		lh a1,8(t0)			# ultima x neste frame
		blt a1,zero,EP_PROX		# -1: nada desenhado
		lh a2,10(t0)
		la a0,proj_cima			# so usa largura/altura (os 4 sprites sao 9x9)
		mv a3,s0
		call CLEAR
		add t0,s7,s8
		li t1,-1
		sh t1,8(t0)			# marca como apagado
EP_PROX:	addi s7,s7,PROJ_SIZE
		addi s6,s6,-1
		bne s6,zero,EP_LOOP
		mv ra,s10
		ret
 
#################################################
#	DRAW_PROJS: desenha cada projetil ativo	#
#	no frame s0, girado conforme a direcao	#
#	do tiro, e guarda a posicao desenhada	#
#################################################
DRAW_PROJS:	mv s10,ra
		la s7,PROJS
		li s6,MAX_PROJ
		slli s8,s0,2
DP_LOOP:	lbu t0,6(s7)
		beq t0,zero,DP_PROX
		lh a1,0(s7)
		lh a2,2(s7)
		# escolhe o sprite pela direcao do tiro (o original aponta para cima)
		lb t2,4(s7)			# dx
		lb t3,5(s7)			# dy
		la a0,proj_cima
		blt t3,zero,DP_DESENHA		# dy < 0: cima
		la a0,proj_baixo
		bgt t3,zero,DP_DESENHA		# dy > 0: baixo
		la a0,proj_dir
		bgt t2,zero,DP_DESENHA		# dx > 0: direita
		la a0,proj_esq			# dx < 0: esquerda
DP_DESENHA:	mv a3,s0
		call PRINT
		add t0,s7,s8
		lw t1,0(s7)			# x e y juntos
		sw t1,8(t0)			# lembra a posicao desenhada neste frame
DP_PROX:	addi s7,s7,PROJ_SIZE
		addi s6,s6,-1
		bne s6,zero,DP_LOOP
		mv ra,s10
		ret
# ===== PROJETIL: FIM =====
 
#################################################
# ROOM_CHECK: troca de sala ao atravessar portas.
# A topologia e: 1 -> 2 -> 3; sala 4 abaixo da 3;
# sala 5 a direita da 3 (porta exige chave).
#################################################
ROOM_CHECK:
		addi sp,sp,-16
		sw ra,12(sp)
		la t0,ROOM_CHANGED
		lw t1,0(t0)
		sw zero,0(t0)
		beq t1,zero,RC_CHECK_POS
		li a3,0
		call DRAW_MAP
		li a3,1
		call DRAW_MAP
RC_CHECK_POS:
		la t0,CURRENT_ROOM
		lw t1,0(t0)
		la t2,CHAR_POS
		lh t3,0(t2)              # x
		lh t4,2(t2)              # y
		# Sala 1: saida direita para sala 2.
		li t5,1
		bne t1,t5,RC_ROOM2
		li t5,280
		blt t3,t5,RC_END
		li t1,2
		li t3,24
		li t4,98
		j RC_SET
RC_ROOM2:
		li t5,2
		bne t1,t5,RC_ROOM3
		li t5,4
		bgt t3,t5,RC2_RIGHT
		li t1,1
		li t3,264
		li t4,98
		j RC_SET
RC2_RIGHT:
		li t5,280
		blt t3,t5,RC_END
		li t1,3
		li t3,24
		li t4,88              # pes acima da pedra (48,136) na entrada
		j RC_SET
RC_ROOM3:
		li t5,3
		bne t1,t5,RC_ROOM4
		li t5,4
		bgt t3,t5,RC3_RIGHT
		li t1,2
		li t3,264
		li t4,98
		j RC_SET
RC3_RIGHT:
        li t5,287
        blt t3,t5,RC3_DOWN
        li t5,78
        blt t4,t5,RC3_DOWN
        li t5,90
        bgt t4,t5,RC3_DOWN
        la t0,DOOR_UNLOCKED
        lw t5,0(t0)
        beq t5,zero,RC3_DOWN
        la t0,SPRITE_DIR
        lbu t5,0(t0)
        li t6,2
        bne t5,t6,RC3_DOWN
        la t0,DIR_X
        lb t5,0(t0)
        li t6,1
        bne t5,t6,RC3_DOWN
        la t0,TIMER_X
        lbu t5,0(t0)
        beq t5,zero,RC3_DOWN
        li t1,5
        li t3,24
        li t4,84
        j RC_SET
RC3_DOWN:
		# Passagem secreta inferior para a Sala 4:
		# so permite atravessar se a parede marcada foi explodida (SECRET_OPEN == 1)
		la t0,SECRET_OPEN
		lw t5,0(t0)
		beq t5,zero,RC_END
        # Abertura visivel x=141..179. Exige pes dentro da passagem,
        # junto da extremidade inferior e intencao de andar para baixo.
        li t5,137
        blt t3,t5,RC_END
        li t5,152
        bgt t3,t5,RC_END
        li t5,181
        blt t4,t5,RC_END
        la t0,SPRITE_DIR         # ultima tecla de caminhada deve ser S
        lbu t5,0(t0)
        bne t5,zero,RC_END
        la t0,DIR_Y
        lb t5,0(t0)
        li t6,1
        bne t5,t6,RC_END
        la t0,TIMER_Y
        lbu t5,0(t0)
        beq t5,zero,RC_END
		li t1,4
		li t3,144
		li t4,48
		j RC_SET
RC_ROOM4:
		li t5,4
		bne t1,t5,RC_ROOM5
		li t5,44			# encostou na saida superior da sala 4
		bgt t4,t5,RC_END
		li t1,3
		li t3,144
		li t4,144
		j RC_SET
RC_ROOM5:
        li t5,5
        bne t1,t5,RC_END
        li t5,1
        bgt t3,t5,RC_END
        li t5,78
        blt t4,t5,RC_END
        li t5,90
        bgt t4,t5,RC_END
        la t0,SPRITE_DIR
        lbu t5,0(t0)
        li t6,3
        bne t5,t6,RC_END
        la t0,DIR_X
        lb t5,0(t0)
        li t6,-1
        bne t5,t6,RC_END
        la t0,TIMER_X
        lbu t5,0(t0)
        beq t5,zero,RC_END
        li t1,3
        li t3,264
        li t4,84
        j RC_SET
# Atalho V: prepara combate demonstrativo e reutiliza a transicao normal.
DEV_TELEPORT_BOSS:
        la t0,DEV_TELEPORTED
        lw t1,0(t0)
        beq t1,zero,DEV_TELEPORT_START
        la t0,CURRENT_ROOM
        lw t1,0(t0)
        li t2,5
        bne t1,t2,DEV_TELEPORT_START
        # Uma vez na sala por V, repeticao nao reinicia a luta.
        # Continua drenando a fila do teclado normalmente.
        j KEY2_READ
DEV_TELEPORT_START:
        la t0,DEV_TELEPORTED
        li t1,1
        sw t1,0(t0)
        addi sp,sp,-16
        sw ra,12(sp)
        li t0,1
        la t1,BOSS_HP
        sw t0,0(t1)
        la t1,BOSS_ENRAGED
        sw t0,0(t1)
        la t1,DOOR_UNLOCKED
        sw t0,0(t1)
        la t1,SECRET_OPEN
        sw t0,0(t1)
        la t1,KEY_COLLECTED
        sw t0,0(t1)
        la t1,HAS_KEY
        sw zero,0(t1)
        la t1,BOSS_INVULN
        sw zero,0(t1)
        la t1,BOSS_MODE
        sw zero,0(t1)
        la t1,BOSS_PHASE_LEFT
        li t0,BOSS_PHASE_TICKS
        sw t0,0(t1)
        la t1,BOSS_SHOT_LEFT
        li t0,24
        sw t0,0(t1)
        la t1,BOSS_POS
        li t0,208
        sh t0,0(t1)
        li t0,72
        sh t0,2(t1)
        la t1,DIR_X
        sb zero,0(t1)
        sb zero,1(t1)
        sb zero,2(t1)
        sb zero,3(t1)
        la t1,SPRITE_DIR
        li t0,2
        sb t0,0(t1)
        la t1,FIRE_DX
        sb zero,0(t1)
        sb zero,1(t1)
        sb zero,2(t1)
        sb zero,3(t1)
        sb zero,4(t1)
        la t1,BOMB_ACTIVE
        sw zero,0(t1)
        la t1,EXP_TIMER
        sw zero,0(t1)
        la t1,SECRET_PENDING
        sw zero,0(t1)
        la t1,ROOM_CHANGED
        sw zero,0(t1)
        li t1,5
        la t2,CHAR_POS
        li t3,24
        li t4,84
RC_SET:
		# Atualiza ID da sala e escolhe seus mapas de colisao/imagem.
		la t0,CURRENT_ROOM
		sw t1,0(t0)
        li t5,5
        beq t1,t5,RC_SET5
        la t0,DEV_TELEPORTED
        sw zero,0(t0)
		li t5,1
		beq t1,t5,RC_SET1
		li t5,2
		beq t1,t5,RC_SET2
		li t5,3
		beq t1,t5,RC_SET3
		li t5,4
		beq t1,t5,RC_SET4
		j RC_SET5
RC_SET1:
		la t0,CURRENT_MAP
		la t5,room1_collision
		sw t5,0(t0)
		la t0,CURRENT_GFX
		la t5,spawn_gfx
		sw t5,0(t0)
		j RC_SPAWN
RC_SET2:
		la t0,CURRENT_MAP
		la t5,room2_collision
		sw t5,0(t0)
		la t0,CURRENT_GFX
		la t5,second_gfx
		sw t5,0(t0)
		j RC_SPAWN
RC_SET3:
		la t0,CURRENT_MAP
		la t5,room3_collision
		la t6,DOOR_UNLOCKED
		lw t6,0(t6)
		beq t6,zero,RC3_LOCK_MAP
		la t5,room3_unlocked_collision
RC3_LOCK_MAP:
		sw t5,0(t0)
		la t0,CURRENT_GFX
		la t5,third_locked_gfx
		la t6,DOOR_UNLOCKED
		lw t6,0(t6)
		bne t6,zero,RC3_OPEN_GFX
		la t6,SECRET_OPEN
		lw t6,0(t6)
		beq t6,zero,RC3_GFX_STORE
		la t5,third_secret_gfx
		j RC3_GFX_STORE
RC3_OPEN_GFX:
		la t5,third_open_gfx
RC3_GFX_STORE:
		sw t5,0(t0)
		j RC_SPAWN
RC_SET4:
		la t0,CURRENT_MAP
		la t5,room4_collision
		sw t5,0(t0)
		la t0,CURRENT_GFX
		la t5,fourth_gfx
		la t6,KEY_COLLECTED
		lw t6,0(t6)
		beq t6,zero,RC4_GFX_STORE
		la t5,fourth_keyless_gfx
RC4_GFX_STORE:
		sw t5,0(t0)
		j RC_SPAWN
RC_SET5:
		la t0,CURRENT_MAP
		la t5,room5_collision
		sw t5,0(t0)
		la t0,CURRENT_GFX
		la t5,room5_final_gfx
		sw t5,0(t0)
RC_SPAWN:
		sh t3,0(t2)
		sh t4,2(t2)
		# Sincroniza as duas posicoes anteriores para nao deixar rastros.
		la t0,LAST_POS
		sh t3,0(t0)
		sh t4,2(t0)
		sh t3,4(t0)
		sh t4,6(t0)
		call RESET_ROOM_DRAW_STATE	# mantem HP/posicao dos inimigos por sala
		# Redesenha o fundo nos dois buffers.
		li a3,0
		call DRAW_MAP
		li a3,1
		call DRAW_MAP
RC_END:
		lw ra,12(sp)
		addi sp,sp,16
		ret

# Abre a passagem secreta da sala 3 quando a bomba explode no X.
OPEN_SECRET_PASSAGE:
		addi sp,sp,-16
		sw ra,12(sp)
		li t0,1
		la t1,SECRET_OPEN
		sw t0,0(t1)

		# Sem log de console: evita falha de I/O no FPGRARS grafico.

		la t1,CURRENT_ROOM
		lw t2,0(t1)
		li t3,3
		bne t2,t3,OSP_END
		la t1,CURRENT_GFX
		la t2,third_secret_gfx
		la t3,DOOR_UNLOCKED
		lw t3,0(t3)
		beq t3,zero,OSP_STORE
		la t2,third_open_gfx
OSP_STORE:
		sw t2,0(t1)
		li a3,0
		call DRAW_MAP
		li a3,1
		call DRAW_MAP
OSP_END:
		lw ra,12(sp)
		addi sp,sp,16
		ret

#################################################
#	DRAW_MAP: copia a imagem 'mapa' inteira	#
#	para um frame do bitmap display		#
#	a3 = frame (0 ou 1)			#
#################################################
DRAW_MAP:
        # Troca de fundo pode ser muito cara no simulador. Nao transformar
        # espera de carregamento em passos acumulados apos a transicao.
        la t0,SIM_CLOCK_READY
        sw zero,0(t0)
        la t0,SIM_TICKS_LEFT
        li t1,1
        sw t1,0(t0)
        la t0,SCENE_OLD0
        li t1,384
        mul t1,t1,a3
        add t0,t0,t1
        li t1,24
MAP_SCENE_RESET:
        sw zero,0(t0)
        addi t0,t0,16
        addi t1,t1,-1
        bne t1,zero,MAP_SCENE_RESET
        la t0,LAST_PLAYER_SPRITE
        slli t1,a3,2
        add t0,t0,t1
        sw zero,0(t0)
        la t0,HUD_CACHE
        slli t1,a3,2
        add t0,t0,t1
        li t1,-1
        sw t1,0(t0)
        li t0,0xFF0
		add t0,t0,a3
		slli t0,t0,20			# endereco base do frame
		la t1,CURRENT_GFX
		lw t1,0(t1)
		li t2,19200			# 320*240 / 4 palavras
DRAW_MAP_LOOP:
        lw t3,0(t1)
        sw t3,0(t0)
        lw t3,4(t1)
        sw t3,4(t0)
        lw t3,8(t1)
        sw t3,8(t0)
        lw t3,12(t1)
        sw t3,12(t0)
        lw t3,16(t1)
        sw t3,16(t0)
        lw t3,20(t1)
        sw t3,20(t0)
        lw t3,24(t1)
        sw t3,24(t0)
        lw t3,28(t1)
        sw t3,28(t0)
        addi t0,t0,32
        addi t1,t1,32
        addi t2,t2,-8
        bne t2,zero,DRAW_MAP_LOOP
		ret
 
#################################################
#	PRINT: desenha a imagem (byte a byte,	#
#	pulando pixels com a cor 199)		#
#	a0 = endereco imagem			#
#	a1 = x					#
#	a2 = y					#
#	a3 = frame (0 ou 1)			#
#################################################
#	t0 = endereco no bitmap display		#
#	t1 = endereco do pixel na imagem	#
#	t2 = contador de linha			#
#	t3 = contador de coluna			#
#	t4 = largura   t5 = altura		#
#	t6 = pixel atual   a4 = cor 199		#
#################################################
PRINT:
        li t1,HUD_Y_MAX
        bge a2,t1,PRINT_FIND_START
        li t1,200
        bge a1,t1,PRINT_FIND_START
        la t0,HUD_CACHE
        slli t1,a3,2
        add t0,t0,t1
        li t1,-1
        sw t1,0(t0)
PRINT_FIND_START:
        la t0,FAST_SPRITES
FP_FIND:
        lw t1,0(t0)
        beq t1,zero,PRINT_FALLBACK
        beq t1,a0,FP_FOUND
        addi t0,t0,8
        j FP_FIND
FP_FOUND:
        lw t1,4(t0)
        andi t0,a1,3
        slli t0,t0,2
        add t1,t1,t0
        lw t1,0(t1)
        lw t2,0(t1)             # quantidade de sw
        lw t5,4(t1)             # quantidade de sb
        addi t1,t1,8
        slli t2,t2,3
        add t2,t1,t2            # fim dos comandos sw
        slli t5,t5,3
        add t5,t2,t5            # fim dos comandos sb
        li t0,0xFF0
        add t0,t0,a3
        slli t0,t0,20
        li t3,320
        mul t3,t3,a2
        add t0,t0,t3
        add t0,t0,a1
        beq t1,t2,FP_BYTE_BEGIN
        sub a4,t2,t1
        andi a4,a4,31
        sub a4,t2,a4
        beq t1,a4,FP_WORD_TAIL
FP_WORD_BATCH:
        lw t3,0(t1)
        lw t4,4(t1)
        add t3,t0,t3
        sw t4,0(t3)
        lw t3,8(t1)
        lw t4,12(t1)
        add t3,t0,t3
        sw t4,0(t3)
        lw t3,16(t1)
        lw t4,20(t1)
        add t3,t0,t3
        sw t4,0(t3)
        lw t3,24(t1)
        lw t4,28(t1)
        add t3,t0,t3
        sw t4,0(t3)
        addi t1,t1,32
        bne t1,a4,FP_WORD_BATCH
FP_WORD_TAIL:
        beq t1,t2,FP_BYTE_BEGIN
FP_WORD_LOOP:
        lw t3,0(t1)
        lw t4,4(t1)
        add t3,t0,t3
        sw t4,0(t3)
        addi t1,t1,8
        bne t1,t2,FP_WORD_LOOP
FP_BYTE_BEGIN:
        beq t1,t5,FP_END
        sub a4,t5,t1
        andi a4,a4,31
        sub a4,t5,a4
        beq t1,a4,FP_BYTE_TAIL
FP_BYTE_BATCH:
        lw t3,0(t1)
        lw t4,4(t1)
        add t3,t0,t3
        sb t4,0(t3)
        lw t3,8(t1)
        lw t4,12(t1)
        add t3,t0,t3
        sb t4,0(t3)
        lw t3,16(t1)
        lw t4,20(t1)
        add t3,t0,t3
        sb t4,0(t3)
        lw t3,24(t1)
        lw t4,28(t1)
        add t3,t0,t3
        sb t4,0(t3)
        addi t1,t1,32
        bne t1,a4,FP_BYTE_BATCH
FP_BYTE_TAIL:
        beq t1,t5,FP_END
FP_BYTE_LOOP:
        lw t3,0(t1)
        lw t4,4(t1)
        add t3,t0,t3
        sb t4,0(t3)
        addi t1,t1,8
        bne t1,t5,FP_BYTE_LOOP
FP_END:
        ret

# Fallback para sprites novos ainda sem tabela de comandos.
PRINT_FALLBACK:		li t0,0xFF0
		add t0,t0,a3			# 0xFF0 ou 0xFF1
		slli t0,t0,20			# 0xFF000000 ou 0xFF100000
		add t0,t0,a1			# + x
		li t1,320
		mul t1,t1,a2
		add t0,t0,t1			# + 320*y
 
		lw t4,0(a0)			# largura
		lw t5,4(a0)			# altura
		addi t1,a0,8			# pula o cabecalho
		li a4,199			# cor transparente
		mv t2,zero
 
PRINT_LINHA:	mv t3,zero
PRINT_COLUNA:	lbu t6,0(t1)			# 1 pixel (lbu: sem sinal!)
		beq t6,a4,PRINT_PROX		# transparente: nao desenha
		sb t6,0(t0)
PRINT_PROX:	addi t0,t0,1
		addi t1,t1,1
		addi t3,t3,1
		blt t3,t4,PRINT_COLUNA
 
		addi t0,t0,320
		sub t0,t0,t4			# vai para o inicio da proxima linha
		addi t2,t2,1
		blt t2,t5,PRINT_LINHA
		ret
 
#################################################
#	CLEAR: restaura o fundo (mapa) num	#
#	retangulo do tamanho da imagem em a0	#
#	a0 = imagem (so usa largura/altura)	#
#	a1 = x, a2 = y, a3 = frame		#
#################################################
CLEAR:
        li t1,HUD_Y_MAX
        bge a2,t1,CLEAR_START
        li t1,200
        bge a1,t1,CLEAR_START
        la t0,HUD_CACHE
        slli t1,a3,2
        add t0,t0,t1
        li t1,-1
        sw t1,0(t0)
CLEAR_START:
        # Expande a caixa ate os limites de palavra (4 px).
        # Seguro: todos os elementos dinamicos sao apagados antes de redesenhar.
        andi t3,a1,3
        sub a4,a1,t3            # x alinhado, preserva a1/a2
        lw t4,0(a0)
        add t4,t4,t3
        addi t4,t4,3
        srli t4,t4,2            # palavras por linha
        lw t5,4(a0)             # altura
        li t0,0xFF0
        add t0,t0,a3
        slli t0,t0,20
        li t1,320
        mul t1,t1,a2
        add t1,t1,a4
        add t0,t0,t1
        la t6,CURRENT_GFX
        lw t6,0(t6)
        add t6,t6,t1
        slli t1,t4,2
        li a4,320
        sub a4,a4,t1            # avanco apos cada linha
CLEAR_WORD_ROW:
        mv t3,t4
CLEAR_WORD_LOOP:
        lw t2,0(t6)
        sw t2,0(t0)
        addi t6,t6,4
        addi t0,t0,4
        addi t3,t3,-1
        bne t3,zero,CLEAR_WORD_LOOP
        add t0,t0,a4
        add t6,t6,a4
        addi t5,t5,-1
        bne t5,zero,CLEAR_WORD_ROW
        ret

# Apaga apenas palavras que receberam pixels opacos do sprite anterior.
# Todos os atores sao apagados antes de redesenhar, preservando Y-sort.
CLEAR_SPRITE:
        li t1,HUD_Y_MAX
        bge a2,t1,CS_FIND_START
        li t1,200
        bge a1,t1,CS_FIND_START
        la t0,HUD_CACHE
        slli t1,a3,2
        add t0,t0,t1
        li t1,-1
        sw t1,0(t0)
CS_FIND_START:
        la t0,FAST_SPRITES
CS_FIND:
        lw t1,0(t0)
        beq t1,zero,CLEAR_START
        beq t1,a0,CS_FOUND
        addi t0,t0,8
        j CS_FIND
CS_FOUND:
        lw t1,4(t0)
        andi t3,a1,3
        slli t2,t3,2
        add t1,t1,t2
        lw t1,0(t1)
        lw t2,0(t1)
        lw t4,4(t1)
        add t2,t2,t4
        slli t2,t2,3
        addi t1,t1,8
        add t1,t1,t2          # lista de palavras a restaurar
        lw t2,0(t1)
        addi t1,t1,4
        slli t2,t2,2
        add t2,t1,t2          # fim da lista
        beq t1,t2,CS_END
        li t0,320
        mul t0,t0,a2
        add t0,t0,a1
        sub t0,t0,t3          # inicio de palavra alinhada
        la t6,CURRENT_GFX
        lw t6,0(t6)
        add t6,t6,t0
        li t4,0xFF0
        add t4,t4,a3
        slli t4,t4,20
        add t0,t0,t4
        sub a4,t2,t1
        andi a4,a4,15
        sub a4,t2,a4
        beq t1,a4,CS_TAIL
CS_BATCH:
        lw t3,0(t1)
        add t4,t6,t3
        lw t4,0(t4)
        add t5,t0,t3
        sw t4,0(t5)
        lw t3,4(t1)
        add t4,t6,t3
        lw t4,0(t4)
        add t5,t0,t3
        sw t4,0(t5)
        lw t3,8(t1)
        add t4,t6,t3
        lw t4,0(t4)
        add t5,t0,t3
        sw t4,0(t5)
        lw t3,12(t1)
        add t4,t6,t3
        lw t4,0(t4)
        add t5,t0,t3
        sw t4,0(t5)
        addi t1,t1,16
        bne t1,a4,CS_BATCH
CS_TAIL:
        beq t1,t2,CS_END
CS_LOOP:
        lw t3,0(t1)
        add t4,t6,t3
        lw t4,0(t4)
        add t5,t0,t3
        sw t4,0(t5)
        addi t1,t1,4
        bne t1,t2,CS_LOOP
CS_END:
        ret

.data
.include "char.s"
.include "char_ataque.s"
.include "boss_sprite.s"
.include "proj.s"
.include "inimigo_1.s"
.include "inimigo_2.s"
.include "inimigo_projetil.s"
# mapa.s preservado como arquivo legado; nao e usado por nenhuma sala.
.include "rooms.s"
.include "audio.s"

.include "inimigos_salas.s"

.include "rotas_salas.s"
.include "walk_collision.s"
.include "sprites_rapidos.s"

.data
.include "utilizaveis_sprites.s"
.include "hud_sprites.s"
.include "hud_utilizaveis.s"
.include "render_incremental.s"
.include "boss_logic.s"

.include "telas_sprites.s"
.include "game_screens.s"

.include "boss_hud.s"

.include "proj_collision.s"

.include "boss_death_sprite.s"
