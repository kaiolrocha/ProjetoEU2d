# ProjetoEU2d — Status

**Última atualização:** 10/12/2026\
**Motor:** Godot 4.x  
**Técnica:** animação 2D quadro a quadro (Frame-by-frame)  
**Estado geral:** Em desenvolvimento — blockout de Elyndor v1.0 implementado, validação jogável pendente\
**Objetivo:** desenvolver um jogo 2D com um personagem capaz de andar, pular, agachar e atacar, com animações detalhadas, naturais e consistentes. O escopo inicial permanece em uma fase jogável, com possibilidade de uma segunda fase.

## Documentação obrigatória

Antes de gerar, editar, recortar, importar ou substituir qualquer animação, consultar os três documentos:

- [ANIMATION_SPEC.md](ANIMATION_SPEC.md) — padrões visuais, dimensões, escala, pivô, catálogo de animações e integração.
- [ANIMATION_ERRORS.md](ANIMATION_ERRORS.md) — erros encontrados, prevenção e testes de regressão.
- [ANIMATION_WORKFLOW.md](ANIMATION_WORKFLOW.md) — processo de produção, revisão, implementação e aprovação.

Para produzir mapas e recursos de apresentação, consultar [DISPLAY_SPEC.md](DISPLAY_SPEC.md) e [UI_SPEC.md](UI_SPEC.md).

Consultar também [TILESET_SPEC.md](TILESET_SPEC.md), [ENVIRONMENT_SPEC.md](ENVIRONMENT_SPEC.md), [LEVEL_DESIGN_SPEC.md](LEVEL_DESIGN_SPEC.md), [TILESET_WORKFLOW.md](TILESET_WORKFLOW.md) e [TILESET_ERRORS.md](TILESET_ERRORS.md). A direção aprovada está em [ART_DIRECTION_SPEC.md](ART_DIRECTION_SPEC.md). Para métricas efetivas e propostas de cenário, consultar a revisão atual das especificações.

Consultar [STAMINA_SPEC.md](STAMINA_SPEC.md) antes de implementar ou alterar mecânicas de stamina.

Este STATUS registra progresso e próximas tarefas; não substitui as especificações. Atualizar os checkboxes somente após verificar as entregas e os testes correspondentes.

## Fase 01 — Personagem e animações

**Estado:** Em andamento, com validações de animação pendentes.

### 1.1 — Arte e mudança de técnica

- [x] Criar a arte conceitual do personagem principal.
- [x] Criar e recortar as 15 peças articuladas para o experimento esquelético.
- [x] Experimentar a montagem do personagem com ossos na Godot.
- [x] Definir animação quadro a quadro como técnica principal.
- [x] Produzir versões experimentais de idle, walk, jump, crouch e attack.
- [x] Identificar e documentar os erros das animações experimentais (ANIM-001 a ANIM-008).
- [x] Criar os três documentos de animação.
- [ ] Conferir a refatoração para `AnimatedSprite2D` e `SpriteFrames`, preservando os recursos esqueléticos como backup.

### 1.2 — Sprite-mestre e padronização

- [x] Criar `player_master.png`, em pose neutra, perfil para a direita, com fundo transparente; PNG inspecionado em fundos claro e escuro.
- [x] Aprovar visualmente o sprite-mestre oficial. Aprovação do usuário em 09/12/2026.
- [x] Medir e registrar altura, largura neutra, proporções anatômicas e pontos de referência na SPEC (medidas anatômicas aproximadas em 2D).
- [x] Ratificar o padrão inicial: canvas 512 × 512 px, altura neutra nominal de 320 px, pivô (256, 448), linha do chão Y = 448 e PNG RGBA.
- [ ] Validar se o canvas comporta as poses mais amplas, inclusive os socos.
- [ ] Padronizar os caminhos, nomes, escala e alinhamento dos arquivos finais; manter originais separados.

> O sprite-mestre aprovado estabelece a escala anatômica. Variações naturais de altura e largura decorrentes das poses devem ser preservadas.

### 1.3 — Produção e validação das animações

Cada checkbox abaixo representa uma animação com arte revisada, PNGs normalizados, configuração na Godot e testes aprovados. As versões experimentais não contam como definitivas.

#### Parado e locomoção

- [ ] `idle` — implementado e aguardando avaliação visual pelo usuário. Quatro PNGs únicos, seis posições na sequência, 2 FPS e loop de 3 s.
- [ ] `walk` v2.0 — oito quadros de uma única folha, 12 FPS e loop de aproximadamente 0,67 s. Aguardando avaliação visual pelo usuário.
- [ ] `run` v1.0 — ciclo implementado e integrado à locomoção no chão. Oito quadros, 16 FPS, reprodução a 1,0× e loop de 0,5 s. Avaliação na Godot pendente.
- [ ] `run_start` v1.0 — partida integrada ao movimento no chão, com aceleração progressiva. Quatro quadros, 16 FPS e duração de 0,25 s. Avaliação em jogo pendente.
- [ ] `run_stop` v1.0 — frenagem progressiva até `idle` ao soltar a direção. Quatro quadros, 8 FPS e duração nominal de 0,5 s. Avaliação em jogo pendente.

#### Salto

**Revisão futura.** O usuário avaliou o pulo atual e ficou insatisfeito com o resultado. A implementação é provisória e deve ser revista em uma etapa futura. Os pontos específicos a alterar ainda serão definidos.

