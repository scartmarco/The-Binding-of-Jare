# The Binding of Jare — Documentação técnica

**Versão:** V32  
**Disciplina:** Introdução aos Sistemas Computacionais (ISC — CIC0003)  
**Instituição:** Universidade de Brasília (UnB) — Bacharelado em Ciência da Computação, 1º semestre, 2026.2  
**Professor:** Marcus Vinícius Lamar  
**Tecnologia:** Assembly RISC-V (RV32IM), FPGRARS e ferramentas auxiliares em Python

[Voltar ao README](../README.md)

## 1. Contexto e objetivos

The Binding of Jare é um jogo acadêmico de ação e exploração de salas, inspirado nas mecânicas de *The Binding of Isaac*. O projeto tem como objetivo implementar um ciclo completo de gameplay diretamente em Assembly RISC-V: entrada de dados, simulação, combate, progressão, renderização, áudio e reinicialização da partida. Não utiliza uma engine de jogos.

A disciplina ISC apresenta fundamentos de representação e processamento de dados, circuitos digitais e organização de computadores. O projeto aplica esses conhecimentos no nível do software, utilizando um simulador para executar instruções, manipular memória e acessar periféricos.

| Fundamento computacional | Aplicação no projeto |
| --- | --- |
| Representação de dados | Pixels de oito bits, máscaras de colisão, sprites e compactação de imagens |
| Arquitetura RISC-V | Registradores, instruções aritméticas e lógicas, saltos, chamadas e acesso à memória |
| Estruturas de dados | Registros de tamanho fixo, pools e tabelas pré-calculadas |
| Entrada e saída | Teclado e vídeo por MMIO; temporização e som por chamadas de ambiente |
| Algoritmos e otimização | BFS, descarte de regiões estáticas e desacoplamento da simulação e do desenho |

## 2. Arquitetura do sistema

O programa tem como ponto de entrada [`MAIN_V32.asm`](../MAIN_V32.asm), que reúne os módulos Assembly por diretivas `.include`. Há uma separação funcional entre simulação, renderização, controle de entidades, telas e áudio. Os scripts Python são utilizados exclusivamente para gerar dados offline.

```mermaid
flowchart TD
    K["Teclado (MMIO)"] --> L["Laço principal"]
    T["Relógio (ecall 30)"] --> L
    L --> W["Movimento, IA, combate e progressão"]
    W --> S["Estado da partida"]
    D["Mapas, sprites e tabelas"] --> W
    D --> R["Renderização incremental"]
    S --> R
    R --> F["Framebuffers (MMIO)"]
    S --> G["Resultado e telas"]
    G --> N["Menu e nova partida"]
    N --> L
    L --> A["Áudio MIDI"]
```

### 2.1 Organização dos módulos

| Módulo | Função |
| --- | --- |
| [MAIN_V32.asm](../MAIN_V32.asm) | Estado central, laço principal, entrada, movimentação, colisões, projéteis, salas e bombas |
| [inimigos_salas.s](../inimigos_salas.s) | Dados de inimigos e obstáculos, movimentação, navegação e dano |
| [boss_logic.s](../boss_logic.s) | Comportamento e fases do chefe |
| [render_incremental.s](../render_incremental.s) | Composição e atualização incremental da cena |
| [game_screens.s](../game_screens.s) | Menu, telas de resultado, animação final e reinicialização |
| [hud_utilizaveis.s](../hud_utilizaveis.s) | Itens, explosão e interface |
| [audio.s](../audio.s) | Música e efeitos sonoros |
| [rooms.s](../rooms.s) e módulos de sprites | Recursos gráficos, mapas e dados de colisão |

As representações geradas são incluídas diretamente no programa. Não há necessidade de carregar os BMPs nem executar os scripts Python durante a partida.

### 2.2 Entrada e saída mapeadas em memória

MMIO (*Memory-Mapped Input/Output*) consiste em acessar registradores de periféricos por endereços de memória definidos pelo ambiente de execução.

| Endereço | Função |
| --- | --- |
| `0xFF000000` | Base do framebuffer 0 |
| `0xFF100000` | Base do framebuffer 1 |
| `0xFF200000` | Controle do teclado; bit 0 indica dado disponível |
| `0xFF200004` | Dados do teclado |
| `0xFF200604` | Seleção do framebuffer exibido |

