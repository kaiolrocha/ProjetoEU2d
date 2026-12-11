# ProjetoEU2d — Checklist técnico de animações

[Lista visual em HTML](animation_tracker.html) · [Checklist por quadro](TERRAIN_TRAVERSAL_FRAME_CHECKLIST.md) · [Implementação de Terrain Traversal](TERRAIN_TRAVERSAL_ETAPA_1.md)

São **162 itens**, com **23 na Etapa 1**. A antiga ficha única de subida foi substituída no inventário por três variantes de altura. A primeira, `step_up_low`, está em teste no jogo. As duas descidas baixas foram aprovadas no teste em jogo. Os itens dependentes de protótipo, reuso ou decisão artística continuam pendentes.

**Aprovada** identifica a arte aceita no teste em jogo. **A produzir** inclui as novas variantes de subida, com contagens iniciais para aprovar após testar as poses-chave. **Refazer arte** identifica as referências provisórias ainda em revisão, inclusive as de 42 u. **Folha local** indica uma origem encontrada sem aprovação ou importação final. **Pose local** indica apenas o primeiro quadro encontrado.

## Medidas de referência

- **u** é unidade de mundo, com X positivo no sentido da travessia e Y positivo para baixo. Nas amostras com beirada, X = 0 é a face do degrau ou o lábio. **ΔX** mede o avanço horizontal do pivô físico ao longo do movimento. O comprimento da perna, a distância entre solas e o alcance de um golpe são medidas próprias. Os perfis variam com velocidade, posição de entrada e profundidade do apoio.
- Os perfis planos foram consultados na Godot 4.7.2 com o protagonista real, começando em X −38 u nas subidas e −19 u nas descidas, com velocidades de referência de 200 u/s a pé, 400 u/s correndo e 90 u/s agachado. O apoio de 10 u, a borda de 96 u e o pulo foram capturados com entrada em jogo. A escada de avaliação usa pisos de 50 u de largura. No sentido-base, as cotas acima do piso são 0/16/32/48/32/16/0 u na regular e 0/8/40/96/63/31/0 u na irregular.
- O pulo agachado usa 245 u/s de impulso. No plano, o ápice medido a 60 Hz foi **32,72 u**, com **49,52 u** de avanço a 90 u/s entre comando e novo apoio, em **33 passos de física**. Sob teto, à frente de um obstáculo ou com direção solta, alcance e tempo podem mudar.
- A subida/descida até 4 u reaproveita a locomoção ajustada. O caso de 33 u continua na verificação de limites, com 42 u como referência artística intermediária. As técnicas de subida e descida acima de 42 u devem ser conferidas a 56 e 65 u. Para a subida de 96 u, as mãos no lábio são uma proposta de pose, pois a física atual conduz a cápsula e não anima contatos de mão.

### Perfis que servem de gabarito para as poses

Coordenadas de referência do pivô, em u, relativas à superfície inicial. O último par já considera a margem da cápsula.

| Caso a pé | Pivô (X, Y) em ordem | Duração prevista da rota |
|---|---|---:|
| Subir 32 u | (−38, 0) → (−19,45, 0) → (−19,45, −24,02) → (−9,50, −32,45) → (+12, −32,08) | 0,337 s |
| Descer 32 u | (−19, 0) → (−0,54, 0) → (+10,51, 0) → (+19,51, +5,70) → (+33,21, +31,92) | 0,285 s |
| Subir 42 u | (−38, 0) → (−19,45, 0) → (−19,45, −34,02) → (−9,50, −42,45) → (+12, −42,08) | 0,371 s |
| Descer 42 u | Mesma aproximação inicial de 32 u; termina em (+34,41, +41,92) | 0,318 s |
| Subir 65 u | (−38, 0) → (−19,45, 0) → (−19,45, −57,02) → (−9,50, −65,45) → (+12, −65,08) | 0,492 s |
| Descer 65 u | (−19, 0) → pausa em (−0,54, 0) → (+10,51, 0) → (+19,51, +5,70) → (+34,41, +64,92) | 0,496 s |
| Escalar 96 u | (−38, 0) → preparo em (−19,45, 0) → (−19,45, −88,02) → (−9,50, −96,45) → (+24, −96,08) | 0,830 s |

### Aprovação das poses antes de produzir intermediários

1. Monte um gabarito com a face, os dois pisos e as âncoras. Registre por pose o pivô, a sola esquerda, a sola direita e, quando houver carga manual, as palmas. Marque preparação, primeiro contato, troca de peso, soltura e saída. Identifique qual membro está livre e qual carrega a massa.
2. A referência é [sprite_master.png](sprite_master.png) e a [arte conceitual](arte_conceitual.png). Preserve o tecido e a cor da camiseta e da calça, o calçado, a pele, identidade, proporções e tatuagens sob a mesma luz. Compare entrada e saída com a locomoção que liga à sequência. Cheque a lateralidade antes de espelhar, especialmente nos chutes e apoios sobrepostos.
3. Use canvas 512 × 512 RGBA, pivô (256, 448), escala 0,515 u/px e perfil-base à direita. Se (Xc, Yc) for a âncora de mundo e (Xp, Yp) o pivô de mundo, calcule `canvas_x = 256 + (Xc − Xp)/0,515` e `canvas_y = 448 + (Yc − Yp)/0,515`. A diferença vertical do gabarito entre superfícies de 32/42/65/96 u equivale a aproximadamente 62/82/126/186 px. A trajetória pertence ao pivô físico e a imagem representa os membros em relação a ele.
4. Mostre as poses-chave na cena de teste nas duas direções. Em degraus sem mãos, confirme que a sola carregada fica no seu piso até o outro apoio estar apto a receber peso. Na escalada, prenda a mão na quina durante a tração e solte depois da transferência. Aprove os contatos e a cor do conjunto antes de encomendar intermediários ou variantes.
5. Para uma ficha com **Medir protótipo**, resolva altura, ΔX, tempo e contatos no jogo antes da arte definitiva. **Reuso a decidir** pede comparação com a técnica relacionada para evitar produzir duplicatas.

## Inventário técnico

### Etapa 1 · arte final sobre física validada

