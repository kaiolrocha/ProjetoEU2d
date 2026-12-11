# ProjetoEU2d — Checklist técnico de animações

[Checklist interativo](animation_tracker.html) · [Sprite-mestre](sprite_master.png) · [Arte conceitual](arte_conceitual.png)

Fonte oficial de planejamento, produção e aprovação. São 162 fichas, com 23 na Etapa 1. O checklist em HTML também reúne 26 referências implementadas para revisão. As faixas, as trajetórias completas, os tempos e os testes estão na seção **Implementação vigente e validada** de `TERRAIN_TRAVERSAL_SPEC.md` no workspace. O padrão de imagem está em `ANIMATION_SPEC.md`.

**Aprovada** registra aceitação em jogo. **Em teste** indica arte importada que aguarda avaliação. **Refazer arte** refere-se à arte provisória em revisão. **Folha local** e **Pose local** indicam origem disponível para revisão. **Medir protótipo** exige medir a geometria, o tempo e os contatos antes de produzir. **Reuso a decidir** exige comparar a técnica relacionada. Uma contagem prevista é estimativa até a aprovação das poses-chave.

## Preparação e critérios de aprovação

- [x] P0 · Conferir o estado da implementação, recursos, origens e contrato de imagem.
- [x] P1 · Usuário validou a movimentação. O ajuste do pulo agachado foi verificado no jogo.
- [ ] Aprovar poses-chave antes dos intermediários. Medir pivô, solas e palmas em carga por pose. Registrar primeiro contato, transferência e liberação.
- [ ] Conferir identidade, lateralidade, escala anatômica, cor, perfil e continuidade com a passada de entrada e de saída.
- [ ] Normalizar cada frame à mesma geometria e inspecionar alfa, margens e células. Remover cenário e guias da saída.
- [ ] Conferir apoios e transições na Godot nos dois sentidos. Registrar aprovação do usuário por sequência.

**Gabarito de revisão.** X avança na direção do movimento e Y cresce para baixo. A face ou o lábio fica em X = 0 e o piso de partida em Y = 0. No canvas 512 × 512, converta o contato em relação ao pivô: `canvas_x = 256 + (Xc − Xp)/0,515`, `canvas_y = 448 + (Yc − Yp)/0,515`. Use a escala de referência e a margem mínima de 8 px. A geometria do degrau serve como guia de conferência.

## Poses-chave da Etapa 1

No perfil-base, X = 0 é a face ou o lábio, X positivo é para a direita e Y positivo é para baixo. As cotas abaixo são gabaritos de revisão. As posições propostas de sola e palma precisam ser aprovadas com a pose no jogo.

- [ ] **Subidas de 32 e 42 u.** Conferir posterior em Y = 0, líder no topo em Y = −32 ou −42 u, transferência e saída. Use o topo com X positivo para o ponto de carga do líder. Compare primeiro 42 u com a folha de referência já existente.
- [ ] **Subidas altas de 56 e 65 u.** Mostrar preparação abaixo, alcance da líder, topo e transferência sem alongar a perna ou antecipar a soltura da posterior. Em 65 u, revisar o ANIM-022 no quadro em que a sola líder recebe peso.
- [ ] **Descidas de 16, 32, 42 e 65 u.** Fixar a posterior no topo em Y = 0, colocar a líder no nível de destino (+16/+32/+42/+65 u) no contato e liberar posterior depois. Capturar passagem contínua de 63/64 u e pausa em 65 u.
- [ ] **Tampo de 10 × 32 u.** Marcar face inicial em X = 0, face de saída em X = +10, topo em Y = −32 u e piso em Y = 0. Mostrar carga na parte central da sola dentro do tampo. Manter mãos livres durante as duas trocas.
- [ ] **Escalada de 96 u.** Preparar com as solas em Y = 0, aproximar a primeira palma da quina (0, −96), confirmar a segunda, sustentar durante tração, colocar joelho/pé no topo e liberar as mãos após a transferência. Conferir a janela de 0,12 s na face e a saída física em X = +24 u no perfil medido.
- [ ] **Agachado até 24 u.** Conferir o alcance de ambas as solas no gabarito de teto baixo. Na subida o líder assenta em Y = −24 u; na descida, em Y = +24 u. Preservar a cápsula de 106 u e o gesto contido das mãos.
- [ ] **Pulo agachado.** Aprovar a última sola no impulso, uma pose aérea compacta perto do ápice de 32,72 u e a absorção no primeiro apoio. Testar no plano e no vão de 28 u, com saída parada e móvel. As mãos ficam livres.
- [ ] **Caminhada e corrida em escada.** Mostrar a troca de pé líder de um degrau para o outro sem reiniciar a pose anterior. Usar trechos de 50 u no gabarito regular e irregular, alternando altura das solas conforme o piso real.
- [ ] **Chegada à borda, espera e soltura.** Registrar sola no lado seguro, centro estável durante a pausa, soltura do último pé e entrada aérea. Em 42 u, conferir repouso quando a direção é solta. Em 65 e 96 u, conferir a pausa e o comportamento próprio de cada altura.
- [ ] **Variantes de corrida.** Comparar apoio, comprimento da passada e tempo da execução em 32, 42 e 65 u com as perfis do protótipo a 400 u/s. Aprovar a saída diretamente ligada ao ciclo vigente.

Em cada revisão, registre tempo ou quadro, posição do pivô, coordenadas das duas solas e das palmas quando carregadas, ordem de contato e ordem de liberação. Compare identidade, calçado, cor da roupa e tatuagens com o sprite-mestre sob a mesma luz. O avanço físico e a elevação da cápsula vêm do percurso do jogo. Consulte os perfis na especificação técnica; cada duração vale para a velocidade e a geometria registradas.

## Etapa 1 — Arte sobre física validada

### `step_up_low`

- **Em teste · `step_up_low.png`** · 6 quadros.
- **Gabarito e faixa** · Acima de 4 até 12 u · gabarito 8 u
- **Percurso** · 50 u em 0,257 s a pé no gabarito
- **Apoios** · Pés. Posterior sustenta embaixo. Líder faz elevação curta e assenta no topo antes de receber o peso. Mãos. Livres, com balanço de caminhada.
- **Ordem dos quadros em teste** · 001 aproximação, 002 flexão curta, 003 elevação do líder, 004 contato no topo, 005 transferência e liberação posterior, 006 saída.
- Folha fornecida de 1536 × 1024 px, ordem por linhas, redução uniforme de 0,64 e saída RGBA de 512 × 512. O contato 004 acompanha o fim da elevação que libera a quina. Conferir 8 e 12 u em jogo.

### `step_up_mid`

- **Em teste · `strep_up_mid.png`** · 8 quadros.
- **Gabarito e faixa** · Acima de 12 até 24 u · gabarito 24 u
- **Percurso** · 50 u em 0,310 s a pé no gabarito
- **Apoios** · Pés. Posterior permanece apoiado até o líder passar pela quina e assentar no topo. Mostrar a transferência antes de recolher a perna posterior. Mãos. Livres, equilibrando a transferência.
- **Ordem dos quadros em teste** · 001 aproximação, 002 flexão, 003 elevação do líder, 004 passagem pela quina, 005 contato no topo, 006 transferência, 007 avanço do posterior, 008 saída.
- Na integração, folha chamada `strep_up_mid.png`, de 1774 × 887 px (4 × 2). Também existe arquivo local chamado `step_up_mid.png`; a grafia na entrega é mantida como registro de origem. Contato 005 ao fim da elevação. Aguarda avaliação do usuário.

### `step_up_32`

- **Em teste · `step_up_32.png`** · 10 quadros.
- **Gabarito e faixa** · Acima de 24 até 32 u · gabarito 32 u
- **Percurso** · 50 u em 0,337 s a pé · X −38 → −19,45 → −9,50 → +12
- **Apoios** · Pés. Posterior sustenta embaixo. Líder eleva, passa pela quina e assenta. Separar o início da transferência, a soltura posterior e a recuperação. Mãos. Livres durante todo o movimento.
- **Ordem dos quadros em teste** · 001 aproximação, 002 flexão com o posterior apoiado, 003 elevação inicial do líder, 004 líder passa pela quina, 005 preparação da sola para o topo, 006 contato, 007 transferência, 008 liberação posterior, 009 avanço da segunda perna, 010 saída.
- Folha de 1536 × 1024 px (5 × 2). Contato 006 ao fim da elevação. Aguarda avaliação do usuário.

### `micro_step_down`

- **Aprovada · `micro_step_down.png`** · 4 quadros (`micro_step_down_001.png` a `micro_step_down_004.png`).
- **Gabarito e faixa** · >4–16 u · gabarito 16 u · checar 8 u
- **Percurso** · 42,61 u a 8 u · 45,81 u a 16 u
- **Apoios** · Pés. Posterior sustenta em cima · líder assenta embaixo · posterior solta sem salto. Mãos. Livres.
- **Poses a avaliar** · Perna de sustentação; pé livre procura piso; contato inferior; transferência.
- [x] Aprovada pelo usuário em jogo. A aprovação é da sequência. A revisão histórica de quadros individuais permanecia sem marcações.

### `step_down`

- **Aprovada · `step_down.png`** · 6 quadros (`step_down_001.png` a `step_down_006.png`).
- **Gabarito e faixa** · >16–32 u · gabarito 32 u · checar 17/24
- **Percurso** · 46,21–52,21 u para 17–32 u · X −19 → +33,21 a 32 u · 0,285 s a pé em 32 u
- **Apoios** · Pés. Posterior sustenta junto ao lábio · líder recebe carga embaixo · posterior recolhe. Mãos. Livres, sem tocar a face.
- **Poses a avaliar** · Perna de sustentação; pé livre procura piso; contato inferior; transferência.
- [x] Aprovada pelo usuário em jogo. A aprovação é da sequência. A revisão histórica de quadros individuais permanecia sem marcações.

### `high_step_up`