As chamadas de ambiente (`ecall`) utilizam o registrador `a7` para selecionar serviços: 30 para leitura de tempo em milissegundos, 32 para espera e 31 para reprodução MIDI não bloqueante. Esses serviços e endereços são específicos do ambiente FPGRARS.

## 3. Simulação e controle de estado

O laço principal utiliza passos lógicos fixos de **16 ms**, com atualização dos principais sistemas do mundo a cada dois passos (**32 ms**). A renderização ocorre após os passos de simulação pendentes. Isso separa a progressão da lógica do custo de desenhar a cena.

A rotina `SIM_PLAN` calcula o número de passos a executar a partir do relógio do simulador. O limite de quatro passos por iteração restringe o processamento acumulado após atrasos. A taxa nominal é de 62,5 passos lógicos e 31,25 atualizações de mundo por segundo; esses valores não representam FPS medidos.

```text
GAME_LOOP
    Ler o relógio e calcular os passos pendentes
    Para cada passo:
        Processar novos eventos de teclado no último passo pendente
        Mover o jogador e verificar transições de sala
        A cada atualização do mundo:
            Atualizar bombas, inimigos, projéteis e colisões de contato
        Verificar vitória ou derrota
    Renderizar o estado final no outro framebuffer
    Apresentar a imagem e atualizar a música
    Repetir
```

O fluxo é organizado em quatro estados: menu, partida, vitória e derrota. As telas de resultado aguardam Enter ou Espaço; a confirmação retorna ao menu e uma segunda confirmação inicia uma nova partida.

`GAME_RESTORE` inicializa explicitamente os estados mutáveis: vida e posição do jogador, inventário, inimigos, chefe, projéteis, temporizadores, passagem secreta, porta, HUD, áudio e histórico gráfico. `GAME_START` reconstrói o estado visual nos dois framebuffers. Essa separação permite partidas consecutivas sem fechar o simulador.

## 4. Movimentação, colisões e combate

### 4.1 Entrada e movimentação

A rotina `KEY2` consulta o teclado e mantém direções e temporizadores de entrada. W/A/S/D controlam a movimentação, enquanto I/J/K/L controlam os disparos de forma independente.

`MOVE` atualiza as coordenadas X e Y separadamente, verificando a validade de cada posição candidata. Na movimentação retilínea, alterna passos de um e dois pixels; na diagonal, utiliza um pixel por eixo. A rotina `SELECT_PLAYER_SPRITE` seleciona a representação gráfica de acordo com caminhada e ataque.

### 4.2 Colisões

O jogador utiliza uma caixa de colisão dos pés de 24 × 16 pixels, com deslocamento (4, 28) dentro do sprite de 32 × 44 pixels. Essa representação permite maior precisão nas interações com obstáculos.

`BLOQUEADO` consulta máscaras de bits em [`walk_collision.s`](../walk_collision.s) para determinar se uma posição intercepta paredes ou pedras. Cada linha representa posições possíveis em X, agrupadas em palavras de 32 bits. Linhas idênticas são compartilhadas. O caminho alternativo `BLOQUEADO_LEGACY` verifica os cantos da caixa e sobreposição de retângulos (AABB).

Os projéteis utilizam tabelas análogas em [`proj_collision.s`](../proj_collision.s). Colisões com entidades são verificadas pela sobreposição de caixas de colisão, evitando tratar todo o sprite como uma região sólida.

### 4.3 Vida, dano e projéteis

A unidade de vida é meio coração. O jogador inicia com seis pontos (três corações) e os inimigos comuns com três pontos. Após receber dano, o protagonista possui um intervalo de invulnerabilidade temporária. A derrota ocorre quando sua vida chega a zero.

Os projéteis são armazenados em dois pools reutilizáveis, um para o jogador e outro compartilhado entre inimigos e chefe. Cada pool contém seis registros de 16 bytes.

| Informação | Jogador | Inimigos |
| --- | ---: | ---: |
| Capacidade do pool | 6 | 6 |
| Passo nominal do projétil | 5 px | 3 px por eixo direcionado |
| Tempo máximo de vida | 40 ticks | 70 ticks |
| Intervalo normal mínimo de disparo | 384 ms | 1.536 ms (atiradores) |