| Animação | Quadros previstos | Altura e geometria | ΔX do pivô | Apoio dos pés | Apoio das mãos | Situação |
|---|---:|---|---|---|---|---|
| `step_up_low` | 6 | Acima de 4 até 12 u · gabarito 8 u | 50 u em 0,257 s a pé no gabarito | Posterior sustenta embaixo. Líder faz elevação curta e assenta no topo antes de receber o peso. | Livres, com balanço de caminhada. | Em teste · `step_up_low.png` |
| `step_up_mid` | 8 | Acima de 12 até 24 u · gabarito 24 u | 50 u em 0,310 s a pé no gabarito | Posterior permanece apoiado até o líder passar pela quina e assentar no topo. Mostrar a transferência antes de recolher a perna posterior. | Livres, equilibrando a transferência. | A produzir |
| `step_up_32` | 10 | Acima de 24 até 32 u · gabarito 32 u | 50 u em 0,337 s a pé · X −38 → −19,45 → −9,50 → +12 | Posterior sustenta embaixo. Líder eleva, passa pela quina e assenta. Separar o início da transferência, a soltura posterior e a recuperação. | Livres durante todo o movimento. | A produzir |
| `micro_step_down` | 4 | >4–16 u · gabarito 16 u · checar 8 u | 42,61 u a 8 u · 45,81 u a 16 u | Posterior sustenta em cima · líder assenta embaixo · posterior solta sem salto. | Livres. | Aprovada · `micro_step_down.png` |
| `step_down` | 6 | >16–32 u · gabarito 32 u · checar 17/24 | 46,21–52,21 u para 17–32 u · X −19 → +33,21 a 32 u | Posterior sustenta junto ao lábio · líder recebe carga embaixo · posterior recolhe. | Livres, sem tocar a face. | Aprovada · `step_down.png` |
| `high_step_up` | 8 | >32–42 u · referência 42 u · checar 33 u no motor | 50 u a 42 u · X −38 → +12, com elevação maior que em 32 u | Posterior plantado na preparação · líder toca topo antes do avanço do corpo. | Livres, equilibram o tronco. | Refazer arte · `high_step_up_gemini.png` |
| `high_step_down` | 8 | >32–42 u · referência 42 u · checar 33 u no motor | 53,41 u a 42 u · X −19 → +34,41 | Posterior flexiona no topo · líder alcança o piso inferior e carrega antes da próxima passada. | Livres. | Refazer arte · `high_step_down_gemini.png` |
| `tall_step_up` | — | >42–65 u · preparar 56 u e conferir 63–65 u | 50 u a 56/65 u · a 65 u a cápsula sobe em X −19,45 antes de cruzar | Posterior carregado embaixo · líder alcança topo · transferência libera posterior. Conferir ANIM-022 em 65 u. | Livres · separar da escalada. | A produzir |
| `tall_step_down` | — | >42–65 u · preparar 56 u e conferir 63–65 u | 53,41 u a 56/65 u · ΔX = 0 na pausa de 0,10 s em 65 u | Posterior carrega até iniciar descida · líder recebe peso embaixo · posterior solta depois. | Livres, contrapõem a descida. | A produzir |
| `narrow_step_over` | — | Tampo de 10 u de largura × 32 u de altura | 81,58 u na soma dos planos, X −38,33 → +1,35 → +43,25 · apoio curto em X 0–10 | Líder no tampo entre X 0 e +10 · encurtar passada · primeiro pé de saída procura chão além do tampo. | Livres · oscilação pequena. | A produzir |
| `assisted_climb` | — | >65–96 u · preparar 96 u · checar 80 u | 62 u a 96 u, X −38 → −19,45 → −9,50 → +24 · 0,12 s de preparo parado | Pés no piso no preparo · pé ou joelho líder chega ao topo · segundo pé só sobe na transferência. | Proposta de pose: mão próxima pega a quina, segunda mão confirma · fixas durante carga · soltar após apoio superior. Hoje a cápsula guia a subida. | A produzir |
| `crouch_step_up` | 6 | >4–24 u · preparar 24 u · checar 8/16 u | 50 u a 24 u, X −38 → +12 · 0,628 s agachado | Posterior sustenta baixo · líder assenta no topo sem estender tronco · segundo pé recolhe. | Livres, contidas sob o teto. | A produzir |
| `crouch_step_down` | 6 | >4–24 u · preparar 24 u · checar 8/16 u | 49,01 u a 24 u, X −19 → +30,01 · 0,559 s agachado | Posterior sustenta em cima · líder absorve o contato inferior com joelho flexionado. | Livres. | A produzir |
| `crouch_hop_start` | — | Piso plano · ponto inicial em 0 u | 0 ao preparar parado · em marcha usar avanço real de 90 u/s até soltar | Solas no piso na flexão · último apoio solta no impulso. | Livres, cotovelos recolhidos. | A produzir |
| `crouch_hop_air` | — | Ápice medido 32,72 u · validar vão de 28 u e teto da cena | 49,52 u do comando ao novo apoio no plano a 90 u/s · parado, ΔX = 0 | Livres entre impulso e contato · manter pernas recolhidas. | Livres, junto ao tronco. | A produzir |
| `crouch_hop_land` | — | Piso de saída na mesma cota no gabarito | Retomar até 90 u/s após contato · parada se direção solta | Líder ou as duas solas tocam · absorver baixo · sair para ciclo ou repouso agachado. | Livres. | A produzir |
| `walk_stairs_up` | 8 | Regular +16 u · irregular com subidas de 8, 31, 32, 33 e 56 u nos dois sentidos | 50 u entre faces consecutivas no gabarito · usar largura do piso real | Alternar líder · pé carregado permanece na sua cota até transferir. | Livres, caminhada. | A produzir |
| `walk_stairs_down` | 8 | Regular −16 u · irregular com descidas de 8, 31, 32, 33 e 56 u nos dois sentidos | 50 u entre faces no gabarito · preservar passada curta quando necessário | Posterior sustenta acima · líder alterna apoio inferior por passada. | Livres. | A produzir |
| `run_stairs_up` | 8 | 16 u na regular · até 56 u na irregular | 50 u entre faces no gabarito · usar velocidade e fase real | Alternar pausas de apoio · antecipar a passada, mantendo contato real na transferência. | Livres, contrapasso de corrida. | A produzir |
| `run_stairs_down` | 8 | 16 u na regular · até 56 u na irregular | 50 u entre faces no gabarito · ritmo depende da velocidade real | Sola anterior carrega até a posterior alcançar o próximo plano · não saltar patamares por padrão. | Livres, compensação da frenagem. | A produzir |
| `edge_approach` | 4 | 65 u com destino válido · >65 u ou sem apoio alcançável | 18,46 u no perfil de 65 u (X −19 → −0,54) · depois 0,10 s sem avanço | Encurtar última passada · pés no lado seguro até a decisão. | Livres. | A produzir |
| `edge_idle` | 6 | Parado na borda · teste em 42 u ao soltar direção | 0 u em espera | Solas no lado seguro, pequena variação interna de carga. | Livres. | A produzir |
| `edge_fall_forward` | 6 | >65 u ou sem destino alcançável · teste de 96 u | Em 96 u, X −18,33 → −0,50 na pausa → +2,60 na soltura · novo piso em X +92,60 no ensaio andando | Último pé libera o topo · pés livres até novo contato. | Livres · eventual agarramento usa técnica própria. | A produzir |

#### Ordem das poses de subida

| Variante | Sequência proposta |
|---|---|
| `step_up_low` | 001 aproximação, 002 flexão curta, 003 elevação do líder, 004 contato no topo, 005 transferência e liberação posterior, 006 saída. |
| `step_up_mid` | 001 aproximação, 002 flexão, 003 elevação do líder, 004 passagem pela quina, 005 contato no topo, 006 transferência, 007 avanço do posterior, 008 saída. |
| `step_up_32` | 001 aproximação, 002 flexão com o posterior apoiado, 003 elevação inicial do líder, 004 líder passa pela quina, 005 preparação da sola para o topo, 006 contato, 007 transferência, 008 liberação posterior, 009 avanço da segunda perna, 010 saída. |

O ganho de quadros dá mais resolução às trocas de apoio dentro da duração física medida. Até 4 u vale a locomoção ajustada. De 4 a 12 u, a arte ativa é `step_up_low`, com o limite inferior excluído. Acima de 12 u, o jogo usa a locomoção nas subidas enquanto as outras artes estão em produção. A folha de quatro quadros anterior permanece acessível na prévia de arte provisória.

### Aterrissagens e quedas controladas

| Animação | Quadros previstos | Altura e geometria | ΔX do pivô | Apoio dos pés | Apoio das mãos | Situação |
|---|---:|---|---|---|---|---|
| `landing_prepare` | 4 | ∆Y restante até piso confirmado | Medir previsão do trecho aéreo pela velocidade. | Pés livres, orientam solas para o piso. | Livres, preparam equilíbrio. | Folha local · `landing_prepare.png` |
| `land_light` | 4 | ∆Y = 0 no contato · classe de impacto leve | Medir saída com velocidade residual. | Contato e flexão leve, transferência à passada. | Livres. | Folha local · `landing_light.png` |
| `land_medium` | 6 | ∆Y = 0 no contato · impacto médio a calibrar | Medir frenagem após o pouso. | Uma sola e depois a segunda ou contato duplo, com flexão. | Livres, equilibram. | Folha local · `lading_medium.png` |
| `land_heavy` | 8 | ∆Y = 0 no contato · impacto alto a calibrar | Medir frenagem segundo velocidade de impacto. | Solas recebem carga e joelhos flexionam profundamente. | Livres · palma só se a recuperação a exigir. | Folha local · `landing_heavy.png` |
| `land_critical` | 12 | ∆Y = 0 no contato · intensidade pela velocidade | Medir recuo ou compressão após o pouso. | Solas absorvem primeiro · joelho pode tocar depois. | Palma pode amparar após impacto · indicar a carga. | Folha local · `landing-critical.png` |
| `controlled_drop` | 6 | Estudo histórico >64–160 u · hoje >65 u usa queda | Medir saída da borda, voo e apoio inferior. | Último apoio superior, soltura e novo apoio embaixo. | Livres, sem agarrar a quina. | Folha local · `controlled_drop.png` |
| `land_forward_recovery` | 6 | Mesmo piso após pouso | Medir passos corretivos à frente. | Dianteiro recebe desequilíbrio · segundo recupera base. | Livres. | Folha local · `land_forward_recovery_gemini.png` |
| `land_backward_recovery` | 6 | Mesmo piso após pouso | Medir passo corretivo para trás. | Posterior busca apoio · dianteiro amortece a rotação. | Livres. | Folha local · `land_backward_recovery_gemini.png` |
| `land_to_run` | 6 | Mesmo piso ou continuação válida do apoio | Medir até o primeiro ciclo de corrida. | Líder absorve e abre primeira passada. | Livres, passam à corrida. | Folha local · `land_to_run_gemini.png` |
| `land_to_crouch` | 6 | Piso e folga para cápsula de 106 u | Medir saída parada e a primeira passada baixa. | Solas amortecem e ficam carregadas em postura baixa. | Livres, recolhidas. | Folha local · `land_to_crouch_gemini.png` |
| `landing_stumble` | 8 | Mesmo piso após pouso instável | Medir passos até perder ou retomar controle. | Líder procura apoio · pé móvel pode deslizar. | Livres · chão só se houver queda. | Folha local · `landing_stumble_gemini.png` |
| `landing_stumble_recovery` | 6 | Piso corretivo após tropeço | Medir último passo até base estável. | Plantar pé corretivo e equilibrar no segundo. | Livres, retomam guarda. | Folha local · `landing_stumble_recovery_gemini.png` |