- [ ] `jump_start` — implementado com 4 quadros a 24 FPS. O impulso ocorre no primeiro passo de física após o último quadro.
- [ ] `jump_rise` — implementado com 2 quadros a 12 FPS. Mantém a última pose até a transição física.
- [ ] `jump_apex` — implementado com 2 quadros a 10 FPS. A margem inicial de velocidade vertical é de 80 px/s.
- [ ] `jump_fall` — implementado com 4 quadros a 12 FPS. Também começa ao sair de uma plataforma sem saltar.
- [ ] `land` — implementado com 4 quadros a 20 FPS. Começa no contato real e pode ser interrompido por um novo salto.

#### Agachamento

- [x] `crouch_enter` — implementado com 4 quadros a 20 FPS, sem loop. Reduz a colisão e ajusta a velocidade progressivamente.
- [x] `crouch_idle` — implementado com 4 quadros a 4 FPS em loop. Mantém a postura baixa e a velocidade horizontal nula.
- [x] `crouch_walk` — implementado com 8 quadros a 10 FPS em loop. Usa 45% da caminhada normal e respeita a direção do comando.
- [x] `crouch_exit` — implementado com 4 quadros a 20 FPS, sem loop. Exige espaço para restaurar a colisão em pé.

#### Ataque

- [ ] `attack_1` — jab implementado com 8 quadros a 20 FPS, sem loop. Avaliação em jogo pendente.
- [ ] `attack_2` — cross implementado com 8 quadros a 16 FPS, sem loop, encadeado após o jab. Avaliação em jogo pendente.

#### Dano e morte

- [ ] `hurt` — implementado com 4 quadros a 12 FPS, sem loop. Cancela a ação atual e libera a locomoção quando termina.
- [ ] `death` — implementado com 8 quadros a 12 FPS. Queda para trás por impacto frontal ou sem direção conhecida.
- [ ] `death_2` — implementado com 8 quadros a 12 FPS. Queda para frente por impacto vindo de trás. As duas mortes tocam uma vez e mantêm o último quadro até o respawn.

#### Refinamento opcional

- [ ] Ampliar a quantidade de frames onde houver ganho visual perceptível.

### 1.4 — Integração e aprovação do personagem

- [ ] Configurar os estados, FPS, repetição e transições das animações essenciais na cena do personagem.
- [ ] Verificar escala, offset, pivô e `flip_h` em todas as sequências.
- [ ] Sincronizar as animações com os controles, movimento, física e eventos existentes.
- [ ] Testar cada família no cenário simples de testes (utilizar o existente, se disponível).
- [ ] Executar o checklist de regressão de ANIMATION_ERRORS.md, registrando os resultados de ANIM-001 a ANIM-008.
- [ ] Aprovar o conjunto essencial de animações antes da construção da primeira fase do jogo.

**Critério de saída:** sprite-mestre aprovado; 12 animações essenciais aprovadas visualmente e testadas na Godot; transições consistentes; erros conhecidos corrigidos e retestados. Os refinamentos opcionais não impedem o encerramento desta fase.

## Fase 02 — Protótipo jogável

**Estado:** Testes preliminares realizados; validação integrada pendente.

- [ ] Revisar o cenário simples de testes e os controles existentes.
- [ ] Validar movimento horizontal, gravidade, pulo, queda, colisões e mudança de direção.
- [ ] Validar os controles e a velocidade da caminhada agachada, incluindo entrada e saída do agachamento.
- [ ] Implementar ou revisar o ataque básico, os dois socos alternados, a janela de combo e a recuperação.
- [ ] Preparar e testar um alvo simples para verificar o alcance e o momento de impacto dos ataques.
- [ ] Testar câmera, controles e transições em situações de jogo combinadas.
- [ ] Aprovar o protótipo integrado.

**Critério de saída:** personagem controlável em um cenário de testes, com locomoção, salto, agachamento e combate básico funcionando em conjunto. Não adicionar novas mecânicas apenas para ampliar o escopo.

### Infraestrutura de exibição, câmera e interface v1.0

**Implementada em 09/12/2026.** Viewport fixa de 640 × 360 px em 16:9, com janela inicial de 1280 × 720 px e mínimo de 640 × 360 px. O stretch usa `viewport`, `keep` e escala inteira. O projeto usa Nearest, mantém Forward+ com D3D12 e estabelece teto de 60 FPS com VSync. F11 alterna o modo de apresentação pelo autoload `DisplaySettings` e restaura a geometria anterior da janela normal.

A Camera2D existente segue o jogador com zoom de 0,5×, zona morta nos dois eixos, amortecimento, antecipação horizontal por velocidade e limites definidos no cenário. A vista de 1280 × 720 unidades deixa o protagonista com cerca de 23% da altura útil. O sinal de respawn já existente reposiciona a câmera imediatamente. A cena `hud.tscn` reserva o canto superior esquerdo em uma camada própria, com margem de 12 px. A especificação propõe barras de vida e stamina de 112 × 12 px e 92 × 10 px, respectivamente. A produção visual e a aprovação dessas dimensões ficam para a etapa de HUD.

**Verificação.** A Godot 4.7.2 concluiu a importação e abriu a cena principal sem erros no ensaio sem interface. Na sessão gráfica independente, o enquadramento mostrou o protagonista, alvos e plataformas. F11 entrou em tela cheia e restaurou tamanho e posição, com a partida em andamento. Uma janela aberta em 1000 × 650 exibiu a área útil de 640 × 360 centralizada, com barras nos quatro lados. A matriz de resolução de [DISPLAY_SPEC.md](DISPLAY_SPEC.md) registra os múltiplos esperados. A cobertura manual de outros monitores, do redimensionamento até o mínimo e do enquadramento durante morte e respawn segue pendente.