`FIRE_UPDATE` controla a criação dos tiros do jogador; `MOVE_PROJ` e `MOVE_E2_PROJS` atualizam posições e tratam colisões. Ao atingir um obstáculo ou alvo, ou ao terminar seu tempo de vida, o registro do projétil torna-se disponível novamente.

## 5. Mundo e progressão

O jogo possui cinco salas fixas, representadas por mapas gráficos e de colisão em [`rooms.s`](../rooms.s) e por registros de inimigos e obstáculos em [`inimigos_salas.s`](../inimigos_salas.s).

```mermaid
flowchart LR
    A["1. Início"] <--> B["2. Bombas"]
    B <--> C["3. Combate"]
    C <-->|"Passagem secreta"| D["4. Chave"]
    C <-->|"Porta destrancada"| E["5. Chefe"]
```

| Sala | Conteúdo |
| --- | --- |
| 1 | Área inicial, sem inimigos |
| 2 | Dois perseguidores, um atirador e presente de bomba |
| 3 | Dois perseguidores, dois atiradores, passagem secreta e porta final |
| 4 | Sala secreta com a chave |
| 5 | Chefe final |

`ROOM_CHECK` avalia as condições de transição, reposiciona o jogador e seleciona o cenário apropriado. A entrada da passagem secreta e da arena final exige posicionamento, desbloqueio e intenção de movimento. O estado de vida dos inimigos e os itens de progressão são preservados quando o jogador sai e retorna a uma sala.

### 5.1 Bombas e chave

O sistema de bombas controla inventário (até três unidades), reaparecimento da coleta, posição, sala de origem, fusível e explosão. O tempo nominal até a detonação é de 2,4 s.

`BOMB_UPDATE` e `START_EXPLOSION` controlam o ciclo da bomba. A explosão derrota inimigos comuns atingidos e reduz um ponto de vida do chefe ou do protagonista, respeitando as respectivas condições de invulnerabilidade. Quando detonada na área marcada na terceira sala, a bomba libera a passagem secreta somente após a animação.

A chave é coletada com E na sala secreta e consumida ao interagir com a porta final. Os indicadores `HAS_KEY`, `KEY_COLLECTED`, `SECRET_OPEN` e `DOOR_UNLOCKED` controlam a progressão; o HUD é atualizado a partir desses estados.

## 6. Inteligência artificial

### 6.1 Inimigos comuns

Perseguidores aproximam-se do jogador; atiradores buscam uma faixa de distância favorável e efetuam disparos com recarga própria. Para navegar entre pedras, os inimigos consultam rotas pré-calculadas em vez de executar buscas durante cada atualização.

O script [`gerar_tabelas.py`](../gerar_tabelas.py) gera uma grade de 33 × 17 posições, espaçadas em oito pixels. As conexões consideram até oito direções e são validadas ao longo do percurso para evitar obstáculos. A busca em largura (BFS) determina, para cada origem e destino válido, a primeira direção de uma rota de menor número de arestas.

As rotas das salas 2 e 3 são armazenadas em [`rotas_salas.s`](../rotas_salas.s), com uma matriz de 561 × 561 bytes por sala. Esta solução troca memória estática por menor custo de processamento durante a partida.

### 6.2 Chefe final

O chefe possui 12 pontos de vida, equivalentes a seis corações. Sua lógica reside em [`boss_logic.s`](../boss_logic.s), que alterna entre três padrões de comportamento:

| Modo | Estratégia |
| --- | --- |
| Pressão | Aproximação combinada com disparos e controle de distância |
| Esquiva e rajada | Reposicionamento e ataques à distância |
| Investida | Avanço em direção ao jogador, seguido de recuperação |

Ao alcançar metade da vida pela primeira vez, o chefe entra em uma fase enfurecida, com alteração de velocidade e cadência de disparos. A transição concede aproximadamente três segundos de invulnerabilidade, durante os quais continua a lutar e pisca visualmente. Sua morte desencadeia a animação final e a tela de vitória.

## 7. Organização de memória e otimização

### 7.1 Estruturas estáticas