### Subidas e descidas apoiadas

| Animação | Quadros previstos | Altura e geometria | ΔX do pivô | Apoio dos pés | Apoio das mãos | Situação |
|---|---:|---|---|---|---|---|
| `mantle_low` | 10 | >65–96 u como referência da escalada vigente | Comparar ao gabarito de 96 u e 62 u · medir variante se distinta. | Inferior impulsiona · joelho/pé chega ao topo · transferir carga. | Palmas ancoram e liberam após a base firmar. | Reuso a decidir |
| `mantle_high` | 12 | >96–160 u conceituais | Medir tração na face e avanço após liberar cápsula. | Pé de face se válido · joelho/pé no topo antes de levantar. | Duas mãos carregam primeiro na quina. | Medir protótipo |
| `mantle_down` | 10 | Topo até destino terrestre ao alcance | Medir giro, rebaixamento e eventual soltura aérea. | Apoios no topo até o giro · pés procuram piso inferior. | Mãos fixas no topo · soltar com apoio inferior. | Medir protótipo |

### Integração com Ledge Grab

| Animação | Quadros previstos | Altura e geometria | ΔX do pivô | Apoio dos pés | Apoio das mãos | Situação |
|---|---:|---|---|---|---|---|
| `ledge_descend` | 12 | Do topo à âncora de suspensão · ∆Y conforme alcance | Medir giro em torno do lábio. | Pés sustentam em cima e liberam antes da suspensão. | Mãos pegam quina antes de perder os pés. | Medir protótipo |
| `mantle_to_ledge` | 8 | Topo perdido · âncora de suspensão ainda válida | Medir retorno à suspensão. | Retirar pé ou joelho do topo perdido. | Mão firme mantém carga · segunda recupera. | Medir protótipo |
| `ledge_climb_to_walk` | 6 | Da âncora até o topo | Medir tração e primeira passada de caminhada. | Joelho/pé planta e outro abre caminhada. | Soltam após transferir carga ao pé. | Medir protótipo |
| `ledge_climb_to_run` | 8 | Da âncora ao topo com pista de corrida | Medir tração e primeira passada de corrida. | Base superior antes da aceleração. | Fixas na subida, livres na saída. | Medir protótipo |
| `ledge_climb_to_crouch` | 6 | Da âncora ao topo com folga de 106 u | Medir subida e saída agachada. | Joelho/pé planta, segunda sola fixa a base baixa. | Palmas mantêm quina até transferência. | Medir protótipo |
| `ledge_climb_abort` | 8 | Altura de interrupção relativa à âncora | Medir recuo ao apoio seguro. | Retirar pé livre · manter pé em carga se houver. | Manter ou recuperar mão firme · evitar soltar ambas. | Medir protótipo |
| `ledge_grab_recovery` | 8 | Cota da mesma âncora | Medir balanço do tronco em torno da âncora. | Livres ou amortecem na parede válida. | Mão carregada fixa · estabilizar a outra. | Medir protótipo |
| `ledge_to_mantle` | 8 | Da suspensão ao topo elegível | Medir alinhamento e avanço superior. | Livres/na face · joelho ou pé recebe topo. | Palmas passam de tração a pressão. | Medir protótipo |
| `ledge_support_transfer` | 8 | Diferença entre duas âncoras alcançáveis | Medir distância entre os pontos de apoio. | Livres ou na face válida. | Destino pega antes de origem soltar. | Medir protótipo |

### Corrida e parkour

| Animação | Quadros previstos | Altura e geometria | ΔX do pivô | Apoio dos pés | Apoio das mãos | Situação |
|---|---:|---|---|---|---|---|
| `run_step_up` | 6 | >4–32 u · referência 32 u | 50 u e 0,180 s a 32 u com entrada 400 u/s | Posterior encurta · líder assenta antes da recuperação para corrida. | Livres, ritmo de corrida. | A produzir |
| `run_high_step_up` | 8 | >32–65 u · checar 42/65 u | 50 u · 0,201 s a 42 u e 0,274 s a 65 u com entrada 400 u/s | Posterior sustenta primeiro · líder carrega no topo · marcar separado o caso de 65 u. | Livres. | A produzir |
| `run_mantle_low` | 10 | >65–96 u em estudo, com pista de aproximação | Medir corrida, redução junto à face e saída. | Última passada prepara pé/joelho no topo. | Palmas confirmam a quina antes da carga. | Medir protótipo |
| `run_step_down` | 6 | >16–32 u · referência 32 u | 52,21 u e 0,159 s a 32 u com entrada 400 u/s | Posterior libera depois de a líder alcançar abaixo. | Livres. | A produzir |
| `run_high_step_down` | 8 | >32–65 u · checar 42/65 u | 53,41 u · 0,183 s a 42 u e 0,336 s a 65 u com corrida e pausa alta | Posterior absorve frenagem, líder recebe apoio inferior antes de retomar corrida. | Livres. | A produzir |
| `speed_vault` | 10 | Obstáculo estreito · medir altura e profundidade | Medir aproximação, largura e pouso além da peça. | Pés cruzam obstáculo e pousam no destino. | Mão de apoio toca topo e solta após cruzar. | Medir protótipo |
| `running_drop` | 6 | Borda com corrida e piso inferior validado | Medir deriva na saída e arco aéreo. | Último contato correndo · pés livres até pousar. | Livres. | Medir protótipo |
| `landing_roll` | 12 | Piso de contato após impacto com impulso compatível | Medir avanço da rolagem. | Pé recebe contato, ombro/costas giram, pés recuperam base. | Mão pode orientar entrada · registrar se houver carga. | Medir protótipo |
| `landing_roll_to_run` | 6 | Piso contínuo na saída da rolagem | Medir até a primeira passada corrida. | Pé anterior assenta e acelera quando termina o giro. | Deixam o piso antes do contrapasso. | Medir protótipo |
| `landing_roll_to_idle` | 4 | Mesmo piso da saída da rolagem | Medir frenagem · 0 em repouso. | Solas recuperam apoio e estabilizam. | Livres após sair da rolagem. | Medir protótipo |

### Rampas, escadas, materiais e equilíbrio