- **Em teste · `high_step_up.png`** · 6 quadros.
- **Gabarito e faixa** · >32–42 u · referência 42 u · checar 33 u no motor
- **Percurso** · 50 u a 42 u · X −38 → +12, com elevação maior que em 32 u · 0,371 s a pé em 42 u
- **Apoios** · Pés. Posterior plantado na preparação · líder toca topo antes do avanço do corpo. Mãos. Livres, equilibram o tronco.
- **Poses a avaliar** · Elevação acentuada do joelho; apoio do pé; elevação do quadril; saída.

### `high_step_down`

- **Em teste · `high_step_down.png`** · 8 quadros.
- **Gabarito e faixa** · >32–42 u · referência 42 u · checar 33 u no motor
- **Percurso** · 53,41 u a 42 u · X −19 → +34,41 · 0,318 s a pé em 42 u
- **Apoios** · Pés. Posterior flexiona no topo · líder alcança o piso inferior e carrega antes da próxima passada. Mãos. Livres.
- **Poses a avaliar** · Flexão controlada da perna superior; extensão inferior; transferência; saída.

### `tall_step_up`

- **Em teste · `tall_step_up.png`** · 12 quadros.
- **Gabarito e faixa** · >42–65 u · preparar 56 u e conferir 63–65 u
- **Percurso** · 50 u a 56/65 u · a 65 u a cápsula sobe em X −19,45 antes de cruzar · 0,492 s a pé em 65 u
- **Apoios** · Pés. Posterior carregado embaixo · líder alcança topo · transferência libera posterior. Conferir ANIM-022 em 65 u. Mãos. Livres · separar da escalada.

#### Quatro poses-chave de `tall_step_up` v1.0

Gabarito de 56 u, piso inferior Y = 0, topo Y = −56 u, quina X = 0. A separação das solas na pose de duplo apoio é de 108,74 px. Use a esquerda anatômica como líder e a direita como sustentação inicial neste lote. Mãos livres para equilíbrio. Caminhada a 200 u/s, avanço de 50 u (X −38 → +12), sem loop. A referência de 0,492 s pertence à rota de 65 u. O gabarito define quatro poses-chave para conferir na sequência integrada.

1. **001 · Preparação apoiada.** Pé direito plantado e joelho direito fletido. A perna esquerda começa a subir. Inclinar moderadamente o tronco, com cabeça para a direção da passada e braços livres.
2. **002 · Contato superior.** A sola esquerda vence a quina e assenta no topo. Flexionar quadril e joelho esquerdos, com o direito ainda sustentando no piso inferior. Validar os 108,74 px entre os apoios sem alongar as pernas.
3. **003 · Transferência e liberação.** Manter a sola esquerda ancorada e iniciar extensão do joelho esquerdo. Quadril e tronco acompanham a elevação física. A direita solta depois da troca de carga e prepara a recuperação.
4. **004 · Saída.** A esquerda carrega no topo. A direita vence a quina e avança. Tronco, quadril e braços retomam a dinâmica de `walk` v2.0, em passada contínua.

Depois de aprovar as poses, usar os eventos de aproximação, preparo, elevação inicial e pronunciada do líder, passagem pela quina, preparação da sola, contato, transferência, extensão, liberação, recuperação e saída. A sequência dessas ocorrências serve para planejar os intermediários. Gerar primeiro `tall_step_up_keymaster.png` como grade 2 × 2 em ordem de leitura, preferencialmente 2048 × 2048 px, com células de 1024 px e normalização posterior. Referências diretas: `walk` v2.0 e as variantes inferiores quando aprovadas. Validar 56, 63, 64 e 65 u nas duas direções, com atenção especial à margem e ao ANIM-022.

O pé inferior só cabe até 28,84 u abaixo do pivô com a margem de 8 px. Localize o duplo apoio num momento compatível no percurso, mantenha a sola posterior até a transferência e registre incompatibilidades se os tempos físicos impedirem a pose.

### `tall_step_down`

- **Em teste · `tall_step_down.png`** · 12 quadros.
- **Gabarito e faixa** · >42–65 u · preparar 56 u e conferir 63–65 u
- **Percurso** · 53,41 u a 56/65 u · ΔX = 0 na pausa de 0,10 s em 65 u · 0,496 s a pé em 65 u
- **Apoios** · Pés. Posterior carrega até iniciar descida · líder recebe peso embaixo · posterior solta depois. Mãos. Livres, contrapõem a descida.

### `narrow_step_over`

- **Planejamento** · ID histórico do catálogo para a referência de apoio estreito. A física de subida e descida está validada. A família TR-021 e suas variantes de arte aguardam contrato validado.
- **Gabarito físico vigente** · Tampo de 10 u de largura × 32 u de altura.
- **Percurso** · 81,58 u na soma dos planos, X −38,33 → +1,35 → +43,25 · apoio curto em X 0–10
- **Apoios** · Pés. Líder no tampo entre X 0 e +10 · encurtar passada · primeiro pé de saída procura chão além do tampo. Mãos. Livres · oscilação pequena.
- **Poses atuais aceitas para esta etapa · `narrow_step_over_mid`** · Reutiliza as poses de subida e descida. Caminhada, 0 SP adicionais. Em 32 × 10 u, plano contínuo de 81,58 u em 0,4884 s, com chegada ao topo no marco de 0,2548 s. Testar nos dois sentidos nas estações TR-021 de `TerrainTraversalTest.tscn`.
- **Poses futuras · 10 quadros estimados** · Preparação sobre o pé posterior, contato parcial do líder no tampo, transferência de peso para uma sola, contato do outro pé no piso de saída, liberação do tampo e retomada da caminhada. Conferir os apoios e o encaixe no canvas se a produção for retomada.

### Estudo de transposição de obstáculos (TR-021)