O código usa segmentos `.data` e `.text`, além de dados de um, dois e quatro bytes declarados por `.byte`, `.half` e `.word`. Os estados são representados por registros e vetores de tamanho fixo, sem alocação dinâmica durante os disparos.

| Estrutura | Organização | Memória |
| --- | --- | ---: |
| `ROOM_ENEMIES` | 20 registros de 32 bytes | 640 B |
| `PROJS` | 6 registros de 16 bytes | 96 B |
| `E2_PROJS` | 6 registros de 16 bytes | 96 B |
| `SCENE_NOW`, `SCENE_OLD0`, `SCENE_OLD1` | 24 registros de 16 bytes por cena | 384 B por cena |
| `SCENE_TILES` | 15 palavras de 32 bits | 60 B |

Cada registro de inimigo mantém coordenadas, HP, tipo, recarga e informações de navegação e desenho. Cada registro de projétil armazena posição, direção, indicador de atividade, tempo de vida e posições anteriores nos dois buffers.

As rotinas manipulam registradores diretamente e preservam `ra`, `sp` e demais valores necessários de acordo com seus contratos locais. As estruturas estáticas tornam previsível o espaço de armazenamento das entidades, embora limitem sua quantidade simultânea.

### 7.2 Gráficos e double buffering

A resolução é de 320 × 240 pixels no formato BGR332, com um byte por pixel. Cada framebuffer ocupa 76.800 bytes de imagem útil. O valor de pixel é obtido pela quantização dos componentes RGB:

```text
pixel = (R >> 5) | ((G >> 5) << 3) | ((B >> 6) << 6)
```

A técnica de *double buffering* permite construir a próxima imagem sem modificar o buffer atualmente exibido. Ao final do desenho, o programa escreve no registrador de seleção do framebuffer. Ambos os fundos são reconstruídos nas mudanças de sala.

### 7.3 Renderização incremental

O módulo [`render_incremental.s`](../render_incremental.s) divide a tela em 20 × 15 blocos de 16 × 16 pixels. O estado de cada cena é mantido separadamente para os dois framebuffers.

```mermaid
flowchart TD
    A["Construir a cena atual"] --> B["Comparar com a cena anterior do buffer"]
    B --> C["Marcar os blocos modificados"]
    C --> D["Propagar alterações para objetos sobrepostos"]
    D --> E["Restaurar regiões do fundo"]
    E --> F["Redesenhar entidades afetadas"]
    F --> G["Armazenar a cena e apresentar o frame"]
```

A comparação verifica posições e ponteiros dos sprites. As regiões antigas e novas que mudaram são marcadas, incluindo as sobreposições necessárias para manter a composição correta. Os atores são ordenados verticalmente para produzir a aparência de profundidade; o HUD é composto sobre a cena.

### 7.4 Outras técnicas de otimização

- **Sprites pré-calculados:** [`sprites_rapidos.s`](../sprites_rapidos.s) armazena comandos de escrita para pixels opacos em quatro alinhamentos horizontais, permitindo escritas por palavra quando possível.
- **Colisões por máscaras de bits:** substituem parte dos testes em tempo de execução por consultas a dados compactados.
- **Navegação pré-calculada:** elimina a execução recorrente de BFS durante as partidas.
- **Pools reutilizáveis:** limitam o número de entidades ativas sem alocação dinâmica.
- **RLE:** as imagens de início, morte e vitória são compactadas por contagem de repetições com paleta de até 16 cores, e decodificadas ao serem exibidas.

Estas estratégias reduzem o volume de operações durante a simulação ou o desenho, ao custo de dados pré-calculados e de complexidade adicional de manutenção. Não há benchmark de FPS incluído na V32 que permita quantificar o ganho.

## 8. Áudio e interface

A música em [`audio.s`](../audio.s) é representada por uma sequência de 48 passos de 210 ms, agendada por tempo. `ATUALIZAR_MUSICA` consulta o relógio e envia notas MIDI ao simulador por chamadas não bloqueantes. Efeitos sonoros são acionados por eventos da partida, como dano e explosão.

O HUD apresenta a vida do jogador em meios corações, o inventário de bombas e a posse da chave. A sala final inclui uma representação específica da vida do chefe. Os valores apresentados derivam diretamente dos estados do jogo.