| Animação | Quadros previstos | Altura e geometria | ΔX do pivô | Apoio dos pés | Apoio das mãos | Situação |
|---|---:|---|---|---|---|---|
| `walk_slope_up` | 8 | Rampa medida · ∆Y = −ΔX·tan θ | Medir avanço por ciclo no plano inclinado. | Solas seguem a inclinação · posterior empurra sem patinar. | Livres, caminhada. | Medir protótipo |
| `walk_slope_down` | 8 | Rampa medida · ∆Y = +ΔX·tan θ | Medir passada sob frenagem. | Líder assenta abaixo e absorve · posterior faz rolagem da sola. | Livres, equilibram. | Medir protótipo |
| `run_slope_up` | 8 | Rampa medida · ∆Y = −ΔX·tan θ | Medir ciclo com velocidade ajustada. | Sola de propulsão fixa · respeitar alcance do próximo apoio. | Livres, corrida. | Medir protótipo |
| `run_slope_down` | 8 | Rampa medida · ∆Y = +ΔX·tan θ | Medir avanço sob gravidade e frenagem. | Líder amortece embaixo · voo breve só com trajetória válida. | Livres, corrida. | Medir protótipo |
| `walk_uneven` | 8 | Perfil do piso alterna cotas medidas | Medir um ciclo no trecho irregular. | Alternar cotas das solas · manter a carregada no ponto atual. | Livres. | Medir protótipo |
| `balance_walk` | 8 | Apoio estreito contínuo · medir largura e inclinação | Medir ciclo curto sobre o eixo do apoio. | Passos curtos, sola no eixo do apoio. | Livres, abertas. | Medir protótipo |
| `balance_recovery` | 6 | Cota do apoio corretivo a medir | Medir correção até base estável. | Um pé plantado · outro amplia a base. | Livres, estabilizam. | Medir protótipo |
| `slope_slide_enter` | 4 | Rampa · ∆Y acompanha plano | Medir início da perda de tração. | Posterior perde aderência · anterior recebe carga. | Livres, compensam aceleração. | Medir protótipo |
| `slope_slide` | 6 | Rampa descendo · ∆Y = +ΔX·tan θ | Avanço pela velocidade de deslize e duração. | Solas deslizam sobre plano, sem passada plantada artificial. | Livres. | Medir protótipo |
| `slope_slide_brake` | 6 | Rampa ou transição de piso | Medir distância até recuperar tração. | Dianteiro pressiona o plano e volta a travar a sola. | Livres, compensam recuo. | Medir protótipo |
| `slope_slide_exit` | 4 | Fim da rampa ou piso de saída | Medir até o primeiro passo ou parada. | Sola da frenagem fixa · outra assume o novo apoio. | Livres. | Medir protótipo |
| `walk_mud` | 8 | Piso de lama · afundamento a medir | Medir passada e tempo de soltura. | Sola carregada afunda · outro pé livre antes de retornar. | Livres. | Medir protótipo |
| `run_mud` | 8 | Piso de lama · afundamento a medir | Medir avanço sob arrasto. | Sola impulsiona · outra libera e avança. | Livres, contrapasso forte. | Medir protótipo |
| `walk_sand` | 8 | Areia · afundamento a medir | Medir passada e perda de tração. | Calcanhar afunda e sola recupera em seguida. | Livres. | Medir protótipo |
| `run_sand` | 8 | Areia · afundamento a medir | Medir passada efetiva com arrasto. | Sola impulsiona contra areia · perna livre avança. | Livres, maior esforço. | Medir protótipo |
| `walk_slippery` | 8 | Piso escorregadio, referência plana | Medir passada e deriva da sola. | Apoio alternado · deriva só quando a tração cai. | Livres, abertas. | Medir protótipo |
| `slip_forward` | 6 | Cota do plano escorregadio | Medir deriva anterior até recuperar ou cair. | Sola carregada escapa à frente · outro pé corrige. | Livres. | Medir protótipo |
| `slip_backward` | 6 | Cota do plano escorregadio | Medir deriva posterior até recuperar ou cair. | Sola carregada escapa para trás · outro pé abre base. | Livres, protegem sem apoiar antes da hora. | Medir protótipo |
| `slip_recovery` | 6 | Cota do apoio corretivo | Medir passo final até cessar deriva. | Primeira sola estável trava · segunda recupera base. | Livres, voltam à guarda. | Medir protótipo |
| `foot_stuck_release` | 6 | Piso aderente · afundamento a medir | Medir avanço após liberação da sola. | Pé preso fixo até soltar · outro suporta a tração. | Livres. | Medir protótipo |
| `unstable_surface_balance` | 8 | Cota variável do suporte | Medir correção relativa ao suporte em movimento. | Solas acompanham suporte e alternam carga. | Livres. | Medir protótipo |
| `edge_look_down` | 6 | Topo seguro, cota inferior variável | ΔX = 0 enquanto observa. | Solas no topo · inclinar tronco sem cruzar margem. | Livres. | Medir protótipo |
| `edge_brake` | 8 | Topo antes de queda · profundidade variável | Medir frenagem com velocidade de entrada. | Plantar sola no lado seguro. | Livres, contrapeso. | Medir protótipo |
| `edge_balance` | 8 | Cota do lábio enquanto apoiado | Medir oscilação do corpo com margem disponível. | Um pé carrega · outro recompõe base atrás. | Livres, abertas. | Medir protótipo |
| `edge_balance_recovery` | 6 | Cota do topo seguro | Medir passo de recuo para dentro do topo. | Pé corretivo recua e carrega. | Livres, retomam base. | Medir protótipo |
| `edge_fall_backward` | 6 | Do topo até queda posterior | Medir deriva para trás e soltura. | Última sola perde borda · pernas livres. | Livres, reage ao desequilíbrio. | Medir protótipo |
| `edge_grab_recovery` | 8 | Da perda de equilíbrio até âncora de suspensão | Medir alcance e amortecimento no agarre. | Deixam topo · só tocam face válida. | Mão pega na captura, outra confirma. | Medir protótipo |
| `crouch_edge_look_down` | 6 | Topo seguro em postura de 106 u | ΔX = 0 enquanto observa. | Solas carregadas e joelhos fletidos. | Livres e próximas. | Medir protótipo |
| `crouch_edge_idle` | 4 | Topo seguro · cota inferior variável | ΔX = 0 na espera. | Dois apoios no lado seguro, centro baixo. | Livres. | Medir protótipo |

### Agachamento e fadiga

| Animação | Quadros previstos | Altura e geometria | ΔX do pivô | Apoio dos pés | Apoio das mãos | Situação |
|---|---:|---|---|---|---|---|
| `crouch_high_step_up` | 8 | Acima de 24 u · estudo histórico 32–64 u | Medir com teto e cápsula do novo protótipo. | Posterior carrega baixo até líder alcançar topo. | Livres · se exigir mãos, avaliar mantle. | Medir protótipo |
| `crouch_mantle` | 10 | Altura e teto da trajetória baixa | Medir avanço do apoio inferior ao topo. | Pé ou joelho recebe topo com peito baixo. | Palmas confirmam topo e transferem carga. | Medir protótipo |
| `crouch_high_step_down` | 8 | Acima do limite de 24 u · validar altura | Medir aproximação e novo apoio sob teto. | Posterior carrega topo · líder assenta mantendo postura. | Livres, recolhidas. | Medir protótipo |
| `high_step_up_fatigued` | 8 | Degrau alto >32–65 u de referência | Medir tempo adicional com a mesma altura. | Mesmos apoios com transferência mais lenta. | Livres · esforço sem novo apoio. | Medir protótipo |
| `mantle_low_fatigued` | 12 | Topo da técnica baixa | Medir pausas e avanço com fadiga. | Pé/joelho recebe topo após tração. | Mãos fixas na pausa · saem com base firme. | Medir protótipo |
| `mantle_high_fatigued` | 16 | Topo de estudo >96–160 u | Medir tração, descanso e avanço. | Pé/joelho só apoia se tocar face/topo real. | Mãos sustentam pausas sem arrastar âncoras. | Medir protótipo |
| `mantle_down_fatigued` | 12 | Do topo ao piso inferior alcançável | Medir descida e soltura com fadiga. | Pés procuram apoio inferior antes de receber carga. | Mãos liberam após transferir. | Medir protótipo |
| `idle_fatigued` | 8 | Piso neutro, ∆Y = 0 | ΔX = 0. | Solas fixas, mudança discreta de peso. | Livres ou nas próprias coxas. | Medir protótipo |
| `walk_fatigued` | 8 | Piso de referência | Medir ciclo e redução da passada. | Passos curtos sem arrastar sola plantada. | Livres, balanço menor. | Medir protótipo |
| `exhausted_enter` | 6 | Piso seguro, ∆Y = 0 | Medir frenagem até repouso. | Última sola planta antes de encurvar. | Livres ou nas coxas. | Medir protótipo |
| `exhausted_idle` | 8 | Piso seguro, ∆Y = 0 | ΔX = 0. | Solas carregadas, joelhos fletidos. | Livres ou nas coxas. | Medir protótipo |
| `exhausted_exit` | 6 | Piso ou primeiro passo de retomada | 0 em saída parada · medir primeira passada móvel. | Elevar tronco sobre base firme antes de transferir. | Soltar coxas, se usadas. | Medir protótipo |

### Dano, interrupções e combate

