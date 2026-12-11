# Terrain Traversal v1.0 — Etapa 1

## Revisão vigente — movimentação primeiro

### Lote visual em teste

`step_up_low` está ativa nas subidas acima de 4 até 12 u. Os seis quadros vieram da folha de 1536 × 1024 px fornecida pelo usuário. O recorte manteve a ordem por linhas e usou escala proporcional única de 0,64 e canvas RGBA de 512 × 512. O quarto quadro acompanha o fim da elevação que libera a quina. A cena de testes abre em 8 u e também oferece 12 u para conferir o limite.

`step_up_mid` está ativa acima de 12 até 24 u com oito quadros de `strep_up_mid.png` (1774 × 887 px, grade 4 × 2). `step_up_32` está ativa acima de 24 até 32 u com dez quadros de `step_up_32.png` (1536 × 1024 px, grade 5 × 2). A reprodução liga as poses de contato 005 e 006, respectivamente, ao fim da elevação da cápsula junto à quina. Ambas aguardam o teste do usuário.

`micro_step_down` (4 quadros) e `step_down` (6) foram aprovados no teste do usuário. Suas faixas são descidas acima de 4 até 16 u e acima de 16 até 32 u.

A revisão responde à avaliação do usuário em 32, 33, 42, 63, 64, 65 e 96 u, nas duas escadas, no apoio estreito e sob o teto. A validação inicial da física usou os ciclos de locomoção. O tempo e a posição da cápsula continuam independentes da duração ou dos quadros da arte em teste.

| Situação | Comportamento do protótipo |
|---|---|
| Subidas em pé até 65 u | Automáticas com direção pressionada. A cápsula aproxima-se sobre o apoio antes de subir e contorna a quina dentro do espaço livre. A altura e a velocidade de entrada definem o tempo. |
| Descidas em pé até 65 u | Automáticas com apoio inferior válido. A passagem de 65 u faz uma pausa de 0,10 s ainda no apoio superior. A faixa de 63 e 64 u mantém a descida contínua. |
| Borda acima de 65 u ou sem apoio alcançável | Pausa de 0,10 s e queda pela gravidade convencional se a direção continuar pressionada. Soltar ou inverter antes do comprometimento permite permanecer no apoio, inclusive durante a aproximação da borda de 42 u. |
| Face acima de 65 e até 96 u | Escalada assistida quando se pressiona **Espaço** com direção para a face, ainda sobre o chão. A cápsula tem 0,12 s de preparação junto à face. A subida exige topo sólido, espaço e área de apoio de 36 u verificada por sondagens, e cobra o custo de um salto. A pose de apoio com braços fica para a produção artística. |
| Patamar estreito | Verifica o chão sob o centro da cápsula e valida a quina com a forma real. O teste usa um apoio de 10 u de largura × 32 u de altura. Caminhar sobre ele mantém o ritmo horizontal dos trechos livres em 96% do passo normal, com tempo adicional para vencer a altura. |
| Agachado | Transpõe degraus de até 24 u usando a cápsula de 106 u. **Espaço** permite um pulo baixo a 245 u/s de impulso inicial, limitado pelo teto, com o custo normal de salto. A cápsula permanece baixa durante o voo e a postura só pode voltar a subir com espaço livre. |

As escadas são atravessadas mantendo a passada de caminhada ou corrida entre os degraus. Cada ressalto usa as próprias sondagens. Os pontos do percurso e o tempo acumulado em segundos podem ser registrados pelo parâmetro `debug_events` do Inspector para a futura especificação de animação. A colisão é testada na previsão e em cada trecho efetivo. A assistência continua sujeita à mesma máscara de terreno, com os filtros de plataforma unidirecional, inimigo e perigo.

### Como avaliar esta revisão

Abra `res://tests/TerrainTraversalTest.tscn` na Godot 4.7.2 e pressione **F6**. Os patamares manuais são 4, 8, 16, 24, 32, 42, 56, 65, 80, 96 e 112 u. As alturas quase idênticas seguem cobertas na suíte de limites e deram lugar a casos mais espaçados no seletor. Use **Esquerda** e **Direita** para reiniciar a estação de lados opostos.

- Em **42 u**, suba, aproxime-se da borda e solte a direção enquanto ainda está sobre o topo.
- Em **65 u**, segure a direção durante a pausa na borda para descer. Em **96 u**, pressione **Espaço** junto à face para subir e mantenha a direção na outra borda para testar a queda.
- Percorra **Escada regular**, **Escada irregular** e **Apoio estreito** caminhando e correndo nos dois sentidos. O controle **Prévia dos degraus altos** torna visíveis as artes de referência dos degraus altos.
- Em **Teto baixo**, segure **S** antes do teto. Em **Pulo agachado**, mantenha **S** e pressione **Espaço** pouco antes do vão de 28 u.

### Verificações da revisão

A cópia versionada passou nas 880 verificações da suíte de Terrain Traversal a 30 e 60 FPS fixos. As suítes de Auto Step-Up, combate e Corteceiro também passaram. A travessia de 180 u com o apoio estreito de 10 × 32 u levou 61 passos de física em ambos os sentidos, cerca de 0,12 s acima da referência de 200 u/s em terreno plano. A cena dedicada foi percorrida com entrada simulada em Forward+/D3D12. A caminhada em Elyndor transpôs os dois degraus de 32 u do trecho de floresta nos dois sentidos sem entrar em queda. A avaliação manual da sensação de movimento segue aberta.

O usuário validou a movimentação e pediu um pulo agachado um pouco mais alto. O impulso subiu de 235 para 245 u/s. No ensaio plano a 60 Hz, o ápice foi de 32,72 u e o avanço do comando ao novo apoio foi de 49,52 u a 90 u/s. A [lista técnica](TERRAIN_TRAVERSAL_CHECKLIST.md) e o [checklist visual](animation_tracker.html) passam a orientar a produção de arte.

## Histórico — primeira integração das animações

As tabelas, os parâmetros e os resultados a seguir registram a primeira implementação. Para avaliar o projeto atual, use a revisão de movimentação acima.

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