## 9. Ferramentas de geração de recursos

Os arquivos Assembly gerados já acompanham a V32. Os scripts Python são necessários apenas para manutenção dos recursos.

| Script | Saída |
| --- | --- |
| [gerar_colisao.py](../gerar_colisao.py) | `walk_collision.s` |
| [gerar_colisao_proj.py](../gerar_colisao_proj.py) | `proj_collision.s` |
| [gerar_tabelas.py](../gerar_tabelas.py) | `rotas_salas.s` e `sprites_rapidos.s` |
| [gerar_hud_boss.py](../gerar_hud_boss.py) | `boss_hud.s` |
| [gerar_telas.py](../gerar_telas.py) | `telas_sprites.s` |

Os dois geradores que leem BMPs diretamente requerem Pillow. Alterações de paredes e pedras exigem atualizar os dados de `rooms.s` e `inimigos_salas.s`, regenerando as tabelas correspondentes. Editar apenas o BMP de uma sala não atualiza automaticamente sua representação Assembly.

Ao introduzir novos estados mutáveis, é necessário incluí-los na rotina `GAME_RESTORE` e testar partidas consecutivas.

## 10. Validação e limitações

A validação registrada em [`LEIA-ME_V32.txt`](../LEIA-ME_V32.txt) inclui 20 reinicializações após resultados forçados em um interpretador local de teste RV32, verificação da restauração de estado e comparação da lógica de jogo com a V31. Os testes internos desse interpretador não acompanham a distribuição. Houve também confirmação manual de uma partida completa da V31 e do fluxo de reinício da V32 no FPGRARS para Windows.

O [lançador](../JOGAR_V32.bat) configura uma pilha padrão de thread Rust de 128 MiB quando respeitada pelo simulador. O [diagnóstico independente](../TESTE_FPGRARS.asm), iniciado por `TESTAR_FPGRARS.bat`, verifica 100 mil chamadas de tempo. Esses procedimentos não garantem estabilidade em todas as versões do FPGRARS.

Para validar uma nova revisão, recomenda-se conferir:

- Entrada, movimentação, disparos e colisões.
- Persistência de inimigos e progressão na troca de salas.
- Coleta, detonação de bombas e desbloqueio por chave.
- Comportamento do chefe, HUD e condições de resultado.
- Reinício após vitória e derrota, seguido de uma partida completa.

As principais limitações são a dependência do FPGRARS, a quantidade fixa de salas e entidades, a ausência de benchmark reproduzível de FPS e a dependência de regeneração de dados quando o cenário é alterado. Futuras melhorias incluem testes automatizados distribuídos com o projeto, ferramentas gerais de conversão de mapas e medições de desempenho no ambiente-alvo.

## 11. Equipe e contribuições

| Integrante | Responsabilidade |
| --- | --- |
| Marco Mezzaroba Scartezini e Cauã Magalhães de Pinho Cruz | Desenvolvimento compartilhado da lógica em Assembly, mecânicas, inimigos, colisões, progressão, integração e otimização. |
| Lucas Alves de Araújo | Música e efeitos sonoros. |
| Eduardo José Guimarães Rodrigues | Design do jogo. |

## 12. Referências

- UNIVERSIDADE DE BRASÍLIA. [Currículo do Bacharelado em Ciência da Computação](https://www.cic.unb.br/bcc/curriculo).
- UNIVERSIDADE DE BRASÍLIA. [SIGAA — componentes curriculares do Departamento de Ciência da Computação](https://sigaa.unb.br/sigaa/public/departamento/componentes.jsf?id=508).
- UNIVERSIDADE DE BRASÍLIA. [Projeto Pedagógico do Curso de Bacharelado em Ciência da Computação](https://www.cic.unb.br/images/uploads/2019/12/ppc_bcc.pdf).
- [FPGRARS — repositório do simulador](https://github.com/LeoRiether/FPGRARS).
- THE BINDING OF JARE. [Código-fonte da V32](../MAIN_V32.asm) e [registros de validação](../LEIA-ME_V32.txt).

Projeto acadêmico independente. A eventual licença e a redistribuição de recursos de terceiros dependem da autorização dos titulares.