| Animação | Quadros previstos | Altura e geometria | ΔX do pivô | Apoio dos pés | Apoio das mãos | Situação |
|---|---:|---|---|---|---|---|
| `fall_hurt_light` | 6 | Piso de impacto · altura vem da queda | Medir deriva leve. | Solas amortecem, passo corrige. | Livres. | Medir protótipo |
| `fall_hurt_heavy` | 8 | Piso de impacto · classe pela velocidade | Medir recuo até base baixa. | Flexão acentuada · joelho só toca se previsto. | Palma pode amparar após impacto. | Medir protótipo |
| `fall_collapse` | 10 | Piso de impacto ou apoio perdido | Medir primeira colisão até repouso. | Solas perdem carga · joelho ou tronco assume apoio. | Palmas podem amortecer antes do tronco. | Medir protótipo |
| `fall_recovery_kneeling` | 8 | Piso de joelho, ∆Y da superfície = 0 | Medir transferência local. | Joelho e sola · transferir à sola antes de levantar. | Piso ou perna para apoio auxiliar · liberar ao estabilizar. | Medir protótipo |
| `fall_recovery_ground` | 10 | Piso onde corpo repousa | Medir do repouso ao joelho e base em pé. | Pé aproxima, joelho apoia, solas carregam na saída. | Palma pressiona piso · solta com base firme. | Medir protótipo |
| `fall_death` | 12 | Piso do impacto fatal | Medir arrasto · 0 em repouso. | Solas deixam de sustentar · corpo repousa. | Sem agarre · mãos acompanham repouso. | Medir protótipo |
| `step_up_abort` | 4 | Degrau >4–32 u com retorno válido | Medir recuo desde a interrupção. | Pé carregado fica fixo · livre recolhe. | Livres. | Medir protótipo |
| `high_step_up_abort` | 6 | Degrau >32–65 u · verificar retorno por fase | Medir retorno ou entrada aérea. | Pé que sustenta mantém apoio até retornar. | Livres, compensação. | Medir protótipo |
| `mantle_low_abort` | 6 | Topo baixo na fase cancelável | Medir retorno à base ou suspensão. | Retirar pé/joelho livre · procurar piso ou face. | Mão segura fica até novo apoio. | Medir protótipo |
| `mantle_high_abort` | 8 | Topo alto na fase cancelável | Medir retorno à âncora ou queda. | Retirar pé/joelho livre · face só se alcançar. | Mão segura sustenta até recuperar ou perder âncora. | Medir protótipo |
| `mantle_down_abort` | 8 | Entre topo e piso inferior por fase | Medir retorno acima ou progressão abaixo. | Preservar sola carregada antes de inverter. | Manter mãos no topo enquanto sem base firme. | Medir protótipo |
| `traversal_turn` | 6 | Patamar apto a inverter | Medir inversão e mudança de passada. | Pé plantado pivota · outro chega antes da transferência. | Livres ou mantêm âncora na técnica com mãos. | Medir protótipo |
| `traversal_brake` | 6 | Cota do patamar de frenagem | Medir distância conforme velocidade. | Pé da frenagem planta · segundo recupera a base. | Livres, contrapeso. | Medir protótipo |
| `traversal_support_loss` | 6 | Sem apoio confirmado após soltura | Medir perda até a entrada aérea. | Sola perde contato, perna fica sem carga. | Livres, salvo captura válida. | Medir protótipo |
| `traversal_fall_recovery` | 8 | Piso alcançável após perder apoio | Medir arco e primeiro passo seguro. | Livres até contato · depois flexão e transferência. | Livres, estabilizam. | Medir protótipo |
| `traversal_stumble` | 8 | Patamar irregular ou transferência ruim | Medir deriva até estabilizar ou cair. | Líder procura chão · outro recolhe. | Livres, abrem. | Medir protótipo |
| `traversal_stumble_recovery` | 6 | Piso firme após tropeço | Medir passo corretivo e saída. | Corretivo planta antes de mudar carga. | Livres, retomam balanço. | Medir protótipo |
| `slope_attack_1_up` | 8 | Rampa ascendente · cotas das solas medidas | Medir avanço da base e alcance do jab separados. | Base em dois níveis · dianteiro recebe carga. | Jab · outra mão protege. | Medir protótipo |
| `slope_attack_1_down` | 8 | Rampa descendente com base segura | Medir avanço da base e alcance do jab. | Dianteiro abaixo · posterior freia. | Jab · outra em guarda. | Medir protótipo |
| `slope_attack_2_up` | 8 | Rampa ascendente com base firme | Medir avanço e rotação do cross. | Posterior pivota · dianteiro recebe carga acima. | Cross · outra protege. | Medir protótipo |
| `slope_attack_2_down` | 8 | Rampa descendente · cotas medidas | Medir avanço do cross sem mudar a sola plantada. | Posterior pivota acima · dianteiro carrega abaixo. | Cross · outra em guarda. | Medir protótipo |
| `slope_kick_1_up` | 8 | Rampa ascendente · cotas de base e alvo medidas | Medir ΔX da base separado do arco do chute. | Sola de carga fixa · perna livre chuta/recolhe. | Livres ou em guarda. | Medir protótipo |
| `slope_kick_1_down` | 8 | Rampa descendente com apoio firme | Medir posição do corpo separada do arco do chute. | Sola de carga fixa · perna livre chuta/recolhe. | Livres, estabilizam. | Medir protótipo |
| `step_up_attack` | 8 | Topo confirmado · altura depende da técnica | Medir ataque a partir do apoio alto. | Líder carregado · só liberar perna que não sustenta. | Guarda ou golpe. | Medir protótipo |
| `step_down_attack` | 8 | Apoio inferior confirmado | Medir ataque a partir do contato inferior. | Sola inferior carrega até estabilizar. | Guarda ou golpe. | Medir protótipo |
| `drop_attack` | 8 | Queda · ∆Y segue trajetória | Medir arco e alcance da hitbox separados. | Livres até piso. | Mãos de golpe ou guarda, sem apoio. | Medir protótipo |
| `landing_to_attack` | 6 | Após contato estável no mesmo piso | Medir avanço do amortecimento ao ataque. | Sola carrega antes de liberar golpe. | Guarda ou golpe na janela válida. | Medir protótipo |
| `roll_to_combat` | 6 | Piso de saída da rolagem | Medir da última volta à base de combate. | Solas recuperam base antes do ataque. | Apoio manual, se usado, libera antes da guarda. | Medir protótipo |
| `traversal_hurt` | 6 | Cota e fase do dano | Medir knockback real. | Sola em carga reage · livres se perder apoio. | Livres ou manter mão firme se for possível. | Medir protótipo |
| `traversal_lose_balance` | 8 | Patamar, rampa ou borda de origem | Medir deriva até correção ou queda. | Carregado perde base · outro busca apoio. | Livres, equilibram. | Medir protótipo |

### Suspensão e captura

| Animação | Quadros previstos | Altura e geometria | ΔX do pivô | Apoio dos pés | Apoio das mãos | Situação |
|---|---:|---|---|---|---|---|
| `ledge_idle` | 4 | Âncora fixa · medir distância mãos–pivô | ΔX = 0 suspenso. | Livres ou na parede válida. | Duas mãos fixas na âncora durante respiração. | Pose local · `ledge_idle_001.png` |
| `ledge_grab` | 4 | Do ar à âncora alcançável | Medir aproximação e amortecimento. | Sem piso · amortecem na parede válida. | Mãos fixam quina no instante da captura. | Medir protótipo |

### Subida, soltura e deslocamento

| Animação | Quadros previstos | Altura e geometria | ΔX do pivô | Apoio dos pés | Apoio das mãos | Situação |
|---|---:|---|---|---|---|---|
| `ledge_climb` | 8 | Da suspensão até o topo | Medir tração e avanço quando quadril liberar. | Joelho ou pé recebe topo · segundo estabiliza. | Palmas tracionam e soltam após transferência. | Medir protótipo |
| `ledge_drop` | 4 | Da suspensão até a primeira pose aérea | Medir deriva após soltura. | Deixam face ou permanecem livres. | Ambas soltam no evento de queda. | Medir protótipo |
| `ledge_move` | 8 | Mesma cota do apoio horizontal | Medir ciclo e extensão do suporte. | Livres ou na face válida. | Mão nova confirma antes da posterior soltar. | Medir protótipo |

### Preparação e saltos

| Animação | Quadros previstos | Altura e geometria | ΔX do pivô | Apoio dos pés | Apoio das mãos | Situação |
|---|---:|---|---|---|---|---|
| `ledge_jump_prepare` | 4 | Âncora fixa · pé chega a ponto válido da face | ΔX = 0 durante compressão. | Pé planta na parede antes do impulso. | Fixas até o impulso. | Medir protótipo |
| `ledge_jump_backward` | 6 | Da âncora ao ápice para longe da face | Medir afastamento após soltura. | Pé empurra a parede e fica livre. | Soltam no impulso. | Medir protótipo |
| `ledge_jump_upward` | 6 | Saída ascendente · medir teto e topo | Medir avanço junto à subida. | Pé empurra face e recolhe. | Soltam no impulso · respeitar topo sólido. | Medir protótipo |
| `ledge_jump_free` | 6 | Saída sem parede, ápice a medir | Medir deriva do balanço. | Livres desde a preparação. | Mãos tracionam ou balançam · liberam no impulso. | Medir protótipo |

### Reação a dano

| Animação | Quadros previstos | Altura e geometria | ΔX do pivô | Apoio dos pés | Apoio das mãos | Situação |
|---|---:|---|---|---|---|---|
| `ledge_hurt` | 4 | Mesma cota da âncora se mantiver apoio | ΔX = 0 da mão carregada · medir deriva se cair. | Livres ou amortecem na face. | Uma mão firme · perda das duas entra em queda. | Medir protótipo |

### Chutes com a perna direita