**Próximos passos.** Durante a produção do primeiro mapa, conferir os limites com a geometria jogável e revisar o enquadramento em saltos, quedas e combate.

**Arquivos criados.** `DISPLAY_SPEC.md`, `UI_SPEC.md`, `projeto-eu2d/display/display_settings.gd`, `projeto-eu2d/display/follow_camera.gd`, seus metadados `.gd.uid` e `projeto-eu2d/ui/hud.tscn`.

**Arquivos atualizados.** `projeto-eu2d/project.godot`, `projeto-eu2d/TestLevel.tscn` e `STATUS.md`.

**Revisão de qualidade visual v1.1.** O render em 640 × 360 seguido de ampliação realçava os pixels e ocultava detalhes da arte ilustrada. `project.godot` usa agora `canvas_items`, que renderiza diretamente na resolução útil da janela com a mesma área lógica de 640 × 360. `Player.tscn`, `training_dummy.tscn`, `tree_enemy.tscn` e `spike_trap.tscn` usam Linear nos sprites ilustrados. A proporção, a escala inteira e o enquadramento continuam iguais. Na janela inicial, foram observados contornos mais suaves e detalhes mais definidos no protagonista, nos dummies e nos espinhos. [DISPLAY_SPEC.md](DISPLAY_SPEC.md) e [UI_SPEC.md](UI_SPEC.md) registram a mudança.

**Revisão da câmera v1.2.** A câmera fica parada dentro de uma zona central de 360 × 160 px lógicos. Quando o ponto de referência do protagonista cruza um dos limites, a câmera segue suavemente a distância excedente. A antecipação por velocidade foi removida. Na Godot 4.7.2, foram conferidos o centro fixo dentro da zona, a resposta ao cruzar os limites horizontal e vertical, a parada do seguimento ao voltar para a zona, o limite direito do mapa e o reposicionamento pelo sinal de respawn. [DISPLAY_SPEC.md](DISPLAY_SPEC.md) registra os parâmetros.

**Revisão de escala v1.3.** A janela usa escala fracionária com `canvas_items` e aspecto `keep`. O jogo ocupa o maior retângulo 16:9 disponível. A escala inteira anterior limitava uma prévia intermediária a 1280 × 720 até haver espaço para 1920 × 1080. Na janela independente maximizada, a imagem passou a ocupar a altura útil, com barras laterais correspondentes ao formato da área cliente. [DISPLAY_SPEC.md](DISPLAY_SPEC.md) e [UI_SPEC.md](UI_SPEC.md) registram a escala atual.

### Stamina do protagonista v1.0

`PlayerStamina` centraliza o saldo, os custos, a regeneração e os sinais em um nó filho de `Player`. O Inspector expõe capacidade, saldo inicial, custos da corrida e dos socos, velocidade e intervalo de regeneração e limite de retomada da corrida. O balanceamento usa 100 pontos, 10 pontos/s de corrida, 10 e 15 pontos por soco, 20 pontos/s de regeneração, espera de 1 s e limite de retomada de 20 pontos.

O controlador cobra corrida durante o deslocamento ativo e usa a frenagem existente ao esgotar a stamina. A retomada exige recuperação e um novo pressionamento de Shift. Cada golpe paga seu próprio custo ao iniciar, inclusive na transição do combo. A regeneração respeita a duração das ações e o prazo desde o último gasto. Dano mantém a reação existente, morte suspende a stamina e o respawn restaura toda a capacidade.

**Arquivos criados.** `projeto-eu2d/player_stamina.gd`, seu metadado `.gd.uid` e `STAMINA_SPEC.md`.

**Arquivos atualizados.** `projeto-eu2d/Player.tscn`, `projeto-eu2d/player.gd`, `UI_SPEC.md` e `STATUS.md`.

**Verificação.** A Godot 4.7.2 importou o componente e executou a cena principal em modo sem interface e em janela independente. A conferência em jogo do saldo e das temporizações de esgotamento, combo e regeneração segue pendente.

**Próxima etapa.** Avaliar o balanceamento em jogo com o HUD gráfico.

**Custo de salto.** O impulso consome 10 pontos de stamina por padrão. O parâmetro `jump_stamina_cost` fica no nó **Stamina** do jogador. O salto exige saldo suficiente e a cobrança ocorre uma vez, quando o personagem decola. Uma preparação interrompida preserva o saldo. A barra verde acompanha o gasto pelo sinal existente e pulsa se o salto esgotar a stamina. [STAMINA_SPEC.md](STAMINA_SPEC.md)

### HUD gráfico do protagonista v1.0

Implementado em 09/12/2026 em `projeto-eu2d/ui/hud.tscn` e integrado ao cenário existente. O HUD usa dois recortes da arte `novos-movimentos/HUD-vida-stamina.png`, com molduras estáticas, canaletas vazias e preenchimentos independentes. A vida vermelha mede 112 × 16 px lógicos e a stamina verde mede 86 × 10 px. As duas barras mantêm a margem de 12 px no canto superior esquerdo.

A vida pisca em branco ao sofrer dano, mostra a perda temporariamente em cinza, suaviza a cura com um brilho e pulsa em vermelho quando a vida ainda é positiva e está em 20% ou menos. A stamina acompanha o saldo real com redução rápida, retorno progressivo e pulso ao zerar. Tentativas recusadas por saldo insuficiente carecem de sinal no componente atual. O respawn restaura a apresentação dos saldos e cancela os efeitos em andamento. Os tempos, cores, opacidades e o limiar de vida crítica ficam disponíveis nos grupos **Health** e **Stamina** do Inspector. [UI_SPEC.md](UI_SPEC.md)

