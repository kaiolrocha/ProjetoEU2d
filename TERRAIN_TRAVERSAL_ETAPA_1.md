# Terrain Traversal v1.0 — Etapa 1

## Classificação e animações

| Técnica | Desnível | Quadros | FPS na caminhada / corrida | Duração nominal na caminhada / corrida |
|---|---|---:|---:|---:|
| Locomoção ajustada | Até 4 u em ambos os sentidos | Ciclo em curso | — | 0,200 / 0,148 s |
| `step_up` | Subida acima de 4 até 32 u | 6 | 16 / 21,6 | 0,375 / 0,278 s |
| `high_step_up` | Subida acima de 32 até 64 u | 8 | 16 / 21,6 | 0,500 / 0,370 s |
| `micro_step_down` | Descida acima de 4 até 16 u | 4 | 20 / 27 | 0,200 / 0,148 s |
| `step_down` | Descida acima de 16 até 32 u | 6 | 16 / 21,6 | 0,375 / 0,278 s |
| `high_step_down` | Descida acima de 32 até 64 u | 8 | 16 / 21,6 | 0,500 / 0,370 s |

Acima de 64 u, a face sólida bloqueia a subida e a descida segue a física aérea. Os limites são inclusivos com folga numérica de 0,02 u. Diferenças de até 0,35 u mais a folga passam pela locomoção comum. A classificação fica fixa durante uma transposição. A progressão usa o relógio de física em unidades de quadro e adapta a taxa quando a corrida passa a satisfazer as condições da entrada. As durações da tabela assumem configuração padrão e ritmo constante. O final é confirmado no passo de física que cruza a duração.

## Física e integração

O Auto Step-Up v1.0 usava 25% da cápsula de 38 × 168 u, com teto nominal de 42 u, e resolvia a subida mediante elevação no mesmo passo, snap temporário e compensação gráfica de até 0,10 s. `player.gd` mantém o mesmo `CharacterBody2D` e o controle de locomoção, salto, combate e dano. `terrain_traversal.gd` sonda o primeiro ressalto, classifica a diferença de nível, prepara e percorre os trechos com `test_move` e `move_and_collide`. `terrain_traversal_config.gd` centraliza a configuração no Inspector do Player. O sinal existente `stepped_up(height)` dispara uma vez ao concluir cada subida apoiada.

As sondagens usam a máscara vigente do corpo, excluem o próprio jogador e exigem apoio quase horizontal, profundidade nominal de 16 u, espaço para a cápsula e percurso livre. A sondagem usa 20 u à frente, acrescentando o raio da cápsula na procura da face de subida. A margem geométrica inicial é 0,45 u e a tolerância do apoio, 0,35 u. A rotina reconsulta o apoio e varre o próximo trecho em toda atualização. A consulta de ocupação também verifica plataformas atravessáveis no percurso assistido. A assistência aceita sólidos estáticos e terrenos de `TileMapLayer` com quadrante físico de uma célula. Rampas contínuas, superfícies móveis e plataformas unidirecionais seguem o comportamento normal. Corpos do grupo `no_auto_step_up` e colisores ou áreas do grupo `terrain_traversal_hazard` ficam inelegíveis. A área dos espinhos está identificada nesse grupo e continua usando sua máscara de dano.

| Técnica | Comprometimento | Contato líder | Transferência e liberação |
|---|---:|---:|---|
| `step_up` | 1,20 | 2,00 | 3,00 e 4,00 |
| `high_step_up` | 1,15 | 3,00 | 4,00 e 5,00 |
| `micro_step_down` | 1,15 | 2,95 | 2,00 e 2,00 |
| `step_down` | 1,80 | 4,25 | 3,00 e 3,00 |
| `high_step_down` | 3,00 | 6,15 | 4,00 e 5,00 |

Os índices começam em zero. Nas subidas, o primeiro trecho eleva parcialmente o corpo até a pose de contato, seguido da transferência e da passagem da cápsula sobre a face. Nas descidas, o pé visível alcança à frente, o corpo libera o apoio superior e o contato físico inferior acontece durante a recuperação. A profundidade determina quanto avanço pode ocorrer antes e após esse contato. O snap padrão de 1 u registra o contato local. O pivô gráfico percorre o deslocamento físico com correção transitória de até 16 u, calculada pelo ponto da sola visível e espelhada pela direção. Caminhada e corrida reaproveitam quadros de saída compatíveis com a passada e a frenagem usa `run_stop` quando aplicável.

Soltar ou inverter a direção, saltar, agachar ou atacar interrompe a técnica enquanto o apoio inicial ou final estiver válido, antes do comprometimento ou após o contato físico final. Durante a transferência, a direção fica preservada até alcançar apoio seguro. Salto e ataque leem a entrada corrente e os custos existentes, sem retenção do comando para uma execução posterior. O agachamento pode entrar no fim se o comando continuar pressionado. Dano, knockback e morte cancelam a técnica imediatamente. A perda de geometria solta o controle para o apoio real ou para a movimentação aérea. Respawn limpa o estado e as referências da transposição e sincroniza os componentes de vida, stamina e HUD pelos caminhos existentes. Cada técnica custa 0 SP adicionais. A taxa de corrida de 10 SP/s é debitada uma vez quando há corrida e avanço horizontal. Caminhada e transposição permanecem disponíveis a 0 SP.

## Origem e normalização da arte