| Animação | Quadros previstos | Altura e geometria | ΔX do pivô | Apoio dos pés | Apoio das mãos | Situação |
|---|---:|---|---|---|---|---|
| `crouch_kick_2` | 8 | Piso plano · postura de 106 u · altura do chute a medir | Medir alcance separado da posição da base. | Direita chuta · outra sola fixa. Conferir ANIM-020. | Livres, guarda. | Planejamento |
| `kick_2` | 8 | Piso plano em pé · altura do chute a medir | Medir alcance separado do avanço da base. | Direita estende e recolhe · outra sola fixa. Conferir ANIM-020. | Livres, guarda. | Planejamento |

### Rastejamento

| Animação | Quadros previstos | Altura e geometria | ΔX do pivô | Apoio dos pés | Apoio das mãos | Situação |
|---|---:|---|---|---|---|---|
| `crawl_enter` | 6 | Do piso à postura de rastejo · colisor a definir | Medir entrada até o primeiro apoio. | Solas/joelhos/pontas entram na ordem da pose. | Palmas/antebraços antes da carga do tronco. | Opcional |
| `crawl_idle` | 4 | Piso de rastejo | ΔX = 0. | Joelhos/pontas/solas mantêm pose-mestre. | Palmas/antebraços firmes onde sustentam. | Opcional |
| `crawl_move` | 8 | Piso contínuo · folga do colisor a definir | Medir avanço por ciclo. | Alternar propulsão de joelhos e pontas. | Alternar mãos/antebraços com apoio carregado fixo. | Opcional |
| `crawl_step_up` | 8 | Desnível a medir com colisor de rastejo | Medir avanço e elevação ao topo. | Joelho ou pé impulsiona e segue ao topo. | Mão/antebraço confirma topo antes de puxar. | Opcional |
| `crawl_step_down` | 8 | Desnível a medir com colisor de rastejo | Medir aproximação e chegada abaixo. | Joelho/pé fica acima até carga inferior. | Mão/antebraço confirma piso baixo antes de puxar. | Opcional |
| `crawl_exit` | 6 | Piso e teto para postura de saída | Medir reposição de apoio até levantar. | Joelhos transferem peso às solas uma por vez. | Palmas soltam quando solas sustentam. | Opcional |

### Lesões prolongadas

| Animação | Quadros previstos | Altura e geometria | ΔX do pivô | Apoio dos pés | Apoio das mãos | Situação |
|---|---:|---|---|---|---|---|
| `injured_idle` | 6 | Piso plano · ∆Y = 0 | ΔX = 0. | Peso na perna íntegra, posição da outra conforme lesão. | Livres ou protegem lesão. | Opcional |
| `injured_walk` | 8 | Piso plano inicial · terreno a confirmar | Medir passada assimétrica por lado e lesão. | Carga menor no membro lesionado, sem trocar lado. | Livres, contrapõem o mancar. | Opcional |

### Movimentos em estudo

| Animação | Quadros previstos | Altura e geometria | ΔX do pivô | Apoio dos pés | Apoio das mãos | Situação |
|---|---:|---|---|---|---|---|
| `block` | — | Piso de combate · altura da guarda depende do golpe | ΔX = 0 em guarda · recuo em separado. | Solas estáveis, posterior absorve. | Antebraços protegem sem apoio externo. | Ideia |
| `dodge` | — | Piso e postura final da esquiva | Medir alcance efetivo. | Pé primeiro impulsiona · outro recupera base. | Livres ou apoio só se previsto. | Ideia |
| `attack_air` | — | Altura da fase aérea de ataque | Medir arco e alcance ofensivo separados. | Sem apoio antes do pouso. | Golpe ou contrapeso. | Ideia |
| `dash` | — | Piso de referência · variação a definir | Medir arrancada, alcance e frenagem. | Pé impulsiona · outros apoios acompanham velocidade. | Livres, estabilizam. | Ideia |
| `slide` | — | Piso de deslize · colisor a definir | Medir entrada, deslize e frenagem. | Pé inicia, depois contato deslizante conforme postura. | Livres ou apoio auxiliar previsto. | Ideia |
| `climb` | — | Face e altura da técnica escolhida | Avaliar reuso de assisted_climb ou Ledge Grab. | Pé/joelho confirma topo ou parede real. | Palmas ancoram em geometria visível. | Reuso a decidir |
| `wall_slide` | — | Face vertical · medir ∆Y até saída | ΔX quase zero na face · medir deriva e descida. | Pés tocam face só se realmente apoiados. | Mão toca somente se previsto. | Ideia |
| `wall_jump` | — | Parede e alcance aéreo a medir | Medir afastamento e ápice do impulso. | Pé impulsiona na face e libera. | Livres após eventual toque preparatório. | Ideia |
| `sit` | — | Piso ou assento de altura a definir | 0 em repouso · medir transição. | Solas no chão ou apoio previsto na pose. | Livres, coxas ou assento conforme geometria. | Ideia |
| `interact` | — | Altura de item ou objeto a medir | Medir aproximação e alcance da mão separados. | Plantados parado · alternam em coleta móvel. | Uma ou duas mãos confirmam contato conforme objeto. | Ideia |
| `victory` | — | Piso de celebração | 0 se parada · medir se houver salto. | Base firme fora da fase aérea. | Livres, gesto. | Ideia |
| `run_jump` | — | Da corrida ao ápice do salto em pé | Medir impulso e arco independentes do pulo agachado. | Última sola impulsiona · livres até pouso. | Livres, equilibram abertura das pernas. | Ideia |
| `slow_walk` | — | Piso e velocidade lenta a definir | Medir ciclo na velocidade escolhida. | Alternar carga e fixar sola até soltar. | Livres, contrapasso menor. | Ideia |
| `turn_in_place` | — | Piso da rotação, referência plana | 0 em giro parado · avaliar reuso de traversal_turn. | Um pé pivota, outro muda de posição antes de carregar. | Livres, equilibram. | Ideia |

## Histórico de produção e marcações originais

Os totais e resultados originais abaixo registram o planejamento anterior e a importação provisória.

## Antes de produzir

- [x] P0 — Conferir relatório e implementação Auto Step-Up, medidas e documentação atual.
- [x] P1 — Movimentação validada pelo usuário. Ajuste de altura do pulo agachado verificado na Godot.
- [x] Conferir `STATUS.md`, `ANIMATION_SPEC.md`, `ANIMATION_ERRORS.md`, `ANIMATION_WORKFLOW.md` e `LEDGE_GRAB_SPEC.md` quando pertinente.
- [x] Confirmar padrão vigente de canvas, escala, pivô e perfil.

## Primeiro movimento — step_up (6 quadros)

Proposta para degrau de 32 u, após validar a física. Aprovar primeiro as poses-chave de entrada, contato, transferência e recuperação; os demais quadros vêm depois. O keymaster é material de referência, não quadro adicional.

- [ ] `step_up_001.png` — Aproximação e antecipação.
- [ ] `step_up_002.png` — Elevação da perna livre.
- [ ] `step_up_003.png` — Contato do pé líder no topo.
- [ ] `step_up_004.png` — Transferência de peso e elevação do corpo.
- [ ] `step_up_005.png` — Avanço da segunda perna.
- [ ] `step_up_006.png` — Recuperação para a próxima passada.

## Critérios para concluir cada sequência

- [ ] Poses-chave aprovadas antes dos intermediários.
- [ ] Identidade, continuidade anatômica e membros de apoio conferidos (ANIM-020).
- [ ] Contatos e transferência de peso coerentes; sem apoio no vazio.
- [ ] PNGs individuais com alfa real, escala e pivô consistentes; sem cenário ou guias.
- [ ] Integração e validação manual no Godot antes de expandir variantes.

## Inventário por etapa

### P2 — Degraus básicos e elevados — 5 animações / 32 quadros

- [x] Inspecionar as cinco folhas, preservar as origens e normalizar os 32 quadros com alfa real.
- [x] Importar as cinco sequências no recurso ativo e integrar a física, os eventos de quadro e as interrupções.
- [x] Abrir a cena dedicada e observar capturas da Godot em caminhada e corrida.
- [x] Executar as suítes aprovadas. Terrain Traversal registrou 712 verificações sem falhas a 60 e a 30 FPS fixos. Auto Step-Up, combate e Corteceiro passaram na cópia limpa.
- [x] Avaliar a movimentação da Etapa 1 no jogo.
- [ ] Aprovar contatos e continuidade da arte final na Godot.
- [ ] Registrar aprovação definitiva do usuário para cada sequência.

As caixas das sequências abaixo ficam reservadas à aprovação final. Parâmetros, comandos, resultados e limitações estão no [relatório da Etapa 1](TERRAIN_TRAVERSAL_ETAPA_1.md).