- **Conceito aprovado** · `step_over` passa direto, `narrow_step_over` usa um apoio intermediário e `running_hurdle` passa em voo curto. A [matriz e as fichas candidatas](TERRAIN_TRAVERSAL_SPEC.md#estudo-tr-021--famílias-de-transposição-de-obstáculos) incluem estimativas de quadros e controles da física vigente.
- **Antes de produzir** · Validar trajetória, pivô, apoios e saída nas duas direções. Aprovar contrato físico, escolha das variantes, laterais e gabaritos. Para o hurdle, aprovar acionamento e custo. Usar a referência de 10 × 32 u primeiro e manter as variantes fora da contagem de aprovações até revisão dos ensaios.

### `assisted_climb`

- **A produzir** · contagem após poses-chave.
- **Gabarito e faixa** · >65–96 u · preparar 96 u · checar 80 u
- **Percurso** · 62 u a 96 u, X −38 → −19,45 → −9,50 → +24 · 0,12 s de preparo parado · 0,830 s a pé em 96 u
- **Apoios** · Pés. Pés no piso no preparo · pé ou joelho líder chega ao topo · segundo pé só sobe na transferência. Mãos. Proposta de pose: mão próxima pega a quina, segunda mão confirma · fixas durante carga · soltar após apoio superior. Hoje a cápsula guia a subida.

### `crouch_step_up`

- **A produzir** · 6 quadros (`crouch_step_up_001.png` a `crouch_step_up_006.png`).
- **Gabarito e faixa** · >4–24 u · preparar 24 u · checar 8/16 u
- **Percurso** · 50 u a 24 u, X −38 → +12 · 0,628 s agachado
- **Apoios** · Pés. Posterior sustenta baixo · líder assenta no topo sem estender tronco · segundo pé recolhe. Mãos. Livres, contidas sob o teto.

### `crouch_step_down`

- **A produzir** · 6 quadros (`crouch_step_down_001.png` a `crouch_step_down_006.png`).
- **Gabarito e faixa** · >4–24 u · preparar 24 u · checar 8/16 u
- **Percurso** · 49,01 u a 24 u, X −19 → +30,01 · 0,559 s agachado
- **Apoios** · Pés. Posterior sustenta em cima · líder absorve o contato inferior com joelho flexionado. Mãos. Livres.

### `crouch_hop_start`

- **A produzir** · contagem após poses-chave.
- **Gabarito e faixa** · Piso plano · ponto inicial em 0 u
- **Percurso** · 0 ao preparar parado · em marcha usar avanço real de 90 u/s até soltar
- **Apoios** · Pés. Solas no piso na flexão · último apoio solta no impulso. Mãos. Livres, cotovelos recolhidos.

### `crouch_hop_air`

- **A produzir** · contagem após poses-chave.
- **Gabarito e faixa** · Ápice medido 32,72 u · validar vão de 28 u e teto da cena
- **Percurso** · 49,52 u do comando ao novo apoio no plano a 90 u/s · parado, ΔX = 0 · 33 passos a 60 Hz entre comando e novo apoio, incluindo preparo e contato
- **Apoios** · Pés. Livres entre impulso e contato · manter pernas recolhidas. Mãos. Livres, junto ao tronco.

### `crouch_hop_land`

- **A produzir** · contagem após poses-chave.
- **Gabarito e faixa** · Piso de saída na mesma cota no gabarito
- **Percurso** · Retomar até 90 u/s após contato · parada se direção solta
- **Apoios** · Pés. Líder ou as duas solas tocam · absorver baixo · sair para ciclo ou repouso agachado. Mãos. Livres.

### `walk_stairs_up`

- **A produzir** · 8 quadros (`walk_stairs_up_001.png` a `walk_stairs_up_008.png`).
- **Gabarito e faixa** · Regular +16 u · irregular com subidas de 8, 31, 32, 33 e 56 u nos dois sentidos
- **Percurso** · 50 u entre faces consecutivas no gabarito · usar largura do piso real
- **Apoios** · Pés. Alternar líder · pé carregado permanece na sua cota até transferir. Mãos. Livres, caminhada.

### `walk_stairs_down`

- **A produzir** · 8 quadros (`walk_stairs_down_001.png` a `walk_stairs_down_008.png`).
- **Gabarito e faixa** · Regular −16 u · irregular com descidas de 8, 31, 32, 33 e 56 u nos dois sentidos
- **Percurso** · 50 u entre faces no gabarito · preservar passada curta quando necessário
- **Apoios** · Pés. Posterior sustenta acima · líder alterna apoio inferior por passada. Mãos. Livres.

### `run_stairs_up`

- **A produzir** · 8 quadros (`run_stairs_up_001.png` a `run_stairs_up_008.png`).
- **Gabarito e faixa** · 16 u na regular · até 56 u na irregular
- **Percurso** · 50 u entre faces no gabarito · usar velocidade e fase real
- **Apoios** · Pés. Alternar pausas de apoio · antecipar a passada, mantendo contato real na transferência. Mãos. Livres, contrapasso de corrida.

### `run_stairs_down`

- **A produzir** · 8 quadros (`run_stairs_down_001.png` a `run_stairs_down_008.png`).
- **Gabarito e faixa** · 16 u na regular · até 56 u na irregular
- **Percurso** · 50 u entre faces no gabarito · ritmo depende da velocidade real
- **Apoios** · Pés. Sola anterior carrega até a posterior alcançar o próximo plano · não saltar patamares por padrão. Mãos. Livres, compensação da frenagem.

### `edge_approach`

- **A produzir** · 4 quadros (`edge_approach_001.png` a `edge_approach_004.png`).
- **Gabarito e faixa** · 65 u com destino válido · >65 u ou sem apoio alcançável
- **Percurso** · 18,46 u no perfil de 65 u (X −19 → −0,54) · depois 0,10 s sem avanço
- **Apoios** · Pés. Encurtar última passada · pés no lado seguro até a decisão. Mãos. Livres.

### `edge_idle`

- **A produzir** · 6 quadros (`edge_idle_001.png` a `edge_idle_006.png`).
- **Gabarito e faixa** · Parado na borda · teste em 42 u ao soltar direção
- **Percurso** · 0 u em espera
- **Apoios** · Pés. Solas no lado seguro, pequena variação interna de carga. Mãos. Livres.

### `edge_fall_forward`

- **A produzir** · 6 quadros (`edge_fall_forward_001.png` a `edge_fall_forward_006.png`).
- **Gabarito e faixa** · >65 u ou sem destino alcançável · teste de 96 u
- **Percurso** · Em 96 u, X −18,33 → −0,50 na pausa → +2,60 na soltura · novo piso em X +92,60 no ensaio andando
- **Apoios** · Pés. Último pé libera o topo · pés livres até novo contato. Mãos. Livres · eventual agarramento usa técnica própria.

## P3 — Aterrissagens e quedas controladas

### `landing_prepare`

- **Folha local · `landing_prepare.png`** · 4 quadros (`landing_prepare_001.png` a `landing_prepare_004.png`).
- **Gabarito e faixa** · ∆Y restante até piso confirmado
- **Percurso** · Medir previsão do trecho aéreo pela velocidade.
- **Apoios** · Pés. Pés livres, orientam solas para o piso. Mãos. Livres, preparam equilíbrio.

### `land_light`

- **Folha local · `landing_light.png`** · 4 quadros (`land_light_001.png` a `land_light_004.png`).
- **Gabarito e faixa** · ∆Y = 0 no contato · classe de impacto leve
- **Percurso** · Medir saída com velocidade residual.
- **Apoios** · Pés. Contato e flexão leve, transferência à passada. Mãos. Livres.

### `land_medium`

- **Folha local · `lading_medium.png`** · 6 quadros (`land_medium_001.png` a `land_medium_006.png`).
- **Gabarito e faixa** · ∆Y = 0 no contato · impacto médio a calibrar
- **Percurso** · Medir frenagem após o pouso.
- **Apoios** · Pés. Uma sola e depois a segunda ou contato duplo, com flexão. Mãos. Livres, equilibram.

### `land_heavy`

- **Folha local · `landing_heavy.png`** · 8 quadros (`land_heavy_001.png` a `land_heavy_008.png`).
- **Gabarito e faixa** · ∆Y = 0 no contato · impacto alto a calibrar
- **Percurso** · Medir frenagem segundo velocidade de impacto.
- **Apoios** · Pés. Solas recebem carga e joelhos flexionam profundamente. Mãos. Livres · palma só se a recuperação a exigir.

### `land_critical`

- **Folha local · `landing-critical.png`** · 12 quadros (`land_critical_001.png` a `land_critical_012.png`).
- **Gabarito e faixa** · ∆Y = 0 no contato · intensidade pela velocidade
- **Percurso** · Medir recuo ou compressão após o pouso.
- **Apoios** · Pés. Solas absorvem primeiro · joelho pode tocar depois. Mãos. Palma pode amparar após impacto · indicar a carga.

### `controlled_drop`

- **Folha local · `controlled_drop.png`** · 6 quadros (`controlled_drop_001.png` a `controlled_drop_006.png`).
- **Gabarito e faixa** · Estudo histórico >64–160 u · hoje >65 u usa queda
- **Percurso** · Medir saída da borda, voo e apoio inferior.
- **Apoios** · Pés. Último apoio superior, soltura e novo apoio embaixo. Mãos. Livres, sem agarrar a quina.
- **Poses a avaliar** · Preparação junto à borda; liberação; postura aérea; transição para preparação de pouso.

### `land_forward_recovery`

- **Folha local · `land_forward_recovery_gemini.png`** · 6 quadros (`land_forward_recovery_001.png` a `land_forward_recovery_006.png`).
- **Gabarito e faixa** · Mesmo piso após pouso
- **Percurso** · Medir passos corretivos à frente.
- **Apoios** · Pés. Dianteiro recebe desequilíbrio · segundo recupera base. Mãos. Livres.

### `land_backward_recovery`

- **Folha local · `land_backward_recovery_gemini.png`** · 6 quadros (`land_backward_recovery_001.png` a `land_backward_recovery_006.png`).
- **Gabarito e faixa** · Mesmo piso após pouso
- **Percurso** · Medir passo corretivo para trás.
- **Apoios** · Pés. Posterior busca apoio · dianteiro amortece a rotação. Mãos. Livres.

### `land_to_run`

- **Folha local · `land_to_run_gemini.png`** · 6 quadros (`land_to_run_001.png` a `land_to_run_006.png`).
- **Gabarito e faixa** · Mesmo piso ou continuação válida do apoio
- **Percurso** · Medir até o primeiro ciclo de corrida.
- **Apoios** · Pés. Líder absorve e abre primeira passada. Mãos. Livres, passam à corrida.

### `land_to_crouch`

- **Folha local · `land_to_crouch_gemini.png`** · 6 quadros (`land_to_crouch_001.png` a `land_to_crouch_006.png`).
- **Gabarito e faixa** · Piso e folga para cápsula de 106 u
- **Percurso** · Medir saída parada e a primeira passada baixa.
- **Apoios** · Pés. Solas amortecem e ficam carregadas em postura baixa. Mãos. Livres, recolhidas.

### `landing_stumble`

- **Folha local · `landing_stumble_gemini.png`** · 8 quadros (`landing_stumble_001.png` a `landing_stumble_008.png`).
- **Gabarito e faixa** · Mesmo piso após pouso instável
- **Percurso** · Medir passos até perder ou retomar controle.
- **Apoios** · Pés. Líder procura apoio · pé móvel pode deslizar. Mãos. Livres · chão só se houver queda.

### `landing_stumble_recovery`

- **Folha local · `landing_stumble_recovery_gemini.png`** · 6 quadros (`landing_stumble_recovery_001.png` a `landing_stumble_recovery_006.png`).
- **Gabarito e faixa** · Piso corretivo após tropeço
- **Percurso** · Medir último passo até base estável.
- **Apoios** · Pés. Plantar pé corretivo e equilibrar no segundo. Mãos. Livres, retomam guarda.

## P4 — Subidas e descidas apoiadas

### `mantle_low`

- **Reuso a decidir** · 10 quadros (`mantle_low_001.png` a `mantle_low_010.png`).
- **Gabarito e faixa** · >65–96 u como referência da escalada vigente
- **Percurso** · Comparar ao gabarito de 96 u e 62 u · medir variante se distinta.
- **Apoios** · Pés. Inferior impulsiona · joelho/pé chega ao topo · transferir carga. Mãos. Palmas ancoram e liberam após a base firmar.
- **Poses a avaliar** · Antecipação; mão apoiada; impulso perna; transferência; saída.

### `mantle_high`

- **Medir protótipo** · 12 quadros (`mantle_high_001.png` a `mantle_high_012.png`).
- **Gabarito e faixa** · >96–160 u conceituais
- **Percurso** · Medir tração na face e avanço após liberar cápsula.
- **Apoios** · Pés. Pé de face se válido · joelho/pé no topo antes de levantar. Mãos. Duas mãos carregam primeiro na quina.
- **Poses a avaliar** · Alcance; mãos apoiadas; tração/impulso; joelho/apoio no topo; recuperação.

### `mantle_down`

- **Medir protótipo** · 10 quadros (`mantle_down_001.png` a `mantle_down_010.png`).
- **Gabarito e faixa** · Topo até destino terrestre ao alcance
- **Percurso** · Medir giro, rebaixamento e eventual soltura aérea.
- **Apoios** · Pés. Apoios no topo até o giro · pés procuram piso inferior. Mãos. Mãos fixas no topo · soltar com apoio inferior.
- **Poses a avaliar** · Mãos apoiadas; rebaixamento; pé alcança piso ou liberação controlada; recuperação.

## P5 — Integração com Ledge Grab

### `ledge_descend`

- **Medir protótipo** · 12 quadros (`ledge_descend_001.png` a `ledge_descend_012.png`).
- **Gabarito e faixa** · Do topo à âncora de suspensão · ∆Y conforme alcance
- **Percurso** · Medir giro em torno do lábio.
- **Apoios** · Pés. Pés sustentam em cima e liberam antes da suspensão. Mãos. Mãos pegam quina antes de perder os pés.
- **Poses a avaliar** · Aproximação/giro; mãos ancoradas; corpo baixa; pose `ledge_idle` aprovada.

### `mantle_to_ledge`

- **Medir protótipo** · 8 quadros (`mantle_to_ledge_001.png` a `mantle_to_ledge_008.png`).
- **Gabarito e faixa** · Topo perdido · âncora de suspensão ainda válida
- **Percurso** · Medir retorno à suspensão.
- **Apoios** · Pés. Retirar pé ou joelho do topo perdido. Mãos. Mão firme mantém carga · segunda recupera.

### `ledge_climb_to_walk`

- **Medir protótipo** · 6 quadros (`ledge_climb_to_walk_001.png` a `ledge_climb_to_walk_006.png`).
- **Gabarito e faixa** · Da âncora até o topo
- **Percurso** · Medir tração e primeira passada de caminhada.
- **Apoios** · Pés. Joelho/pé planta e outro abre caminhada. Mãos. Soltam após transferir carga ao pé.

### `ledge_climb_to_run`

- **Medir protótipo** · 8 quadros (`ledge_climb_to_run_001.png` a `ledge_climb_to_run_008.png`).
- **Gabarito e faixa** · Da âncora ao topo com pista de corrida
- **Percurso** · Medir tração e primeira passada de corrida.
- **Apoios** · Pés. Base superior antes da aceleração. Mãos. Fixas na subida, livres na saída.

### `ledge_climb_to_crouch`

- **Medir protótipo** · 6 quadros (`ledge_climb_to_crouch_001.png` a `ledge_climb_to_crouch_006.png`).
- **Gabarito e faixa** · Da âncora ao topo com folga de 106 u
- **Percurso** · Medir subida e saída agachada.
- **Apoios** · Pés. Joelho/pé planta, segunda sola fixa a base baixa. Mãos. Palmas mantêm quina até transferência.

### `ledge_climb_abort`

- **Medir protótipo** · 8 quadros (`ledge_climb_abort_001.png` a `ledge_climb_abort_008.png`).
- **Gabarito e faixa** · Altura de interrupção relativa à âncora
- **Percurso** · Medir recuo ao apoio seguro.
- **Apoios** · Pés. Retirar pé livre · manter pé em carga se houver. Mãos. Manter ou recuperar mão firme · evitar soltar ambas.

### `ledge_grab_recovery`

- **Medir protótipo** · 8 quadros (`ledge_grab_recovery_001.png` a `ledge_grab_recovery_008.png`).
- **Gabarito e faixa** · Cota da mesma âncora
- **Percurso** · Medir balanço do tronco em torno da âncora.
- **Apoios** · Pés. Livres ou amortecem na parede válida. Mãos. Mão carregada fixa · estabilizar a outra.

### `ledge_to_mantle`

- **Medir protótipo** · 8 quadros (`ledge_to_mantle_001.png` a `ledge_to_mantle_008.png`).
- **Gabarito e faixa** · Da suspensão ao topo elegível
- **Percurso** · Medir alinhamento e avanço superior.
- **Apoios** · Pés. Livres/na face · joelho ou pé recebe topo. Mãos. Palmas passam de tração a pressão.

### `ledge_support_transfer`

- **Medir protótipo** · 8 quadros (`ledge_support_transfer_001.png` a `ledge_support_transfer_008.png`).
- **Gabarito e faixa** · Diferença entre duas âncoras alcançáveis
- **Percurso** · Medir distância entre os pontos de apoio.
- **Apoios** · Pés. Livres ou na face válida. Mãos. Destino pega antes de origem soltar.

## P6 — Corrida e parkour

### `run_step_up`

- **A produzir** · 6 quadros (`run_step_up_001.png` a `run_step_up_006.png`).
- **Gabarito e faixa** · >4–32 u · referência 32 u
- **Percurso** · 50 u e 0,180 s a 32 u com entrada 400 u/s
- **Apoios** · Pés. Posterior encurta · líder assenta antes da recuperação para corrida. Mãos. Livres, ritmo de corrida.

### `run_high_step_up`

- **A produzir** · 8 quadros (`run_high_step_up_001.png` a `run_high_step_up_008.png`).
- **Gabarito e faixa** · >32–65 u · checar 42/65 u
- **Percurso** · 50 u · 0,201 s a 42 u e 0,274 s a 65 u com entrada 400 u/s
- **Apoios** · Pés. Posterior sustenta primeiro · líder carrega no topo · marcar separado o caso de 65 u. Mãos. Livres.

### `run_mantle_low`

- **Medir protótipo** · 10 quadros (`run_mantle_low_001.png` a `run_mantle_low_010.png`).
- **Gabarito e faixa** · >65–96 u em estudo, com pista de aproximação
- **Percurso** · Medir corrida, redução junto à face e saída.
- **Apoios** · Pés. Última passada prepara pé/joelho no topo. Mãos. Palmas confirmam a quina antes da carga.

### `run_step_down`

- **A produzir** · 6 quadros (`run_step_down_001.png` a `run_step_down_006.png`).
- **Gabarito e faixa** · >16–32 u · referência 32 u
- **Percurso** · 52,21 u e 0,159 s a 32 u com entrada 400 u/s
- **Apoios** · Pés. Posterior libera depois de a líder alcançar abaixo. Mãos. Livres.

### `run_high_step_down`

- **A produzir** · 8 quadros (`run_high_step_down_001.png` a `run_high_step_down_008.png`).
- **Gabarito e faixa** · >32–65 u · checar 42/65 u
- **Percurso** · 53,41 u · 0,183 s a 42 u e 0,336 s a 65 u com corrida e pausa alta
- **Apoios** · Pés. Posterior absorve frenagem, líder recebe apoio inferior antes de retomar corrida. Mãos. Livres.

### `speed_vault`

- **Medir protótipo** · 10 quadros (`speed_vault_001.png` a `speed_vault_010.png`).
- **Gabarito e faixa** · Obstáculo estreito · medir altura e profundidade
- **Percurso** · Medir aproximação, largura e pouso além da peça.
- **Apoios** · Pés. Pés cruzam obstáculo e pousam no destino. Mãos. Mão de apoio toca topo e solta após cruzar.
- **Poses a avaliar** · Aproximação; contato da mão; passagem do corpo/pernas; liberação; saída/aterrissagem.

### `running_drop`

- **Medir protótipo** · 6 quadros (`running_drop_001.png` a `running_drop_006.png`).
- **Gabarito e faixa** · Borda com corrida e piso inferior validado
- **Percurso** · Medir deriva na saída e arco aéreo.
- **Apoios** · Pés. Último contato correndo · pés livres até pousar. Mãos. Livres.

### `landing_roll`

- **Medir protótipo** · 12 quadros (`landing_roll_001.png` a `landing_roll_012.png`).
- **Gabarito e faixa** · Piso de contato após impacto com impulso compatível
- **Percurso** · Medir avanço da rolagem.
- **Apoios** · Pés. Pé recebe contato, ombro/costas giram, pés recuperam base. Mãos. Mão pode orientar entrada · registrar se houver carga.
- **Poses a avaliar** · Entrada; contato/dissipação progressiva; recuperação e saída compatível.

### `landing_roll_to_run`

- **Medir protótipo** · 6 quadros (`landing_roll_to_run_001.png` a `landing_roll_to_run_006.png`).
- **Gabarito e faixa** · Piso contínuo na saída da rolagem
- **Percurso** · Medir até a primeira passada corrida.
- **Apoios** · Pés. Pé anterior assenta e acelera quando termina o giro. Mãos. Deixam o piso antes do contrapasso.

### `landing_roll_to_idle`

- **Medir protótipo** · 4 quadros (`landing_roll_to_idle_001.png` a `landing_roll_to_idle_004.png`).
- **Gabarito e faixa** · Mesmo piso da saída da rolagem
- **Percurso** · Medir frenagem · 0 em repouso.
- **Apoios** · Pés. Solas recuperam apoio e estabilizam. Mãos. Livres após sair da rolagem.

## P7 — Rampas, escadas, materiais e equilíbrio

### `walk_slope_up`

- **Medir protótipo** · 8 quadros (`walk_slope_up_001.png` a `walk_slope_up_008.png`).
- **Gabarito e faixa** · Rampa medida · ∆Y = −ΔX·tan θ
- **Percurso** · Medir avanço por ciclo no plano inclinado.
- **Apoios** · Pés. Solas seguem a inclinação · posterior empurra sem patinar. Mãos. Livres, caminhada.

### `walk_slope_down`

- **Medir protótipo** · 8 quadros (`walk_slope_down_001.png` a `walk_slope_down_008.png`).
- **Gabarito e faixa** · Rampa medida · ∆Y = +ΔX·tan θ
- **Percurso** · Medir passada sob frenagem.
- **Apoios** · Pés. Líder assenta abaixo e absorve · posterior faz rolagem da sola. Mãos. Livres, equilibram.

### `run_slope_up`

- **Medir protótipo** · 8 quadros (`run_slope_up_001.png` a `run_slope_up_008.png`).
- **Gabarito e faixa** · Rampa medida · ∆Y = −ΔX·tan θ
- **Percurso** · Medir ciclo com velocidade ajustada.
- **Apoios** · Pés. Sola de propulsão fixa · respeitar alcance do próximo apoio. Mãos. Livres, corrida.

### `run_slope_down`

- **Medir protótipo** · 8 quadros (`run_slope_down_001.png` a `run_slope_down_008.png`).
- **Gabarito e faixa** · Rampa medida · ∆Y = +ΔX·tan θ
- **Percurso** · Medir avanço sob gravidade e frenagem.
- **Apoios** · Pés. Líder amortece embaixo · voo breve só com trajetória válida. Mãos. Livres, corrida.

### `walk_uneven`

- **Medir protótipo** · 8 quadros (`walk_uneven_001.png` a `walk_uneven_008.png`).
- **Gabarito e faixa** · Perfil do piso alterna cotas medidas
- **Percurso** · Medir um ciclo no trecho irregular.
- **Apoios** · Pés. Alternar cotas das solas · manter a carregada no ponto atual. Mãos. Livres.

### `balance_walk`

- **Medir protótipo** · 8 quadros (`balance_walk_001.png` a `balance_walk_008.png`).
- **Gabarito e faixa** · Apoio estreito contínuo · medir largura e inclinação
- **Percurso** · Medir ciclo curto sobre o eixo do apoio.
- **Apoios** · Pés. Passos curtos, sola no eixo do apoio. Mãos. Livres, abertas.

### `balance_recovery`

- **Medir protótipo** · 6 quadros (`balance_recovery_001.png` a `balance_recovery_006.png`).
- **Gabarito e faixa** · Cota do apoio corretivo a medir
- **Percurso** · Medir correção até base estável.
- **Apoios** · Pés. Um pé plantado · outro amplia a base. Mãos. Livres, estabilizam.

### `slope_slide_enter`

- **Medir protótipo** · 4 quadros (`slope_slide_enter_001.png` a `slope_slide_enter_004.png`).
- **Gabarito e faixa** · Rampa · ∆Y acompanha plano
- **Percurso** · Medir início da perda de tração.
- **Apoios** · Pés. Posterior perde aderência · anterior recebe carga. Mãos. Livres, compensam aceleração.

### `slope_slide`

- **Medir protótipo** · 6 quadros (`slope_slide_001.png` a `slope_slide_006.png`).
- **Gabarito e faixa** · Rampa descendo · ∆Y = +ΔX·tan θ
- **Percurso** · Avanço pela velocidade de deslize e duração.
- **Apoios** · Pés. Solas deslizam sobre plano, sem passada plantada artificial. Mãos. Livres.

### `slope_slide_brake`

- **Medir protótipo** · 6 quadros (`slope_slide_brake_001.png` a `slope_slide_brake_006.png`).
- **Gabarito e faixa** · Rampa ou transição de piso
- **Percurso** · Medir distância até recuperar tração.
- **Apoios** · Pés. Dianteiro pressiona o plano e volta a travar a sola. Mãos. Livres, compensam recuo.

### `slope_slide_exit`

- **Medir protótipo** · 4 quadros (`slope_slide_exit_001.png` a `slope_slide_exit_004.png`).
- **Gabarito e faixa** · Fim da rampa ou piso de saída
- **Percurso** · Medir até o primeiro passo ou parada.
- **Apoios** · Pés. Sola da frenagem fixa · outra assume o novo apoio. Mãos. Livres.

### `walk_mud`

- **Medir protótipo** · 8 quadros (`walk_mud_001.png` a `walk_mud_008.png`).
- **Gabarito e faixa** · Piso de lama · afundamento a medir
- **Percurso** · Medir passada e tempo de soltura.
- **Apoios** · Pés. Sola carregada afunda · outro pé livre antes de retornar. Mãos. Livres.

### `run_mud`

- **Medir protótipo** · 8 quadros (`run_mud_001.png` a `run_mud_008.png`).
- **Gabarito e faixa** · Piso de lama · afundamento a medir
- **Percurso** · Medir avanço sob arrasto.
- **Apoios** · Pés. Sola impulsiona · outra libera e avança. Mãos. Livres, contrapasso forte.

### `walk_sand`

- **Medir protótipo** · 8 quadros (`walk_sand_001.png` a `walk_sand_008.png`).
- **Gabarito e faixa** · Areia · afundamento a medir
- **Percurso** · Medir passada e perda de tração.
- **Apoios** · Pés. Calcanhar afunda e sola recupera em seguida. Mãos. Livres.

### `run_sand`

- **Medir protótipo** · 8 quadros (`run_sand_001.png` a `run_sand_008.png`).
- **Gabarito e faixa** · Areia · afundamento a medir
- **Percurso** · Medir passada efetiva com arrasto.
- **Apoios** · Pés. Sola impulsiona contra areia · perna livre avança. Mãos. Livres, maior esforço.

### `walk_slippery`

- **Medir protótipo** · 8 quadros (`walk_slippery_001.png` a `walk_slippery_008.png`).
- **Gabarito e faixa** · Piso escorregadio, referência plana
- **Percurso** · Medir passada e deriva da sola.
- **Apoios** · Pés. Apoio alternado · deriva só quando a tração cai. Mãos. Livres, abertas.

### `slip_forward`

- **Medir protótipo** · 6 quadros (`slip_forward_001.png` a `slip_forward_006.png`).
- **Gabarito e faixa** · Cota do plano escorregadio
- **Percurso** · Medir deriva anterior até recuperar ou cair.
- **Apoios** · Pés. Sola carregada escapa à frente · outro pé corrige. Mãos. Livres.

### `slip_backward`

- **Medir protótipo** · 6 quadros (`slip_backward_001.png` a `slip_backward_006.png`).
- **Gabarito e faixa** · Cota do plano escorregadio
- **Percurso** · Medir deriva posterior até recuperar ou cair.
- **Apoios** · Pés. Sola carregada escapa para trás · outro pé abre base. Mãos. Livres, protegem sem apoiar antes da hora.

### `slip_recovery`

- **Medir protótipo** · 6 quadros (`slip_recovery_001.png` a `slip_recovery_006.png`).
- **Gabarito e faixa** · Cota do apoio corretivo
- **Percurso** · Medir passo final até cessar deriva.
- **Apoios** · Pés. Primeira sola estável trava · segunda recupera base. Mãos. Livres, voltam à guarda.

### `foot_stuck_release`

- **Medir protótipo** · 6 quadros (`foot_stuck_release_001.png` a `foot_stuck_release_006.png`).
- **Gabarito e faixa** · Piso aderente · afundamento a medir
- **Percurso** · Medir avanço após liberação da sola.
- **Apoios** · Pés. Pé preso fixo até soltar · outro suporta a tração. Mãos. Livres.

### `unstable_surface_balance`

- **Medir protótipo** · 8 quadros (`unstable_surface_balance_001.png` a `unstable_surface_balance_008.png`).
- **Gabarito e faixa** · Cota variável do suporte
- **Percurso** · Medir correção relativa ao suporte em movimento.
- **Apoios** · Pés. Solas acompanham suporte e alternam carga. Mãos. Livres.

### `edge_look_down`

- **Medir protótipo** · 6 quadros (`edge_look_down_001.png` a `edge_look_down_006.png`).
- **Gabarito e faixa** · Topo seguro, cota inferior variável
- **Percurso** · ΔX = 0 enquanto observa.
- **Apoios** · Pés. Solas no topo · inclinar tronco sem cruzar margem. Mãos. Livres.

### `edge_brake`

- **Medir protótipo** · 8 quadros (`edge_brake_001.png` a `edge_brake_008.png`).
- **Gabarito e faixa** · Topo antes de queda · profundidade variável
- **Percurso** · Medir frenagem com velocidade de entrada.
- **Apoios** · Pés. Plantar sola no lado seguro. Mãos. Livres, contrapeso.

### `edge_balance`

- **Medir protótipo** · 8 quadros (`edge_balance_001.png` a `edge_balance_008.png`).
- **Gabarito e faixa** · Cota do lábio enquanto apoiado
- **Percurso** · Medir oscilação do corpo com margem disponível.
- **Apoios** · Pés. Um pé carrega · outro recompõe base atrás. Mãos. Livres, abertas.

### `edge_balance_recovery`

- **Medir protótipo** · 6 quadros (`edge_balance_recovery_001.png` a `edge_balance_recovery_006.png`).
- **Gabarito e faixa** · Cota do topo seguro
- **Percurso** · Medir passo de recuo para dentro do topo.
- **Apoios** · Pés. Pé corretivo recua e carrega. Mãos. Livres, retomam base.

### `edge_fall_backward`

- **Medir protótipo** · 6 quadros (`edge_fall_backward_001.png` a `edge_fall_backward_006.png`).
- **Gabarito e faixa** · Do topo até queda posterior
- **Percurso** · Medir deriva para trás e soltura.
- **Apoios** · Pés. Última sola perde borda · pernas livres. Mãos. Livres, reage ao desequilíbrio.

### `edge_grab_recovery`

- **Medir protótipo** · 8 quadros (`edge_grab_recovery_001.png` a `edge_grab_recovery_008.png`).
- **Gabarito e faixa** · Da perda de equilíbrio até âncora de suspensão
- **Percurso** · Medir alcance e amortecimento no agarre.
- **Apoios** · Pés. Deixam topo · só tocam face válida. Mãos. Mão pega na captura, outra confirma.

### `crouch_edge_look_down`

- **Medir protótipo** · 6 quadros (`crouch_edge_look_down_001.png` a `crouch_edge_look_down_006.png`).
- **Gabarito e faixa** · Topo seguro em postura de 106 u
- **Percurso** · ΔX = 0 enquanto observa.
- **Apoios** · Pés. Solas carregadas e joelhos fletidos. Mãos. Livres e próximas.

### `crouch_edge_idle`

- **Medir protótipo** · 4 quadros (`crouch_edge_idle_001.png` a `crouch_edge_idle_004.png`).
- **Gabarito e faixa** · Topo seguro · cota inferior variável
- **Percurso** · ΔX = 0 na espera.
- **Apoios** · Pés. Dois apoios no lado seguro, centro baixo. Mãos. Livres.

## P8 — Agachamento e fadiga

### `crouch_high_step_up`

- **Medir protótipo** · 8 quadros (`crouch_high_step_up_001.png` a `crouch_high_step_up_008.png`).
- **Gabarito e faixa** · Acima de 24 u · estudo histórico 32–64 u
- **Percurso** · Medir com teto e cápsula do novo protótipo.
- **Apoios** · Pés. Posterior carrega baixo até líder alcançar topo. Mãos. Livres · se exigir mãos, avaliar mantle.

### `crouch_mantle`

- **Medir protótipo** · 10 quadros (`crouch_mantle_001.png` a `crouch_mantle_010.png`).
- **Gabarito e faixa** · Altura e teto da trajetória baixa
- **Percurso** · Medir avanço do apoio inferior ao topo.
- **Apoios** · Pés. Pé ou joelho recebe topo com peito baixo. Mãos. Palmas confirmam topo e transferem carga.

### `crouch_high_step_down`

- **Medir protótipo** · 8 quadros (`crouch_high_step_down_001.png` a `crouch_high_step_down_008.png`).
- **Gabarito e faixa** · Acima do limite de 24 u · validar altura
- **Percurso** · Medir aproximação e novo apoio sob teto.
- **Apoios** · Pés. Posterior carrega topo · líder assenta mantendo postura. Mãos. Livres, recolhidas.

### `high_step_up_fatigued`

- **Medir protótipo** · 8 quadros (`high_step_up_fatigued_001.png` a `high_step_up_fatigued_008.png`).
- **Gabarito e faixa** · Degrau alto >32–65 u de referência
- **Percurso** · Medir tempo adicional com a mesma altura.
- **Apoios** · Pés. Mesmos apoios com transferência mais lenta. Mãos. Livres · esforço sem novo apoio.

### `mantle_low_fatigued`

- **Medir protótipo** · 12 quadros (`mantle_low_fatigued_001.png` a `mantle_low_fatigued_012.png`).
- **Gabarito e faixa** · Topo da técnica baixa
- **Percurso** · Medir pausas e avanço com fadiga.
- **Apoios** · Pés. Pé/joelho recebe topo após tração. Mãos. Mãos fixas na pausa · saem com base firme.

### `mantle_high_fatigued`

- **Medir protótipo** · 16 quadros (`mantle_high_fatigued_001.png` a `mantle_high_fatigued_016.png`).
- **Gabarito e faixa** · Topo de estudo >96–160 u
- **Percurso** · Medir tração, descanso e avanço.
- **Apoios** · Pés. Pé/joelho só apoia se tocar face/topo real. Mãos. Mãos sustentam pausas sem arrastar âncoras.

### `mantle_down_fatigued`

- **Medir protótipo** · 12 quadros (`mantle_down_fatigued_001.png` a `mantle_down_fatigued_012.png`).
- **Gabarito e faixa** · Do topo ao piso inferior alcançável
- **Percurso** · Medir descida e soltura com fadiga.
- **Apoios** · Pés. Pés procuram apoio inferior antes de receber carga. Mãos. Mãos liberam após transferir.

### `idle_fatigued`

- **Medir protótipo** · 8 quadros (`idle_fatigued_001.png` a `idle_fatigued_008.png`).
- **Gabarito e faixa** · Piso neutro, ∆Y = 0
- **Percurso** · ΔX = 0.
- **Apoios** · Pés. Solas fixas, mudança discreta de peso. Mãos. Livres ou nas próprias coxas.

### `walk_fatigued`

- **Medir protótipo** · 8 quadros (`walk_fatigued_001.png` a `walk_fatigued_008.png`).
- **Gabarito e faixa** · Piso de referência
- **Percurso** · Medir ciclo e redução da passada.
- **Apoios** · Pés. Passos curtos sem arrastar sola plantada. Mãos. Livres, balanço menor.

### `exhausted_enter`

- **Medir protótipo** · 6 quadros (`exhausted_enter_001.png` a `exhausted_enter_006.png`).
- **Gabarito e faixa** · Piso seguro, ∆Y = 0
- **Percurso** · Medir frenagem até repouso.
- **Apoios** · Pés. Última sola planta antes de encurvar. Mãos. Livres ou nas coxas.

### `exhausted_idle`

- **Medir protótipo** · 8 quadros (`exhausted_idle_001.png` a `exhausted_idle_008.png`).
- **Gabarito e faixa** · Piso seguro, ∆Y = 0
- **Percurso** · ΔX = 0.
- **Apoios** · Pés. Solas carregadas, joelhos fletidos. Mãos. Livres ou nas coxas.

### `exhausted_exit`

- **Medir protótipo** · 6 quadros (`exhausted_exit_001.png` a `exhausted_exit_006.png`).
- **Gabarito e faixa** · Piso ou primeiro passo de retomada
- **Percurso** · 0 em saída parada · medir primeira passada móvel.
- **Apoios** · Pés. Elevar tronco sobre base firme antes de transferir. Mãos. Soltar coxas, se usadas.

## P9 — Dano, interrupções e combate

### `fall_hurt_light`

- **Medir protótipo** · 6 quadros (`fall_hurt_light_001.png` a `fall_hurt_light_006.png`).
- **Gabarito e faixa** · Piso de impacto · altura vem da queda
- **Percurso** · Medir deriva leve.
- **Apoios** · Pés. Solas amortecem, passo corrige. Mãos. Livres.

### `fall_hurt_heavy`

- **Medir protótipo** · 8 quadros (`fall_hurt_heavy_001.png` a `fall_hurt_heavy_008.png`).
- **Gabarito e faixa** · Piso de impacto · classe pela velocidade
- **Percurso** · Medir recuo até base baixa.
- **Apoios** · Pés. Flexão acentuada · joelho só toca se previsto. Mãos. Palma pode amparar após impacto.

### `fall_collapse`

- **Medir protótipo** · 10 quadros (`fall_collapse_001.png` a `fall_collapse_010.png`).
- **Gabarito e faixa** · Piso de impacto ou apoio perdido
- **Percurso** · Medir primeira colisão até repouso.
- **Apoios** · Pés. Solas perdem carga · joelho ou tronco assume apoio. Mãos. Palmas podem amortecer antes do tronco.

### `fall_recovery_kneeling`

- **Medir protótipo** · 8 quadros (`fall_recovery_kneeling_001.png` a `fall_recovery_kneeling_008.png`).
- **Gabarito e faixa** · Piso de joelho, ∆Y da superfície = 0
- **Percurso** · Medir transferência local.
- **Apoios** · Pés. Joelho e sola · transferir à sola antes de levantar. Mãos. Piso ou perna para apoio auxiliar · liberar ao estabilizar.

### `fall_recovery_ground`

- **Medir protótipo** · 10 quadros (`fall_recovery_ground_001.png` a `fall_recovery_ground_010.png`).
- **Gabarito e faixa** · Piso onde corpo repousa
- **Percurso** · Medir do repouso ao joelho e base em pé.
- **Apoios** · Pés. Pé aproxima, joelho apoia, solas carregam na saída. Mãos. Palma pressiona piso · solta com base firme.

### `fall_death`

- **Medir protótipo** · 12 quadros (`fall_death_001.png` a `fall_death_012.png`).
- **Gabarito e faixa** · Piso do impacto fatal
- **Percurso** · Medir arrasto · 0 em repouso.
- **Apoios** · Pés. Solas deixam de sustentar · corpo repousa. Mãos. Sem agarre · mãos acompanham repouso.

### `step_up_abort`

- **Medir protótipo** · 4 quadros (`step_up_abort_001.png` a `step_up_abort_004.png`).
- **Gabarito e faixa** · Degrau >4–32 u com retorno válido
- **Percurso** · Medir recuo desde a interrupção.
- **Apoios** · Pés. Pé carregado fica fixo · livre recolhe. Mãos. Livres.

### `high_step_up_abort`

- **Medir protótipo** · 6 quadros (`high_step_up_abort_001.png` a `high_step_up_abort_006.png`).
- **Gabarito e faixa** · Degrau >32–65 u · verificar retorno por fase
- **Percurso** · Medir retorno ou entrada aérea.
- **Apoios** · Pés. Pé que sustenta mantém apoio até retornar. Mãos. Livres, compensação.

### `mantle_low_abort`

- **Medir protótipo** · 6 quadros (`mantle_low_abort_001.png` a `mantle_low_abort_006.png`).
- **Gabarito e faixa** · Topo baixo na fase cancelável
- **Percurso** · Medir retorno à base ou suspensão.
- **Apoios** · Pés. Retirar pé/joelho livre · procurar piso ou face. Mãos. Mão segura fica até novo apoio.

### `mantle_high_abort`

- **Medir protótipo** · 8 quadros (`mantle_high_abort_001.png` a `mantle_high_abort_008.png`).
- **Gabarito e faixa** · Topo alto na fase cancelável
- **Percurso** · Medir retorno à âncora ou queda.
- **Apoios** · Pés. Retirar pé/joelho livre · face só se alcançar. Mãos. Mão segura sustenta até recuperar ou perder âncora.

### `mantle_down_abort`

- **Medir protótipo** · 8 quadros (`mantle_down_abort_001.png` a `mantle_down_abort_008.png`).
- **Gabarito e faixa** · Entre topo e piso inferior por fase
- **Percurso** · Medir retorno acima ou progressão abaixo.
- **Apoios** · Pés. Preservar sola carregada antes de inverter. Mãos. Manter mãos no topo enquanto sem base firme.

### `traversal_turn`

- **Medir protótipo** · 6 quadros (`traversal_turn_001.png` a `traversal_turn_006.png`).
- **Gabarito e faixa** · Patamar apto a inverter
- **Percurso** · Medir inversão e mudança de passada.
- **Apoios** · Pés. Pé plantado pivota · outro chega antes da transferência. Mãos. Livres ou mantêm âncora na técnica com mãos.

### `traversal_brake`

- **Medir protótipo** · 6 quadros (`traversal_brake_001.png` a `traversal_brake_006.png`).
- **Gabarito e faixa** · Cota do patamar de frenagem
- **Percurso** · Medir distância conforme velocidade.
- **Apoios** · Pés. Pé da frenagem planta · segundo recupera a base. Mãos. Livres, contrapeso.

### `traversal_support_loss`

- **Medir protótipo** · 6 quadros (`traversal_support_loss_001.png` a `traversal_support_loss_006.png`).
- **Gabarito e faixa** · Sem apoio confirmado após soltura
- **Percurso** · Medir perda até a entrada aérea.
- **Apoios** · Pés. Sola perde contato, perna fica sem carga. Mãos. Livres, salvo captura válida.

### `traversal_fall_recovery`

- **Medir protótipo** · 8 quadros (`traversal_fall_recovery_001.png` a `traversal_fall_recovery_008.png`).
- **Gabarito e faixa** · Piso alcançável após perder apoio
- **Percurso** · Medir arco e primeiro passo seguro.
- **Apoios** · Pés. Livres até contato · depois flexão e transferência. Mãos. Livres, estabilizam.

### `traversal_stumble`

- **Medir protótipo** · 8 quadros (`traversal_stumble_001.png` a `traversal_stumble_008.png`).
- **Gabarito e faixa** · Patamar irregular ou transferência ruim
- **Percurso** · Medir deriva até estabilizar ou cair.
- **Apoios** · Pés. Líder procura chão · outro recolhe. Mãos. Livres, abrem.

### `traversal_stumble_recovery`

- **Medir protótipo** · 6 quadros (`traversal_stumble_recovery_001.png` a `traversal_stumble_recovery_006.png`).
- **Gabarito e faixa** · Piso firme após tropeço
- **Percurso** · Medir passo corretivo e saída.
- **Apoios** · Pés. Corretivo planta antes de mudar carga. Mãos. Livres, retomam balanço.

### `slope_attack_1_up`

- **Medir protótipo** · 8 quadros (`slope_attack_1_up_001.png` a `slope_attack_1_up_008.png`).
- **Gabarito e faixa** · Rampa ascendente · cotas das solas medidas
- **Percurso** · Medir avanço da base e alcance do jab separados.
- **Apoios** · Pés. Base em dois níveis · dianteiro recebe carga. Mãos. Jab · outra mão protege.

### `slope_attack_1_down`

- **Medir protótipo** · 8 quadros (`slope_attack_1_down_001.png` a `slope_attack_1_down_008.png`).
- **Gabarito e faixa** · Rampa descendente com base segura
- **Percurso** · Medir avanço da base e alcance do jab.
- **Apoios** · Pés. Dianteiro abaixo · posterior freia. Mãos. Jab · outra em guarda.

### `slope_attack_2_up`

- **Medir protótipo** · 8 quadros (`slope_attack_2_up_001.png` a `slope_attack_2_up_008.png`).
- **Gabarito e faixa** · Rampa ascendente com base firme
- **Percurso** · Medir avanço e rotação do cross.
- **Apoios** · Pés. Posterior pivota · dianteiro recebe carga acima. Mãos. Cross · outra protege.

### `slope_attack_2_down`

- **Medir protótipo** · 8 quadros (`slope_attack_2_down_001.png` a `slope_attack_2_down_008.png`).
- **Gabarito e faixa** · Rampa descendente · cotas medidas
- **Percurso** · Medir avanço do cross sem mudar a sola plantada.
- **Apoios** · Pés. Posterior pivota acima · dianteiro carrega abaixo. Mãos. Cross · outra em guarda.

### `slope_kick_1_up`

- **Medir protótipo** · 8 quadros (`slope_kick_1_up_001.png` a `slope_kick_1_up_008.png`).
- **Gabarito e faixa** · Rampa ascendente · cotas de base e alvo medidas
- **Percurso** · Medir ΔX da base separado do arco do chute.
- **Apoios** · Pés. Sola de carga fixa · perna livre chuta/recolhe. Mãos. Livres ou em guarda.

### `slope_kick_1_down`

- **Medir protótipo** · 8 quadros (`slope_kick_1_down_001.png` a `slope_kick_1_down_008.png`).
- **Gabarito e faixa** · Rampa descendente com apoio firme
- **Percurso** · Medir posição do corpo separada do arco do chute.
- **Apoios** · Pés. Sola de carga fixa · perna livre chuta/recolhe. Mãos. Livres, estabilizam.

### `step_up_attack`

- **Medir protótipo** · 8 quadros (`step_up_attack_001.png` a `step_up_attack_008.png`).
- **Gabarito e faixa** · Topo confirmado · altura depende da técnica
- **Percurso** · Medir ataque a partir do apoio alto.
- **Apoios** · Pés. Líder carregado · só liberar perna que não sustenta. Mãos. Guarda ou golpe.

### `step_down_attack`

- **Medir protótipo** · 8 quadros (`step_down_attack_001.png` a `step_down_attack_008.png`).
- **Gabarito e faixa** · Apoio inferior confirmado
- **Percurso** · Medir ataque a partir do contato inferior.
- **Apoios** · Pés. Sola inferior carrega até estabilizar. Mãos. Guarda ou golpe.

### `drop_attack`

- **Medir protótipo** · 8 quadros (`drop_attack_001.png` a `drop_attack_008.png`).
- **Gabarito e faixa** · Queda · ∆Y segue trajetória
- **Percurso** · Medir arco e alcance da hitbox separados.
- **Apoios** · Pés. Livres até piso. Mãos. Mãos de golpe ou guarda, sem apoio.

### `landing_to_attack`

- **Medir protótipo** · 6 quadros (`landing_to_attack_001.png` a `landing_to_attack_006.png`).
- **Gabarito e faixa** · Após contato estável no mesmo piso
- **Percurso** · Medir avanço do amortecimento ao ataque.
- **Apoios** · Pés. Sola carrega antes de liberar golpe. Mãos. Guarda ou golpe na janela válida.

### `roll_to_combat`

- **Medir protótipo** · 6 quadros (`roll_to_combat_001.png` a `roll_to_combat_006.png`).
- **Gabarito e faixa** · Piso de saída da rolagem
- **Percurso** · Medir da última volta à base de combate.
- **Apoios** · Pés. Solas recuperam base antes do ataque. Mãos. Apoio manual, se usado, libera antes da guarda.

### `traversal_hurt`

- **Medir protótipo** · 6 quadros (`traversal_hurt_001.png` a `traversal_hurt_006.png`).
- **Gabarito e faixa** · Cota e fase do dano
- **Percurso** · Medir knockback real.
- **Apoios** · Pés. Sola em carga reage · livres se perder apoio. Mãos. Livres ou manter mão firme se for possível.

### `traversal_lose_balance`

- **Medir protótipo** · 8 quadros (`traversal_lose_balance_001.png` a `traversal_lose_balance_008.png`).
- **Gabarito e faixa** · Patamar, rampa ou borda de origem
- **Percurso** · Medir deriva até correção ou queda.
- **Apoios** · Pés. Carregado perde base · outro busca apoio. Mãos. Livres, equilibram.

## Suspensão e captura

### `ledge_idle`

- **Pose local · `ledge_idle_001.png`** · 4 quadros.
- **Gabarito e faixa** · Âncora fixa · medir distância mãos–pivô
- **Percurso** · ΔX = 0 suspenso.
- **Apoios** · Pés. Livres ou na parede válida. Mãos. Duas mãos fixas na âncora durante respiração.

### `ledge_grab`

- **Medir protótipo** · 4 quadros.
- **Gabarito e faixa** · Do ar à âncora alcançável
- **Percurso** · Medir aproximação e amortecimento.
- **Apoios** · Pés. Sem piso · amortecem na parede válida. Mãos. Mãos fixam quina no instante da captura.

## Subida, soltura e deslocamento

### `ledge_climb`

- **Medir protótipo** · 8 quadros.
- **Gabarito e faixa** · Da suspensão até o topo
- **Percurso** · Medir tração e avanço quando quadril liberar.
- **Apoios** · Pés. Joelho ou pé recebe topo · segundo estabiliza. Mãos. Palmas tracionam e soltam após transferência.

### `ledge_drop`

- **Medir protótipo** · 4 quadros.
- **Gabarito e faixa** · Da suspensão até a primeira pose aérea
- **Percurso** · Medir deriva após soltura.
- **Apoios** · Pés. Deixam face ou permanecem livres. Mãos. Ambas soltam no evento de queda.

### `ledge_move`

- **Medir protótipo** · 8 quadros.
- **Gabarito e faixa** · Mesma cota do apoio horizontal
- **Percurso** · Medir ciclo e extensão do suporte.
- **Apoios** · Pés. Livres ou na face válida. Mãos. Mão nova confirma antes da posterior soltar.

## Preparação e saltos

### `ledge_jump_prepare`

- **Medir protótipo** · 4 quadros.
- **Gabarito e faixa** · Âncora fixa · pé chega a ponto válido da face
- **Percurso** · ΔX = 0 durante compressão.
- **Apoios** · Pés. Pé planta na parede antes do impulso. Mãos. Fixas até o impulso.

### `ledge_jump_backward`

- **Medir protótipo** · 6 quadros.
- **Gabarito e faixa** · Da âncora ao ápice para longe da face
- **Percurso** · Medir afastamento após soltura.
- **Apoios** · Pés. Pé empurra a parede e fica livre. Mãos. Soltam no impulso.

### `ledge_jump_upward`

- **Medir protótipo** · 6 quadros.
- **Gabarito e faixa** · Saída ascendente · medir teto e topo
- **Percurso** · Medir avanço junto à subida.
- **Apoios** · Pés. Pé empurra face e recolhe. Mãos. Soltam no impulso · respeitar topo sólido.

### `ledge_jump_free`

- **Medir protótipo** · 6 quadros.
- **Gabarito e faixa** · Saída sem parede, ápice a medir
- **Percurso** · Medir deriva do balanço.
- **Apoios** · Pés. Livres desde a preparação. Mãos. Mãos tracionam ou balançam · liberam no impulso.

## Reação a dano

### `ledge_hurt`

- **Medir protótipo** · 4 quadros.
- **Gabarito e faixa** · Mesma cota da âncora se mantiver apoio
- **Percurso** · ΔX = 0 da mão carregada · medir deriva se cair.
- **Apoios** · Pés. Livres ou amortecem na face. Mãos. Uma mão firme · perda das duas entra em queda.

## Chutes com a perna direita

### `crouch_kick_2`

- **Planejamento** · 8 quadros.
- **Gabarito e faixa** · Piso plano · postura de 106 u · altura do chute a medir
- **Percurso** · Medir alcance separado da posição da base.
- **Apoios** · Pés. Direita chuta · outra sola fixa. Conferir ANIM-020. Mãos. Livres, guarda.

### `kick_2`

- **Planejamento** · 8 quadros.
- **Gabarito e faixa** · Piso plano em pé · altura do chute a medir
- **Percurso** · Medir alcance separado do avanço da base.
- **Apoios** · Pés. Direita estende e recolhe · outra sola fixa. Conferir ANIM-020. Mãos. Livres, guarda.

## Rastejamento

### `crawl_enter`

- **Opcional** · 6 quadros (`crawl_enter_001.png` a `crawl_enter_006.png`).
- **Gabarito e faixa** · Do piso à postura de rastejo · colisor a definir
- **Percurso** · Medir entrada até o primeiro apoio.
- **Apoios** · Pés. Solas/joelhos/pontas entram na ordem da pose. Mãos. Palmas/antebraços antes da carga do tronco.

### `crawl_idle`

- **Opcional** · 4 quadros (`crawl_idle_001.png` a `crawl_idle_004.png`).
- **Gabarito e faixa** · Piso de rastejo
- **Percurso** · ΔX = 0.
- **Apoios** · Pés. Joelhos/pontas/solas mantêm pose-mestre. Mãos. Palmas/antebraços firmes onde sustentam.

### `crawl_move`

- **Opcional** · 8 quadros (`crawl_move_001.png` a `crawl_move_008.png`).
- **Gabarito e faixa** · Piso contínuo · folga do colisor a definir
- **Percurso** · Medir avanço por ciclo.
- **Apoios** · Pés. Alternar propulsão de joelhos e pontas. Mãos. Alternar mãos/antebraços com apoio carregado fixo.

### `crawl_step_up`

- **Opcional** · 8 quadros (`crawl_step_up_001.png` a `crawl_step_up_008.png`).
- **Gabarito e faixa** · Desnível a medir com colisor de rastejo
- **Percurso** · Medir avanço e elevação ao topo.
- **Apoios** · Pés. Joelho ou pé impulsiona e segue ao topo. Mãos. Mão/antebraço confirma topo antes de puxar.

### `crawl_step_down`

- **Opcional** · 8 quadros (`crawl_step_down_001.png` a `crawl_step_down_008.png`).
- **Gabarito e faixa** · Desnível a medir com colisor de rastejo
- **Percurso** · Medir aproximação e chegada abaixo.
- **Apoios** · Pés. Joelho/pé fica acima até carga inferior. Mãos. Mão/antebraço confirma piso baixo antes de puxar.

### `crawl_exit`

- **Opcional** · 6 quadros (`crawl_exit_001.png` a `crawl_exit_006.png`).
- **Gabarito e faixa** · Piso e teto para postura de saída
- **Percurso** · Medir reposição de apoio até levantar.
- **Apoios** · Pés. Joelhos transferem peso às solas uma por vez. Mãos. Palmas soltam quando solas sustentam.

## Lesões prolongadas

### `injured_idle`

- **Opcional** · 6 quadros (`injured_idle_001.png` a `injured_idle_006.png`).
- **Gabarito e faixa** · Piso plano · ∆Y = 0
- **Percurso** · ΔX = 0.
- **Apoios** · Pés. Peso na perna íntegra, posição da outra conforme lesão. Mãos. Livres ou protegem lesão.

### `injured_walk`

- **Opcional** · 8 quadros (`injured_walk_001.png` a `injured_walk_008.png`).
- **Gabarito e faixa** · Piso plano inicial · terreno a confirmar
- **Percurso** · Medir passada assimétrica por lado e lesão.
- **Apoios** · Pés. Carga menor no membro lesionado, sem trocar lado. Mãos. Livres, contrapõem o mancar.

## Movimentos em estudo

### `block`

- **Ideia** · contagem após poses-chave.
- **Gabarito e faixa** · Piso de combate · altura da guarda depende do golpe
- **Percurso** · ΔX = 0 em guarda · recuo em separado.
- **Apoios** · Pés. Solas estáveis, posterior absorve. Mãos. Antebraços protegem sem apoio externo.

### `dodge`

- **Ideia** · contagem após poses-chave.
- **Gabarito e faixa** · Piso e postura final da esquiva
- **Percurso** · Medir alcance efetivo.
- **Apoios** · Pés. Pé primeiro impulsiona · outro recupera base. Mãos. Livres ou apoio só se previsto.

### `attack_air`

- **Ideia** · contagem após poses-chave.
- **Gabarito e faixa** · Altura da fase aérea de ataque
- **Percurso** · Medir arco e alcance ofensivo separados.
- **Apoios** · Pés. Sem apoio antes do pouso. Mãos. Golpe ou contrapeso.

### `dash`

- **Ideia** · contagem após poses-chave.
- **Gabarito e faixa** · Piso de referência · variação a definir
- **Percurso** · Medir arrancada, alcance e frenagem.
- **Apoios** · Pés. Pé impulsiona · outros apoios acompanham velocidade. Mãos. Livres, estabilizam.

### `slide`

- **Ideia** · contagem após poses-chave.
- **Gabarito e faixa** · Piso de deslize · colisor a definir
- **Percurso** · Medir entrada, deslize e frenagem.
- **Apoios** · Pés. Pé inicia, depois contato deslizante conforme postura. Mãos. Livres ou apoio auxiliar previsto.

### `climb`

- **Reuso a decidir** · contagem após poses-chave.
- **Gabarito e faixa** · Face e altura da técnica escolhida
- **Percurso** · Avaliar reuso de assisted_climb ou Ledge Grab.
- **Apoios** · Pés. Pé/joelho confirma topo ou parede real. Mãos. Palmas ancoram em geometria visível.

### `wall_slide`

- **Ideia** · contagem após poses-chave.
- **Gabarito e faixa** · Face vertical · medir ∆Y até saída
- **Percurso** · ΔX quase zero na face · medir deriva e descida.
- **Apoios** · Pés. Pés tocam face só se realmente apoiados. Mãos. Mão toca somente se previsto.

### `wall_jump`

- **Ideia** · contagem após poses-chave.
- **Gabarito e faixa** · Parede e alcance aéreo a medir
- **Percurso** · Medir afastamento e ápice do impulso.
- **Apoios** · Pés. Pé impulsiona na face e libera. Mãos. Livres após eventual toque preparatório.

### `sit`

- **Ideia** · contagem após poses-chave.
- **Gabarito e faixa** · Piso ou assento de altura a definir
- **Percurso** · 0 em repouso · medir transição.
- **Apoios** · Pés. Solas no chão ou apoio previsto na pose. Mãos. Livres, coxas ou assento conforme geometria.

### `interact`

- **Ideia** · contagem após poses-chave.
- **Gabarito e faixa** · Altura de item ou objeto a medir
- **Percurso** · Medir aproximação e alcance da mão separados.
- **Apoios** · Pés. Plantados parado · alternam em coleta móvel. Mãos. Uma ou duas mãos confirmam contato conforme objeto.

### `victory`

- **Ideia** · contagem após poses-chave.
- **Gabarito e faixa** · Piso de celebração
- **Percurso** · 0 se parada · medir se houver salto.
- **Apoios** · Pés. Base firme fora da fase aérea. Mãos. Livres, gesto.

### `run_jump`

- **Ideia** · contagem após poses-chave.
- **Gabarito e faixa** · Da corrida ao ápice do salto em pé
- **Percurso** · Medir impulso e arco independentes do pulo agachado.
- **Apoios** · Pés. Última sola impulsiona · livres até pouso. Mãos. Livres, equilibram abertura das pernas.

### `slow_walk`

- **Ideia** · contagem após poses-chave.
- **Gabarito e faixa** · Piso e velocidade lenta a definir
- **Percurso** · Medir ciclo na velocidade escolhida.
- **Apoios** · Pés. Alternar carga e fixar sola até soltar. Mãos. Livres, contrapasso menor.

### `turn_in_place`

- **Ideia** · contagem após poses-chave.
- **Gabarito e faixa** · Piso da rotação, referência plana
- **Percurso** · 0 em giro parado · avaliar reuso de traversal_turn.
- **Apoios** · Pés. Um pé pivota, outro muda de posição antes de carregar. Mãos. Livres, equilibram.

## Referências de continuidade já implementadas

Use o [checklist interativo](animation_tracker.html) para as 26 referências de locomoção, salto, combate, dano e inimigos. As aprovações deste documento dizem respeito às fichas acima.

## Histórico de produção

O lote de arte original foi integrado para avaliação antes das três variantes atuais de subida. As marcações abaixo registram o lote inicial. As marcações de quadros sem descrição foram condensadas em intervalos nas fichas. As marcações individuais originais continuam no arquivo histórico local.

- [x] Inspecionar as cinco folhas, preservar as origens e normalizar os 32 quadros com alfa real.
- [x] Importar as cinco sequências no recurso ativo e integrar a física, os eventos de quadro e as interrupções.
- [x] Abrir a cena dedicada e observar capturas da Godot em caminhada e corrida.
- [x] Executar as suítes aprovadas. Terrain Traversal registrou 712 verificações sem falhas a 60 e a 30 FPS fixos. Auto Step-Up, combate e Corteceiro passaram na cópia limpa.
- [x] Avaliar a movimentação da Etapa 1 no jogo.
- [ ] Aprovar contatos e continuidade da arte final na Godot.
- [ ] Registrar aprovação definitiva do usuário para cada sequência.

### Propostas históricas de `step_up` em 32 u

Quatro quadros para estudo de poses-chave, com descrição registrada no checklist por quadro original.

- [ ] `step_up_001.png` — Aproximação e antecipação.
- [ ] `step_up_002.png` — Elevação da perna livre.
- [ ] `step_up_003.png` — Contato do pé líder com transferência de peso.
- [ ] `step_up_004.png` — Recuperação e saída para a próxima passada.

Seis quadros no lote inicial. `step_up_keymaster.png` era a referência da pose e fica fora da contagem.

- [ ] `step_up_001.png` — Aproximação e antecipação.
- [ ] `step_up_002.png` — Elevação da perna livre.
- [ ] `step_up_003.png` — Contato do pé líder no topo.
- [ ] `step_up_004.png` — Transferência de peso e elevação do corpo.
- [ ] `step_up_005.png` — Avanço da segunda perna.
- [ ] `step_up_006.png` — Recuperação para a próxima passada.

## Próximos testes

- [ ] Avaliar as subidas e descidas integradas e as saídas em caminhada e corrida, ida e volta. Verificar apoio estreito, escadas, teto baixo e pulo agachado.
- [ ] P10 · Refinar câmera, acessibilidade, variantes e level design.
- [ ] P11 · Avaliar expansões ambientais e progressão mediante especificação.

Sobreposições semânticas a revisar: `balance_recovery`/`edge_balance_recovery`; `slip_recovery`/`traversal_stumble_recovery`/`landing_stumble_recovery`; `edge_brake`/`traversal_brake`; `traversal_support_loss`/`traversal_lose_balance`; variantes de queda e `jump_fall`; `ledge_climb_abort` e outras recuperações LG. São candidatas distintas enquanto seus contextos físicos não forem validados. Não criar duplicatas visuais para cumprir a estimativa.

Uma variante anatômica que substitui a sequência-base não acrescenta outra sequência-base ao inventário.
