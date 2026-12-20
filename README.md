# The Binding of Jare

Jogo de ação e exploração desenvolvido em **Assembly RISC-V** como Trabalho Final de Introdução aos Sistemas Computacionais (ISC), no primeiro semestre do Bacharelado em Ciência da Computação da Universidade de Brasília (UnB).

**Versão:** V32 · **Arquitetura:** RV32IM · **Simulador:** FPGRARS

Inspirado nas mecânicas de *The Binding of Isaac*, o projeto implementa um jogo completo sem o uso de uma engine gráfica, aplicando conceitos de arquitetura de computadores, organização de memória, representação de dados e programação de baixo nível.

## Demonstração



https://github.com/user-attachments/assets/2e8870c1-d7a2-4c46-8794-a009d90b7688



## Funcionalidades

- Cinco salas conectadas, incluindo uma passagem secreta e a arena do chefe.
- Movimentação e disparos independentes, colisões e inimigos com navegação entre obstáculos.
- Sistema de vida, inventário, bombas, chave e interface gráfica (HUD).
- Chefe final com padrões de ataque e mudança de fase.
- Música, efeitos sonoros e telas de início, vitória e derrota, com suporte a partidas consecutivas.

## Como executar

**Requisitos:** Windows e executável do FPGRARS compatível com o ambiente da disciplina. O simulador não acompanha o projeto; os scripts Python são auxiliares e não são necessários para jogar.

1. Baixe ou clone o repositório, preservando a estrutura de arquivos.
2. Copie o executável do FPGRARS para a pasta de `MAIN_V32.asm`.
3. Execute [`JOGAR_V32.bat`](JOGAR_V32.bat).
4. Com a janela do jogo em foco, pressione Enter ou Espaço.

O lançador configura `RUST_MIN_STACK=134217728` (128 MiB) para reduzir o risco de estouro de pilha da thread do simulador. Recomenda-se utilizá-lo em vez de iniciar o executável diretamente.

## Controles

| Tecla | Ação |
| --- | --- |
| W / A / S / D | Mover para cima / esquerda / baixo / direita |
| I / J / K / L | Disparar para cima / esquerda / baixo / direita |
| E | Interagir com itens e destrancar a porta final |
| B | Plantar uma bomba |
| Enter / Espaço | Iniciar a partida ou voltar ao menu após o resultado |

Colete bombas na segunda sala, utilize uma para revelar a passagem marcada com **X** na terceira sala, obtenha a chave e enfrente o chefe final.

**Modo de desenvolvimento:** V teleporta o jogador à arena com o chefe a um ponto de vida. Para desativá-lo, defina `DEV_CHEAT` como 0 em [`MAIN_V32.asm`](MAIN_V32.asm).

## Destaques técnicos

| Sistema | Implementação |
| --- | --- |
| Simulação | Passo lógico de 16 ms; atualização do mundo a cada 32 ms |
| Gráficos | 320 × 240 pixels, BGR332 e dois framebuffers |
| Renderização | Atualização incremental de regiões de 16 × 16 pixels |
| Colisões e navegação | Máscaras de bits e rotas pré-calculadas por BFS |
| Gerenciamento de memória | Registros estáticos e pools reutilizáveis de projéteis |
| Entrada, saída e áudio | MMIO e chamadas de ambiente do FPGRARS |

Os intervalos são valores nominais da simulação, e não uma medição da taxa de quadros.

## Estrutura do projeto

```text
.
├── MAIN_V32.asm            # Entrada e lógica principal
├── JOGAR_V32.bat           # Lançador para Windows
├── inimigos_salas.s        # Inimigos e obstáculos
├── boss_logic.s            # Comportamento do chefe
├── render_incremental.s    # Renderização incremental
├── game_screens.s          # Telas e reinício da partida
├── rooms.s                 # Mapas e cenários
├── audio.s                 # Música e efeitos sonoros
├── assets_*/               # Recursos gráficos
├── gerar_*.py              # Geradores de tabelas e recursos
└── docs/
    └── DOCUMENTACAO_TECNICA.md
```

Consulte a [documentação técnica](docs/DOCUMENTACAO_TECNICA.md) para os fundamentos, a arquitetura, as rotinas e os procedimentos de validação.

## Contexto acadêmico

- **Universidade:** Universidade de Brasília (UnB)
- **Curso:** Bacharelado em Ciência da Computação (CIC), 1º semestre
- **Disciplina:** Introdução aos Sistemas Computacionais (ISC — CIC0003), 60 horas
- **Período:** 2026.2
- **Professor:** Marcus Vinícius Lamar

## Equipe e contribuições

| Integrante | Responsabilidade |
| --- | --- |
| Marco Mezzaroba Scartezini e Cauã Magalhães de Pinho Cruz | Desenvolvimento compartilhado da lógica em Assembly: mecânicas, inimigos, colisões, progressão, integração e otimização. |
| Lucas Alves de Araújo | Música e efeitos sonoros. |
| Eduardo José Guimarães Rodrigues | Design do jogo. |

Projeto acadêmico independente, sem vínculo oficial com *The Binding of Isaac*. Os recursos de terceiros, quando aplicáveis, permanecem sujeitos aos direitos de seus respectivos titulares.