- [ ] `step_up` — 6 quadros (`step_up_001.png` a `step_up_006.png`)
- [x] `micro_step_down` — 4 quadros (`micro_step_down_001.png` a `micro_step_down_004.png`)
- [x] `step_down` — 6 quadros (`step_down_001.png` a `step_down_006.png`)
- [ ] `high_step_up` — 8 quadros (`high_step_up_001.png` a `high_step_up_008.png`)
- [ ] `high_step_down` — 8 quadros (`high_step_down_001.png` a `high_step_down_008.png`)

### P3 — Núcleo de aterrissagem e queda controlada — 12 animações / 78 quadros

- [ ] `landing_prepare` — 4 quadros (`landing_prepare_001.png` a `landing_prepare_004.png`)
- [ ] `land_light` — 4 quadros (`land_light_001.png` a `land_light_004.png`)
- [ ] `land_medium` — 6 quadros (`land_medium_001.png` a `land_medium_006.png`)
- [ ] `land_heavy` — 8 quadros (`land_heavy_001.png` a `land_heavy_008.png`)
- [ ] `land_critical` — 12 quadros (`land_critical_001.png` a `land_critical_012.png`)
- [ ] `controlled_drop` — 6 quadros (`controlled_drop_001.png` a `controlled_drop_006.png`)
- [ ] `land_forward_recovery` — 6 quadros (`land_forward_recovery_001.png` a `land_forward_recovery_006.png`)
- [ ] `land_backward_recovery` — 6 quadros (`land_backward_recovery_001.png` a `land_backward_recovery_006.png`)
- [ ] `land_to_run` — 6 quadros (`land_to_run_001.png` a `land_to_run_006.png`)
- [ ] `land_to_crouch` — 6 quadros (`land_to_crouch_001.png` a `land_to_crouch_006.png`)
- [ ] `landing_stumble` — 8 quadros (`landing_stumble_001.png` a `landing_stumble_008.png`)
- [ ] `landing_stumble_recovery` — 6 quadros (`landing_stumble_recovery_001.png` a `landing_stumble_recovery_006.png`)

### P4 — Transposição com apoio das mãos — 3 animações / 32 quadros

- [ ] `mantle_low` — 10 quadros (`mantle_low_001.png` a `mantle_low_010.png`)
- [ ] `mantle_high` — 12 quadros (`mantle_high_001.png` a `mantle_high_012.png`)
- [ ] `mantle_down` — 10 quadros (`mantle_down_001.png` a `mantle_down_010.png`)

### P5 — Integração com Ledge Grab — 9 animações / 72 quadros

- [ ] `ledge_descend` — 12 quadros (`ledge_descend_001.png` a `ledge_descend_012.png`)
- [ ] `mantle_to_ledge` — 8 quadros (`mantle_to_ledge_001.png` a `mantle_to_ledge_008.png`)
- [ ] `ledge_climb_to_walk` — 6 quadros (`ledge_climb_to_walk_001.png` a `ledge_climb_to_walk_006.png`)
- [ ] `ledge_climb_to_run` — 8 quadros (`ledge_climb_to_run_001.png` a `ledge_climb_to_run_008.png`)
- [ ] `ledge_climb_to_crouch` — 6 quadros (`ledge_climb_to_crouch_001.png` a `ledge_climb_to_crouch_006.png`)
- [ ] `ledge_climb_abort` — 8 quadros (`ledge_climb_abort_001.png` a `ledge_climb_abort_008.png`)
- [ ] `ledge_grab_recovery` — 8 quadros (`ledge_grab_recovery_001.png` a `ledge_grab_recovery_008.png`)
- [ ] `ledge_to_mantle` — 8 quadros (`ledge_to_mantle_001.png` a `ledge_to_mantle_008.png`)
- [ ] `ledge_support_transfer` — 8 quadros (`ledge_support_transfer_001.png` a `ledge_support_transfer_008.png`)

### P6 — Corrida, parkour e rolamento — 10 animações / 76 quadros

- [ ] `run_step_up` — 6 quadros (`run_step_up_001.png` a `run_step_up_006.png`)
- [ ] `run_high_step_up` — 8 quadros (`run_high_step_up_001.png` a `run_high_step_up_008.png`)
- [ ] `run_mantle_low` — 10 quadros (`run_mantle_low_001.png` a `run_mantle_low_010.png`)
- [ ] `run_step_down` — 6 quadros (`run_step_down_001.png` a `run_step_down_006.png`)
- [ ] `run_high_step_down` — 8 quadros (`run_high_step_down_001.png` a `run_high_step_down_008.png`)
- [ ] `speed_vault` — 10 quadros (`speed_vault_001.png` a `speed_vault_010.png`)
- [ ] `running_drop` — 6 quadros (`running_drop_001.png` a `running_drop_006.png`)
- [ ] `landing_roll` — 12 quadros (`landing_roll_001.png` a `landing_roll_012.png`)
- [ ] `landing_roll_to_run` — 6 quadros (`landing_roll_to_run_001.png` a `landing_roll_to_run_006.png`)
- [ ] `landing_roll_to_idle` — 4 quadros (`landing_roll_to_idle_001.png` a `landing_roll_to_idle_004.png`)

### P7 — Rampas, escadas, materiais, bordas e equilíbrio — 36 animações / 246 quadros

- [ ] `walk_slope_up` — 8 quadros (`walk_slope_up_001.png` a `walk_slope_up_008.png`)
- [ ] `walk_slope_down` — 8 quadros (`walk_slope_down_001.png` a `walk_slope_down_008.png`)
- [ ] `run_slope_up` — 8 quadros (`run_slope_up_001.png` a `run_slope_up_008.png`)
- [ ] `run_slope_down` — 8 quadros (`run_slope_down_001.png` a `run_slope_down_008.png`)
- [ ] `walk_stairs_up` — 8 quadros (`walk_stairs_up_001.png` a `walk_stairs_up_008.png`)
- [ ] `walk_stairs_down` — 8 quadros (`walk_stairs_down_001.png` a `walk_stairs_down_008.png`)
- [ ] `run_stairs_up` — 8 quadros (`run_stairs_up_001.png` a `run_stairs_up_008.png`)
- [ ] `run_stairs_down` — 8 quadros (`run_stairs_down_001.png` a `run_stairs_down_008.png`)
- [ ] `walk_uneven` — 8 quadros (`walk_uneven_001.png` a `walk_uneven_008.png`)
- [ ] `balance_walk` — 8 quadros (`balance_walk_001.png` a `balance_walk_008.png`)
- [ ] `balance_recovery` — 6 quadros (`balance_recovery_001.png` a `balance_recovery_006.png`)
- [ ] `slope_slide_enter` — 4 quadros (`slope_slide_enter_001.png` a `slope_slide_enter_004.png`)
- [ ] `slope_slide` — 6 quadros (`slope_slide_001.png` a `slope_slide_006.png`)
- [ ] `slope_slide_brake` — 6 quadros (`slope_slide_brake_001.png` a `slope_slide_brake_006.png`)
- [ ] `slope_slide_exit` — 4 quadros (`slope_slide_exit_001.png` a `slope_slide_exit_004.png`)
- [ ] `walk_mud` — 8 quadros (`walk_mud_001.png` a `walk_mud_008.png`)
- [ ] `run_mud` — 8 quadros (`run_mud_001.png` a `run_mud_008.png`)
- [ ] `walk_sand` — 8 quadros (`walk_sand_001.png` a `walk_sand_008.png`)
- [ ] `run_sand` — 8 quadros (`run_sand_001.png` a `run_sand_008.png`)
- [ ] `walk_slippery` — 8 quadros (`walk_slippery_001.png` a `walk_slippery_008.png`)
- [ ] `slip_forward` — 6 quadros (`slip_forward_001.png` a `slip_forward_006.png`)
- [ ] `slip_backward` — 6 quadros (`slip_backward_001.png` a `slip_backward_006.png`)
- [ ] `slip_recovery` — 6 quadros (`slip_recovery_001.png` a `slip_recovery_006.png`)
- [ ] `foot_stuck_release` — 6 quadros (`foot_stuck_release_001.png` a `foot_stuck_release_006.png`)
- [ ] `unstable_surface_balance` — 8 quadros (`unstable_surface_balance_001.png` a `unstable_surface_balance_008.png`)
- [ ] `edge_approach` — 4 quadros (`edge_approach_001.png` a `edge_approach_004.png`)
- [ ] `edge_look_down` — 6 quadros (`edge_look_down_001.png` a `edge_look_down_006.png`)
- [ ] `edge_idle` — 6 quadros (`edge_idle_001.png` a `edge_idle_006.png`)
- [ ] `edge_brake` — 8 quadros (`edge_brake_001.png` a `edge_brake_008.png`)
- [ ] `edge_balance` — 8 quadros (`edge_balance_001.png` a `edge_balance_008.png`)
- [ ] `edge_balance_recovery` — 6 quadros (`edge_balance_recovery_001.png` a `edge_balance_recovery_006.png`)
- [ ] `edge_fall_forward` — 6 quadros (`edge_fall_forward_001.png` a `edge_fall_forward_006.png`)
- [ ] `edge_fall_backward` — 6 quadros (`edge_fall_backward_001.png` a `edge_fall_backward_006.png`)
- [ ] `edge_grab_recovery` — 8 quadros (`edge_grab_recovery_001.png` a `edge_grab_recovery_008.png`)
- [ ] `crouch_edge_look_down` — 6 quadros (`crouch_edge_look_down_001.png` a `crouch_edge_look_down_006.png`)
- [ ] `crouch_edge_idle` — 4 quadros (`crouch_edge_idle_001.png` a `crouch_edge_idle_004.png`)