**Verificação.** A Godot 4.7.2 importou os recursos e executou verificações na cena existente em modo sem interface e em janela independente com Forward+ e D3D12. Foram conferidos dano consecutivo, cura, vida crítica no limiar de 20%, gasto e recuperação de stamina, esgotamento por corrida e por gasto integral em um golpe, e sincronização após morte e respawn. As capturas mostraram o HUD na área útil de 1280 × 720 e de 1000 × 562, sobre fundos claro e escuro.

## Fase 03 — Primeira fase do jogo

**Estado** — Direção artística, arte conceitual, consolidação técnica e montagem provisória concluídas. Aguardando validação manual do blockout.

### Levantamento para cenários e tilesets v1.0

Em 10/12/2026, foram conferidos os recursos ativos, as cenas e scripts. A Godot 4.7.2 local abriu a cena principal em modo sem interface. A área lógica é de 640 × 360 px, zoom de 0,5×, vista de 1280 × 720 u e zona morta efetiva de ±240 u na horizontal e ±160 u na vertical. O levantamento v1.0 usou **16 px por célula de 32 u (0,5 texel/u)** como referência. A vista cobre **40 × 22,5 células físicas** em todas as densidades estudadas. A silhueta neutra mede ≈165 u no protagonista e 217 u na árvore.

Caminhada a 200 u/s, corrida a 400 u/s e caminhada agachada a 90 u/s. O salto usa impulso de −520 u/s, gravidade de 980 u/s² e velocidade horizontal de até 200 u/s desde a decolagem, inclusive em corrida. O cálculo a 60 passos/s dá ápice de 142,3 u em 0,53 s, ≈1,08 s de voo e ≈216 u de deslocamento ideal no mesmo nível. A travessia em jogo com alturas e vãos novos segue pendente. O salto custa 10 pontos de stamina e necessita de preparação antes da borda. Para a primeira rota, preferir patamares de até 32 u, vãos de 64–96 u com desvio a pé e pouso de pelo menos 96 u.

Proposta técnica de `TileMapLayer` e `TileSet` com atlas sem perdas, 47 máscaras de solo por faces e cantos, e quatro peças de plataforma one-way. Limitações registradas: a plataforma do protótipo é sólida, com o desenho ligeiramente maior que o colisor, e o limiar de queda só recupera o protagonista já morto. A revisão do salto, a verificação de one-way, as emendas do atlas e os limites da câmera no novo percurso seguem como critérios do futuro blockout.

**Documentos criados.** [TILESET_SPEC.md](TILESET_SPEC.md), [ENVIRONMENT_SPEC.md](ENVIRONMENT_SPEC.md), [LEVEL_DESIGN_SPEC.md](LEVEL_DESIGN_SPEC.md), [TILESET_WORKFLOW.md](TILESET_WORKFLOW.md) e [TILESET_ERRORS.md](TILESET_ERRORS.md).

### Aprovação visual e consolidação técnica v1.1 — 10/12/2026

- **Região e arte aprovadas.** Floresta de Elyndor: Raízes Esquecidas, primeira referência visual registrada como [elyndor_concept_v01.png](arte-conceitual/cenarios/ancient_forest/elyndor_concept_v01.png). A ficha mantém DA-001 a DA-037 e registra **DA-038** (portal destruído após a chegada, com vestígios), **DA-039** (enquadramento inicial livre de inimigos e clareira segura) e **DA-040** (primeiro conceito como referência estética principal). [ART_DIRECTION_SPEC.md](ART_DIRECTION_SPEC.md)
- **Exibição e gameplay conferidos por leitura.** O override da câmera em `TestLevel.tscn` usa ±240 u horizontais, em lugar dos ±360 u padrão do script, e ±160 u verticais. A árvore inicia o golpe a até 78 u e sua hitbox alcança 109 u. A caminhada é de 200 u/s, o ataque usa X e a animação `run_stop` usa 8 FPS. O protótipo tem uma plataforma sólida e sua face desenhada fica 2 u acima da colisão. A cópia local oculta a armadilha, que continua com sua área de dano configurada. [DISPLAY_SPEC.md](DISPLAY_SPEC.md) · [TILESET_ERRORS.md](TILESET_ERRORS.md)
- **Densidade, atlas e fundos.** Recomenda-se comparar 16, 32 e 64 px por célula física de 32 u, começando por 32 px e Linear. A alternativa de 128 px foi calculada para avaliar o custo de densidade alta. Os atlas candidatos de 32 px medem 320 × 240 px para solo e 160 × 40 px para plataformas. Fundos, ruínas e vegetação têm propostas de densidade e cobertura por plano. [TILESET_SPEC.md](TILESET_SPEC.md) · [ENVIRONMENT_SPEC.md](ENVIRONMENT_SPEC.md)
- **Blockout.** A proposta de 5248 × 960 u contempla chegada segura, introdução aos controles, ruínas, travessia, primeira árvore, segredos, descanso, santuário e mirante seguro. Validar em jogo as dimensões, saltos, postura, câmera nos extremos, percurso sem stamina, combate e one-way. Ainda dependem de definição o encontro especial e sua resolução, a sequência do portal, checkpoints, limites de queda do jogador vivo e a transição de região. Validar a densidade e a filtragem em movimento antes de aprovar a arte de produção. [LEVEL_DESIGN_SPEC.md](LEVEL_DESIGN_SPEC.md)