As fontes são `step_up.png`, `micro_step_down.png`, `step_down_gemini.png`, `high_step_up_gemini.png` e `high_step_down_gemini.png` em `novos-movimentos/`. As cinco foram inspecionadas por linhas. `step_up_keymaster.png` serviu de referência. `sprite_master.png`, `arte_conceitual.png`, `novos-movimentos/player_master_source.png` e os ciclos atuais determinaram a escala e a apresentação.

| Folha | Dimensão e grade verificadas | Escala proporcional | Eixo X e referência Y das duas linhas, em px da célula |
|---|---|---:|---|
| `step_up` | 1536 × 1024, 3 × 2 | 320/487 | 234 e 497/503 |
| `micro_step_down` | 1254 × 1254, 2 × 2 | 320/566 | 300 e 596/599 |
| `step_down` | 2496 × 1664, 3 × 2 | 320/781 | 368 e 805/805 |
| `high_step_up` | 2816 × 1408, 4 × 2 | 320/543 | 300 e 663/663 |
| `high_step_down` | 2816 × 1408, 4 × 2 | 320/593 | 296 e 664/665 |

Os 32 quadros usam PNG RGBA 512 × 512, pivô (256, 448), filtro Linear, escala de cena 0,515 e margem alfa mínima medida de 55 px. A máscara de extração manteve a ilha principal e sua borda antialias, preservando todos os pixels com alfa ≥128 das células. A escala foi ajustada por folha e a referência vertical por linha. A altura relativa dos pés, flexões, sobreposições e tatuagens da origem foram conservadas. As sequências foram importadas como animações sem loop em `player_frames.tres`, com `flip_h` da locomoção. A lateralidade exata de pernas sobrepostas é ambígua em parte da arte, e o espelhamento mantém a assimetria já presente nas tatuagens. A comparação de poses é visual, sem aprovação biomecânica definitiva.

## Cena de avaliação e comandos

Na Godot 4.7.2, abra `res://tests/TerrainTraversalTest.tscn` e pressione **F6**. Selecione a altura ou a geometria na lista e use **← Esquerda** e **Direita →** para reiniciar de lados opostos. A/D ou setas movimentam, Shift corre, Espaço salta e S agacha. As estações incluem os limites e seus vizinhos, duas escadas, apoio curto, obstáculos laterais e superiores, emenda, plataformas sólidas e one-way, vão, espinhos, Training Dummy e Corteceiro. A cena usa o HUD e a câmera do jogo.

Para repetir as suítes a partir da raiz, após importar o projeto:

```powershell
godot --headless --path projeto-eu2d --fixed-fps 60 --script res://tests/terrain_traversal_test.gd
godot --headless --path projeto-eu2d --fixed-fps 60 --script res://tests/player_step_up_test.gd
godot --headless --path projeto-eu2d --fixed-fps 60 --script res://tests/player_melee_test.gd
godot --headless --path projeto-eu2d --fixed-fps 60 --script res://tests/bark_stalker_test.gd
```

A suíte de Terrain Traversal cruza 15 alturas nos dois sentidos, a pé e correndo, subindo e descendo. Também verifica troca de comando, contato e cancelamento, custo, dano, morte, respawn, geometria removida ou inserida, espinhos e falta de apoio. A regressão do Auto Step-Up cobre rampa, escada, TileMap sólido e one-way, largura, teto, atores, configuração e caminhada a 0 SP. Combate e Corteceiro exercitam os sistemas existentes.

### Resultados

Em uma cópia limpa da entrega, a Godot 4.7.2 importou os recursos e abriu a cena dedicada e o blockout de Elyndor. Terrain Traversal passou nas 712 verificações com `--fixed-fps 60` e nas mesmas 712 com `--fixed-fps 30`. Auto Step-Up, combate e Corteceiro também passaram, com zero falhas. Na cópia local de `TestLevel.tscn`, que já estava sem `SpikeTrap`, a suíte do Corteceiro reproduziu as mesmas três falhas com e sem a entrega. Com a cena versionada, a suíte passou.

### Inspeção gráfica

Na Godot 4.7.2 com Forward+/D3D12, foram inspecionadas capturas de todos os quadros em patamares de 16, 32 e 64 u, andando para a direita e correndo para a esquerda. Nessas passagens isoladas, a câmera permaneceu na altura da zona morta. A subida de 64 u ainda mostra um intervalo visual sob a sola traseira durante a transferência. A separação vertical das solas na arte é menor do que a distância entre os dois apoios no extremo da faixa. O ajuste prioriza a sola líder e preserva as proporções da folha.

Na avaliação manual, observe a posição das solas sobre o lábio, especialmente em 32 e 64 u, a transferência de peso, a saída para a próxima passada, espelhamento, frenagem e câmera nas escadas. A aprovação final e a avaliação jogável da rota de Elyndor seguem pendentes.

## Arquivos da entrega

- Novos scripts `terrain_traversal.gd` e `terrain_traversal_config.gd` em `projeto-eu2d/`.
- Nova cena `projeto-eu2d/tests/TerrainTraversalTest.tscn`, script da estação e suíte `terrain_traversal_test.gd`.
- 32 quadros e os metadados de importação nas cinco subpastas sob `projeto-eu2d/sprites/player/`.
- Alterados `player.gd`, `spike_trap.tscn`, `sprites/player/player_frames.tres` e `tests/player_step_up_test.gd` em `projeto-eu2d/`.
- Documentação local atualizada em `STATUS.md`, `STEP_UP_SPEC.md`, `TERRAIN_TRAVERSAL_SPEC.md`, `TERRAIN_TRAVERSAL_CHECKLIST.md`, `ANIMATION_SPEC.md` e `ANIMATION_ERRORS.md`.