### P8 — Agachamento e fadiga — 14 animações / 122 quadros

- [ ] `crouch_step_up` — 6 quadros (`crouch_step_up_001.png` a `crouch_step_up_006.png`)
- [ ] `crouch_high_step_up` — 8 quadros (`crouch_high_step_up_001.png` a `crouch_high_step_up_008.png`)
- [ ] `crouch_mantle` — 10 quadros (`crouch_mantle_001.png` a `crouch_mantle_010.png`)
- [ ] `crouch_step_down` — 6 quadros (`crouch_step_down_001.png` a `crouch_step_down_006.png`)
- [ ] `crouch_high_step_down` — 8 quadros (`crouch_high_step_down_001.png` a `crouch_high_step_down_008.png`)
- [ ] `high_step_up_fatigued` — 8 quadros (`high_step_up_fatigued_001.png` a `high_step_up_fatigued_008.png`)
- [ ] `mantle_low_fatigued` — 12 quadros (`mantle_low_fatigued_001.png` a `mantle_low_fatigued_012.png`)
- [ ] `mantle_high_fatigued` — 16 quadros (`mantle_high_fatigued_001.png` a `mantle_high_fatigued_016.png`)
- [ ] `mantle_down_fatigued` — 12 quadros (`mantle_down_fatigued_001.png` a `mantle_down_fatigued_012.png`)
- [ ] `idle_fatigued` — 8 quadros (`idle_fatigued_001.png` a `idle_fatigued_008.png`)
- [ ] `walk_fatigued` — 8 quadros (`walk_fatigued_001.png` a `walk_fatigued_008.png`)
- [ ] `exhausted_enter` — 6 quadros (`exhausted_enter_001.png` a `exhausted_enter_006.png`)
- [ ] `exhausted_idle` — 8 quadros (`exhausted_idle_001.png` a `exhausted_idle_008.png`)
- [ ] `exhausted_exit` — 6 quadros (`exhausted_exit_001.png` a `exhausted_exit_006.png`)

### P9 — Dano por queda, interrupções e combate — 30 animações / 224 quadros

- [ ] `fall_hurt_light` — 6 quadros (`fall_hurt_light_001.png` a `fall_hurt_light_006.png`)
- [ ] `fall_hurt_heavy` — 8 quadros (`fall_hurt_heavy_001.png` a `fall_hurt_heavy_008.png`)
- [ ] `fall_collapse` — 10 quadros (`fall_collapse_001.png` a `fall_collapse_010.png`)
- [ ] `fall_recovery_kneeling` — 8 quadros (`fall_recovery_kneeling_001.png` a `fall_recovery_kneeling_008.png`)
- [ ] `fall_recovery_ground` — 10 quadros (`fall_recovery_ground_001.png` a `fall_recovery_ground_010.png`)
- [ ] `fall_death` — 12 quadros (`fall_death_001.png` a `fall_death_012.png`)
- [ ] `step_up_abort` — 4 quadros (`step_up_abort_001.png` a `step_up_abort_004.png`)
- [ ] `high_step_up_abort` — 6 quadros (`high_step_up_abort_001.png` a `high_step_up_abort_006.png`)
- [ ] `mantle_low_abort` — 6 quadros (`mantle_low_abort_001.png` a `mantle_low_abort_006.png`)
- [ ] `mantle_high_abort` — 8 quadros (`mantle_high_abort_001.png` a `mantle_high_abort_008.png`)
- [ ] `mantle_down_abort` — 8 quadros (`mantle_down_abort_001.png` a `mantle_down_abort_008.png`)
- [ ] `traversal_turn` — 6 quadros (`traversal_turn_001.png` a `traversal_turn_006.png`)
- [ ] `traversal_brake` — 6 quadros (`traversal_brake_001.png` a `traversal_brake_006.png`)
- [ ] `traversal_support_loss` — 6 quadros (`traversal_support_loss_001.png` a `traversal_support_loss_006.png`)
- [ ] `traversal_fall_recovery` — 8 quadros (`traversal_fall_recovery_001.png` a `traversal_fall_recovery_008.png`)
- [ ] `traversal_stumble` — 8 quadros (`traversal_stumble_001.png` a `traversal_stumble_008.png`)
- [ ] `traversal_stumble_recovery` — 6 quadros (`traversal_stumble_recovery_001.png` a `traversal_stumble_recovery_006.png`)
- [ ] `slope_attack_1_up` — 8 quadros (`slope_attack_1_up_001.png` a `slope_attack_1_up_008.png`)
- [ ] `slope_attack_1_down` — 8 quadros (`slope_attack_1_down_001.png` a `slope_attack_1_down_008.png`)
- [ ] `slope_attack_2_up` — 8 quadros (`slope_attack_2_up_001.png` a `slope_attack_2_up_008.png`)
- [ ] `slope_attack_2_down` — 8 quadros (`slope_attack_2_down_001.png` a `slope_attack_2_down_008.png`)
- [ ] `slope_kick_1_up` — 8 quadros (`slope_kick_1_up_001.png` a `slope_kick_1_up_008.png`)
- [ ] `slope_kick_1_down` — 8 quadros (`slope_kick_1_down_001.png` a `slope_kick_1_down_008.png`)
- [ ] `step_up_attack` — 8 quadros (`step_up_attack_001.png` a `step_up_attack_008.png`)
- [ ] `step_down_attack` — 8 quadros (`step_down_attack_001.png` a `step_down_attack_008.png`)
- [ ] `drop_attack` — 8 quadros (`drop_attack_001.png` a `drop_attack_008.png`)
- [ ] `landing_to_attack` — 6 quadros (`landing_to_attack_001.png` a `landing_to_attack_006.png`)
- [ ] `roll_to_combat` — 6 quadros (`roll_to_combat_001.png` a `roll_to_combat_006.png`)
- [ ] `traversal_hurt` — 6 quadros (`traversal_hurt_001.png` a `traversal_hurt_006.png`)
- [ ] `traversal_lose_balance` — 8 quadros (`traversal_lose_balance_001.png` a `traversal_lose_balance_008.png`)

## Expansões fora do inventário principal

Não iniciar automaticamente. Rastejamento requer especificação própria; lesões prolongadas ainda não foram aprovadas.

### M — Rastejamento — 40 quadros

- [ ] `crawl_enter` — 6 quadros (`crawl_enter_001.png` a `crawl_enter_006.png`)
- [ ] `crawl_idle` — 4 quadros (`crawl_idle_001.png` a `crawl_idle_004.png`)
- [ ] `crawl_move` — 8 quadros (`crawl_move_001.png` a `crawl_move_008.png`)
- [ ] `crawl_step_up` — 8 quadros (`crawl_step_up_001.png` a `crawl_step_up_008.png`)
- [ ] `crawl_step_down` — 8 quadros (`crawl_step_down_001.png` a `crawl_step_down_008.png`)
- [ ] `crawl_exit` — 6 quadros (`crawl_exit_001.png` a `crawl_exit_006.png`)

### N — Lesões prolongadas — 14 quadros

- [ ] `injured_idle` — 6 quadros (`injured_idle_001.png` a `injured_idle_006.png`)
- [ ] `injured_walk` — 8 quadros (`injured_walk_001.png` a `injured_walk_008.png`)

## Encerramento

- [ ] P10 — Refinar câmera, acessibilidade, variantes e level design.
- [ ] P11 — Avaliar futuras expansões ambientais e progressão mediante especificação.

Revisar sobreposições semânticas da seção 18.1 antes de produzir. Não contar a sequência-base novamente se substituída por variantes esquerda/direita.