- [x] Definir a identidade da primeira fase e aprovar sua direção artística e referência principal.
- [x] Consolidar as especificações de ambiente, tilesets e percurso.
- [x] Construir o blockout da primeira fase e fazer a revisão estática.
- [ ] Validar o blockout manualmente em jogo e avaliar a aprovação.
- [ ] Criar o cenário e os recursos visuais essenciais.
- [ ] Construir o percurso, plataformas e obstáculos necessários.
- [ ] Definir e implementar apenas os desafios necessários ao objetivo da fase.
- [ ] Configurar início e término da fase.
- [ ] Testar a fase completa, do início ao fim.

**Critério de saída:** uma fase curta, funcional e jogável, com o personagem e as mecânicas já aprovados.

### Blockout de Elyndor v1.0 — 10/12/2026

Cena independente em `res://maps/elyndor/elyndor_blockout_v01.tscn`, com 5248 × 960 u, grade de 32 × 32 u e vista de 1280 × 720 u no zoom de 0,5×. O percurso vai da clareira do portal destruído ao mirante por chão contínuo, com raízes one-way, varanda opcional com espinhos, arena da árvore, galeria agachada, refúgio e santuário. A cena reutiliza protagonista, animações, movimentação, combate, vida, stamina, HUD, câmera, árvore humanoide e armadilha de espinhos.

A cena foi carregada no editor Godot 4.7.2 para revisão estática. Permanecem pendentes a travessia manual, a leitura da câmera, a passagem sem stamina, as folgas, a patrulha, o combate, o ritmo e a aprovação. O guardião, o checkpoint e a conexão regional têm posições reservadas. [BLOCKOUT_SPEC.md](BLOCKOUT_SPEC.md)

## Fase 04 — Segunda fase (opcional)

**Estado:** Não iniciada; execução condicionada à aprovação da primeira fase.

- [ ] Decidir se uma segunda fase acrescenta valor ao jogo.
- [ ] Se aprovada, definir seu objetivo e reutilizar os recursos e mecânicas existentes.
- [ ] Construir e testar a segunda fase sem ampliar desnecessariamente o projeto.

> Se não for aprovada, registrar a fase como dispensada e avançar para a finalização.

## Fase 05 — Refinamento e finalização

**Estado:** Não iniciada.

- [ ] Corrigir problemas encontrados durante os testes completos.
- [ ] Refinar ritmo das animações, controles e apresentação visual.
- [ ] Avaliar a inclusão de sons e efeitos visuais básicos, se necessário.
- [ ] Testar regressões das animações e da jogabilidade.
- [ ] Exportar uma versão jogável e realizar o teste final.
- [ ] Atualizar a documentação e registrar a versão concluída.

## Pendências conhecidas

Os oito erros identificados nas animações experimentais permanecem pendentes de correção e reteste. Consultar ANIMATION_ERRORS.md para os detalhes. O estado exato da implementação atual deve ser confirmado pelo Codex mediante inspeção da cena, dos scripts e dos recursos locais; este documento não constitui uma auditoria do repositório.

## Próximo passo

**Fase 03 — Validar manualmente o blockout v1.0 de Elyndor.** Abrir a cena independente, executar com **F6** e registrar observações no [checklist do blockout](BLOCKOUT_SPEC.md#checklist-para-validação-manual).

### Histórico e verificações pendentes do protótipo

**Fase 01, item 1.3 — Avaliar visualmente a locomoção na Godot.** Os registros de 09/12 descrevem o estado das entregas naquela data. Para parâmetros atuais, usar as especificações vigentes.

1. Avaliar os ciclos de `idle`, `walk` e `run`, as transições `run_start` e `run_stop`, a inversão de direção e o ritmo das passadas em relação à velocidade.
2. Avaliar o salto parado, andando e correndo, a saída de uma borda, a aterrissagem e a interrupção de `land` com um novo salto no cenário existente.

**Entrega de 09/12/2026.** Sprite-mestre aprovado pelo usuário e `idle` configurado em `AnimatedSprite2D` e `SpriteFrames`. A avaliação visual do ciclo e os testes na Godot seguem pendentes.

**Entrega de walk v2.0 em 09/12/2026.** O `SpriteFrames` usa os oito PNGs normalizados em `projeto-eu2d/sprites/player/walk/`, extraídos de `novos-movimentos/walk.png` (1774 × 887 px). A transformação visual é a mesma de `idle`. A avaliação visual, as regressões ANIM-002 e ANIM-003 e a revisão da assimetria ANIM-009 seguem pendentes.

**Entrega de run v1.0 em 09/12/2026.** A ação `run` existente usa Shift. O controlador aplica `run_speed` (400 px/s no Inspector) durante a corrida no chão e conserva a caminhada a 250 px/s. O ciclo usa `run_001.png` a `run_008.png`, extraídos em ordem de células de 443 × 443 px de `novos-movimentos/run.png` (1774 × 887 px). Cada célula recebeu a mesma redução proporcional para 288 × 288 px e a mesma translação (121, 164) no canvas RGBA de 512 × 512 px. O pivô (256, 448) e a transformação na cena seguem o padrão de `idle` e `walk`. A revisão da alternância dos braços nas poses aéreas está registrada em ANIM-010.

Importação dos oito PNGs e sintaxe do controlador verificadas na Godot 4.7.2. A validação em jogo segue pendente.

**Entrega de run_start e run_stop v1.0 em 09/12/2026.** A folha `novos-movimentos/run_start_e_run_stop.png` (1774 × 887 px) foi dividida em oito células de 443 × 443 px. Os quadros usam canvas RGBA de 512 × 512 px, redução uniforme para 288 × 288 px, translação (121, 164) e pivô (256, 448). As duas sequências tocam uma vez a 1,0×. A partida acelera até 400 px/s e a frenagem começa ao soltar a direção, com entrada na animação no contato seguinte se a passada ainda estiver em fase aérea. Soltar Shift mantendo a direção reduz a velocidade progressivamente até os 250 px/s de `walk`. O controlador usa `animation_finished` e um prazo em tempo de física para concluir as transições. A diferença de altura das poses de entrada e saída está registrada em ANIM-011.

**Entrega do salto em 09/12/2026.** As folhas `novos-movimentos/jump_start-jump_land.png` e `novos-movimentos/jump_rise-jump_apex-jump_fall.png` deram origem a 16 PNGs individuais. As células de 443 × 443 e 440 × 440 px receberam uma redução única de aproximadamente 0,765× e a mesma translação (87, 114) no canvas RGBA de 512 × 512 px. Os quadros usam a transformação da locomoção e o pivô (256, 448). As cinco animações estão no `SpriteFrames` e tocam sem loop. A importação dos PNGs e a sintaxe do controlador foram verificadas na Godot 4.7.2. A avaliação visual no jogo segue pendente, especialmente na transição entre queda e aterrissagem registrada em ANIM-012.

**Entrega do agachamento em 09/12/2026.** As três folhas em `novos-movimentos/` deram origem a 20 PNGs RGBA de 512 × 512 px com pivô (256, 448). A ação `crouch` conserva a tecla **S** e funciona enquanto estiver pressionada. O personagem pode entrar na postura a partir de `idle`, `walk` ou corrida, alternar entre parado e andando, inverter uma transição em andamento e retornar diretamente à locomoção terrestre. O salto fica bloqueado enquanto o agachamento ou a recuperação estiverem ativos. Ao sair de uma borda, a queda e a aterrissagem usam as sequências existentes.

A caminhada agachada usa 90 px/s com o valor atual de `speed` (200 px/s). `crouch_speed_ratio` e `crouch_collision_height` podem ser ajustados no Inspector. As cápsulas em pé e agachada medem 38 × 168 e 38 × 106 px, com a base no mesmo ponto. A consulta física verifica o volume acima da postura baixa. Se estiver bloqueado, o personagem pode continuar andando agachado e se levanta automaticamente quando houver espaço e **S** estiver solto.

**Aprovação do usuário em 09/12/2026.** O usuário aprovou a entrega e o teste em jogo das quatro animações de agachamento. A importação dos 20 PNGs foi verificada na Godot 4.7.2. A diferença de pose permanece registrada em ANIM-013, sem resultado específico reportado para essa observação.

**Entrega dos ataques em 09/12/2026.** A ação existente `attack` usa **J**. Um toque no chão inicia `attack_1`. Um segundo toque entre os quadros 004 e 008 armazena um único comando e inicia `attack_2` ao fim do jab. Segurar J não repete o ataque. Durante o golpe, o personagem desacelera e mantém a direção. Salto e agachamento bloqueiam a entrada no ataque, e a perda do chão cancela o golpe e limpa o combo. Ao terminar, o controlador volta a responder à direção, corrida e agachamento.

A hitbox compartilhada de 54 × 26 px fica centrada em (±49, −124) a partir dos pés e só fica ativa nos quadros 004 e 005 dos dois golpes. O sinal `attack_hit` informa alvo, dano provisório (10 ou 15) e golpe, com um evento por alvo por execução. A camada 2, `Hurtbox`, fica reservada para áreas de recepção de impacto.

Os 16 PNGs foram inspecionados em fundo claro e escuro e importados na Godot 4.7.2. A cena principal carregou sem erros. A avaliação do controle, das transições e dos impactos em jogo segue pendente. A tatuagem do jab e a troca de guarda entre os golpes estão registradas em ANIM-014 e ANIM-015.

**Entrega de vida, dano, morte direcional e respawn v1.0 em 09/12/2026.** O controlador usa 19 animações. O recurso `SpriteFrames` também preserva quatro sequências experimentais fora do controlador (`attack`, `crouch`, `fall` e `jump`).

- `CombatHealth` gerencia HP inicial e máximo de 100, cura, morte por ciclo de vida e invulnerabilidade. Expõe `take_damage()`, `heal()`, `is_alive()`, `is_dead()`, `reset_health()` e os sinais `health_changed`, `damage_received`, `died` e `respawned`.
- `DamageHit` leva dano, origem no mundo, direção do impacto, knockback opcional e atacante. Os golpes existentes entregam 10 ou 15 HP de dano por alvo e execução na janela ativa. `attack_hit` continua sinalizando o contato. Uma entidade futura pode usar `CombatHealth` e `CombatHurtbox` com reações próprias.
- A hurtbox é uma área passiva na camada 2, sem máscara, com cápsulas de 38 × 164 px em pé e 38 × 106 px agachado. A base coincide com a do colisor físico. A área tem forma própria, rejeita o próprio atacante e é desativada na morte.
- O dano não fatal congela a orientação, limpa o combo e as ações pendentes e aplica um impulso físico (180 px/s horizontal, 0 vertical, desaceleração de 900 px/s²). A invulnerabilidade dura 1 s e o fim de `hurt` libera os controles. A física continua funcionando e a cápsula baixa só volta a expandir quando há espaço.
- A morte tem prioridade sobre `hurt`, a física aérea continua e o controle mantém as prioridades anteriores após a recuperação. O impacto fatal usa 75% do knockback horizontal. No chão, a queda direcional começa imediatamente. No ar, a pose acompanha a física até o contato e então começa a queda, sem passar por `land`. Ao terminar, uma cápsula de 38 × 38 px mantém o apoio e o corpo deixa de bloquear outras entidades.
- O respawn automático aguarda 2 s após a animação, ou é acionado se o corpo cair mais de 1.000 px abaixo do ponto de nascimento. Se a posição estiver bloqueada, o controlador aguarda espaço para a cápsula em pé. O respawn restaura 100% da vida, limpa velocidades e comandos, restaura orientação e `idle` e concede 1 s de invulnerabilidade. `respawn()` agenda a operação manual durante a física e `respawn_position` permite definir outro ponto.

Os 20 PNGs finais foram inspecionados em fundos claro e escuro. A Godot 4.7.2 importou os recursos e carregou a cena principal. A validação em combate e a aprovação visual em jogo permanecem pendentes. O cenário atual tem um único personagem. A cápsula reduzida do corpo caído mantém o apoio em torno do pivô. A extensão horizontal da pose é visual.

**Entrega do Training Dummy v1.0 em 09/12/2026.** Alvo temporário para validar os socos no cenário existente. A cena reutilizável `projeto-eu2d/training_dummy.tscn` usa um `StaticBody2D`, um `AnimatedSprite2D`, um colisor físico e uma hurtbox de torso ligada ao componente `CombatHealth`. Cada instância começa com o máximo configurado em `max_hp` (100 por padrão). `log_damage` habilita os registros de dano efetivo, vida restante e destruição no console.

O sprite-base fornece o quadro fixo de `dummy_idle` (1 FPS). `dummy_hurt` usa quatro quadros a 16 FPS e retorna a `dummy_idle` pelo sinal `animation_finished`. Ambas as sequências usam PNGs RGBA de 512 × 512 px, pivô (256, 448), escala 0,515 na cena e repetição desativada. Um novo impacto não fatal reinicia a reação. A posição da base permanece ancorada, com diferenças de desenho entre as duas fontes registradas em ANIM-017.

O corpo usa um retângulo de 44 × 152 px na camada física 1. A hurtbox passiva usa um retângulo de 48 × 54 px na camada 2, centrado em (0, −115) em relação ao chão. Os dois usam máscara 0. A hitbox existente aplica 10 ou 15 HP por alvo e por golpe. Ao chegar a zero HP, a instância bloqueia novos impactos, oculta o sprite, agenda a desativação das formas e é removida por `queue_free()`. Recarregar o cenário recria os alvos com vida cheia.

`TestLevel.tscn` inclui `TrainingDummy01` em (−450, 0), à esquerda do nascimento, `TrainingDummy02` em (125, 0), antes da primeira plataforma, e `TrainingDummy03` em (1060, 0), após as plataformas. Os três ficam no chão principal. O alvo é estático e a reação é apenas visual. A vida é exibida pelo console quando o registro está habilitado.

A Godot 4.7.2 importou os cinco quadros e abriu o cenário existente. O console da sessão em jogo registrou os dois valores de dano, vida independente e a destruição de `TrainingDummy01` e `TrainingDummy02`. A aprovação visual em jogo e a verificação de um golpe atingindo vários alvos ao mesmo tempo seguem pendentes.

**Entrega da armadilha de espinhos v1.0 em 09/12/2026.** A cena reutilizável `projeto-eu2d/spike_trap.tscn` usa um `Node2D` com `Sprite2D` estático e uma `Area2D` com sete formas convexas alinhadas aos espinhos metálicos. O sprite usa uma região da arte transparente `novos-movimentos/spike_trap.png`, copiada integralmente para `projeto-eu2d/sprites/traps/spike_trap.png`. A escala uniforme de 0,11 e o deslocamento do sprite assentam a madeira no chão. Uma instância temporária em `TestLevel.tscn` está em (−180, 0), à esquerda do respawn.

A área monitora a camada 2 (`Hurtbox`) e encaminha `DamageHit` apenas à hurtbox do jogador. Os valores iniciais no Inspector são 25 HP de dano, 180 px/s de knockback horizontal para fora do centro da armadilha e 220 px/s de impulso para cima. O impulso compensa uma eventual velocidade de queda. O controlador do jogador continua responsável por `hurt`, morte e respawn. Em contato prolongado, a armadilha consulta a invulnerabilidade de `CombatHealth` antes de aplicar novo dano.

A Godot 4.7.2 importou o PNG e exibiu a armadilha no chão do cenário. O usuário confirmou a travessia por salto, a morte e o respawn em jogo e considerou longo o intervalo original de 1 s entre impactos.

O parâmetro `damage_invulnerability` da armadilha passou a definir uma janela inicial de 0,5 s após cada impacto não fatal, ajustável no Inspector. O mesmo contador de `CombatHealth` aplica a janela da armadilha. Os demais golpes usam o valor do receptor, e o respawn usa sua própria duração configurada. A cadência ajustada aguarda nova avaliação em jogo.

### Árvore humanoide — primeiro inimigo funcional

Implementada em 09/12/2026. A cena reutilizável `projeto-eu2d/tree_enemy.tscn` usa `CharacterBody2D`, `AnimatedSprite2D`, um colisor físico, `CombatHealth`, `CombatHurtbox`, `AttackHitbox`, `DetectionArea` e raios direcionais para verificar chão e parede. A instância no `TestLevel.tscn` começa em (740, 0), no chão principal. O intervalo inicial de patrulha, de X = 620 a X = 860, deixa espaço sob as plataformas para a altura da árvore.

| Animação | Quadros | FPS | Loop | Folha RGBA | Canvas por quadro |
|---|---:|---:|---|---|---:|
| `enemy_idle` | 4 | 4 | Sim | 4096 × 1024 | 1264 × 1264 |
| `enemy_walk` | 8 | 8 | Sim | 2986 × 1280 | 1576 × 1576 |
| `enemy_attack_1` | 8 | 8 | Não | 2688 × 762 | 936 × 936 |
| `enemy_attack_2` | 8 | 8 | Não | 2688 × 750 | 936 × 936 |
| `enemy_hurt` | 4 | 10 | Não | 2986 × 1280 | 1576 × 1576 |
| `enemy_death` | 8 | 8 | Não | 2986 × 1280 | 704 × 704 |

As seis folhas têm uma linha de quadros, lidos da esquerda para a direita. Os 40 PNGs preservam os pixels de origem nas regiões recortadas, com transparência e sem reamostragem na extração. O pivô fica em (50%, 87,5%) do canvas de cada folha. O `AnimatedSprite2D` usa filtragem Linear desde a revisão de exibição v1.1 e calibra cada folha pela altura de referência de 217 px em cena, da copa ao chão. O ajuste é uniforme em toda a sequência. A caminhada e a reação ao dano também receberam uma translação horizontal de 4 e 7 px em cena, respectivamente, para alinhar o eixo corporal à pose neutra. Os cortes irregulares e as sobreposições na arte de caminhada estão registrados em ANIM-018.

- `IDLE` e `PATROL` alternam pausa e caminhada em torno da posição inicial. O inimigo para e inverte ao atingir um limite, parede ou borda.
- `CHASE` orienta o sprite e os componentes direcionais e aproxima o inimigo a pé. Ao perder a detecção ou exceder a distância de abandono a partir da origem, o inimigo para e aguarda antes de voltar à patrulha.
- `ATTACK_1` e `ATTACK_2` têm a mesma probabilidade de escolha. Cada soco trava a direção e habilita a área de impacto exclusivamente no quadro 005 (índice 4). O golpe aplica `DamageHit` uma vez por protagonista dentro da área, respeita a invulnerabilidade existente e verifica obstrução. `RECOVERY` aguarda o cooldown do golpe executado.
- `HURT` cancela o golpe, mantém a orientação, aplica knockback reduzido e devolve o controle à IA após a animação. `DEATH` é definitivo, interrompe a IA, desativa hurtbox, hitbox e detecção, mantém o apoio no chão e libera a passagem. O último quadro fica visível por 3 s antes de `queue_free()`.

| Grupo do Inspector | Valores iniciais |
|---|---|
| Health | 100 HP inicial e máximo, 0,4 s de invulnerabilidade, knockback de 40% sobre a base de 180 px/s, desaceleração de 900 px/s² e remoção após 3 s |
| Patrol and Chase | 40 px/s de patrulha, 55 px/s de perseguição, raio de patrulha de 120 px, pausa de 1 s, detecção a 200 px, abandono a 260 px e espera de 2 s após perder o alvo |
| Attack | Distância inicial de 74 px, tolerância vertical de 34 px, golpes de 15 e 20 HP e cooldowns respectivos de 1 e 1,5 s |

A hitbox dos socos mede 88 × 48 px, centrada em (±65, −136) a partir dos pés. O dano exige que a animação do soco correspondente esteja tocando e exibindo o quadro 005.

Após concluir `enemy_hurt`, a árvore ganha 2 s de resistência a interrupções, ajustáveis por `stagger_resistance_duration` no grupo Health do Inspector. Durante essa janela, os golpes que passam pela invulnerabilidade habitual tiram HP e provocam um breve tranco visual de 4 px com tonalidade avermelhada. A animação em curso e os colisores mantêm seu andamento, permitindo que a árvore revide. Dano fatal continua levando a `DEATH` imediatamente.

**Verificação.** A Godot 4.7.2 importou os 40 quadros, validou o controlador e executou a cena principal sem erros após os ajustes. O encontro com a árvore foi observado na sessão gráfica inicial. Ainda falta confirmar em combate o alcance revisado e avaliar as transições visuais na versão ajustada.

**Arquivos.** Criados `tree_enemy.gd`, `tree_enemy.tscn` e `sprites/tree-enemy/tree_enemy_frames.tres`, além dos PNGs nas pastas `idle/`, `walk/`, `attack_1/`, `attack_2/`, `hurt/` e `death/` e dos metadados de importação da Godot. Atualizados `TestLevel.tscn`, `STATUS.md` e `ANIMATION_ERRORS.md`.

## Regras de evolução

- Trabalhar uma família de animações por vez; consultar os documentos antes de cada imagem.
- Não considerar uma imagem gerada, importada ou experimental como aprovada sem os testes aplicáveis.
- Preservar backups e registrar novos erros no ANIMATION_ERRORS.md.
- Atualizar as especificações se houver mudança de padrão global; revisar o impacto nos recursos existentes.
- Atualizar este STATUS ao terminar cada entrega verificada.
- Novas mecânicas, personagens e fases além do escopo inicial dependem de decisão posterior.
