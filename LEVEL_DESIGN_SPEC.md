# LEVEL_DESIGN_SPEC — Floresta de Elyndor: Raízes Esquecidas

**Versão** — 1.2 · 10/12/2026\
**Base** — Cena existente `TestLevel.tscn`, controladores e recursos ativos no Godot 4.7.2. A revisão confere código e cenas e reaproveita as medições de alfa e o modelo de salto a 60 passos/s do levantamento v1.0. As distâncias calculadas e as dimensões propostas dependem de conferência jogável.

## Movimento, postura e stamina

Unidades de mundo abreviadas como **u**. Um tile de referência mede 32 u e ocupa 16 px lógicos no zoom vigente. A densidade gráfica é uma escolha de produção registrada no [TILESET_SPEC.md](TILESET_SPEC.md). Origem dos personagens no eixo dos pés, com Y positivo para baixo.

| Dado efetivo | Valor | Origem e consequência |
|---|---|---|
| Caminhada / corrida / caminhada agachada | 200 / 400 / 90 u/s (6,25 / 12,5 / 2,81 tiles/s) | `player.gd` com `Player.tscn` sem override. Agachado usa 45% da caminhada. |
| Aceleração e frenagem | Caminhada e ar atribuem a velocidade diretamente a partir da entrada. Corrida converge ao alvo em 0,25 s (de 0 a 400, cerca de 1600 u/s²). | A rampa usa diferença até o alvo dividida pelo tempo restante. Reversão muda a diferença de velocidade. |
| Saída da corrida | Soltar Shift mantendo a direção retorna à caminhada a 800 u/s² (400→200 em 0,25 s). Soltar direção aciona rampa até zero com prazo de física de 0,5 s, podendo aguardar até 1/16 s pelo próximo contato da passada. | O controlador usa prazo e conclusão visual. Entrada no agachamento converge a 2000 u/s² durante a animação de 0,20 s; o deslocamento agachado depois é direto. |
| Gravidade e decolagem | 980 u/s² para baixo, impulso de −520 u/s, física a 60 Hz. | `get_gravity()` usa o padrão de projeto sem override ou área gravitacional. Velocidade de queda cresce sem teto explícito no controlador. |
| Controle aéreo | Até 200 u/s, inclusive no passo em que salta correndo. Direção pode mudar no ar e, sem comando, X fica em 0. | Movimento aéreo normal atribui `direction * speed`. Knockback e morte seguem lógica própria. Ao sair agachado de uma borda pode persistir o deslocamento reduzido. |
| Corpo em pé / agachado | 38 × 168 / 38 × 106 u (1,19 × 5,25 / 1,19 × 3,31 tiles), raio de 19 u. | Cápsulas centradas em (0, −84) e (0, −53), base fixa em Y = 0. Baixa ao entrar no estado, ainda durante o movimento da arte. Para levantar, consulta os sólidos usando a máscara corporal. |
| Silhueta em pé / agachada | Primeiro quadro neutro: 32,45 × 164,80 u. Primeiro `crouch_idle`: 64,89 × 96,82 u. | PNG, alfa ≥ 128 e escala 0,515. A entrada e a saída de agachamento podem exibir tronco acima do volume físico reduzido. |
| Hurtbox em pé / agachada | Cápsulas 38 × 164 / 38 × 106 u, centros (0, −82) e (0, −53). | Recepção de dano na camada 2. O colisor caído fica em 38 × 38 u após terminar a animação de morte. |
| Salto e interrupções | Salto único no chão e custo de 10 pontos na decolagem. Preparação de 4 quadros a 24 FPS (≈0,167 s) com deslocamento terrestre e impulso no primeiro passo após a animação. | Requer comando novo, saldo na entrada e na decolagem e contato com o chão. Perder a borda durante o preparo cancela o impulso. |
| Janelas e restrições | Sem coyote time, jump buffer, salto variável ou salto duplo. Golpes requerem chão, postura em pé e saldo. | Soltar Espaço durante o voo preserva a trajetória vertical. Dois golpes podem encadear comandos no chão. Novo salto pode interromper `land` quando está em pé. Dano e morte têm prioridade sobre o controle. |
| Stamina | Capacidade e saldo inicial 100. Corrida 10/s, salto 10, jab 10 e cross 15. Regeneração 20/s após 1 s sem gasto, fora de ataque ou corrida ativa. | Em esgotamento durante a corrida, retomar após 20 pontos e novo pressionamento de Shift. Caminhada e agachamento são gratuitos. O salto e a aterrissagem permitem regeneração após o prazo. Capacidade restaurada no respawn. |

O jab dura 0,4 s (8 quadros a 20 FPS) e o cross, 0,5 s (8 a 16 FPS). Em ambos, o retângulo de impacto ocupa Y = −137 a −111 e X = 22 a 76 u à frente no quarto e quinto quadros. O controlador freia a entrada a 1000 e 800 u/s², respectivamente. Partindo de 400 u/s, a frenagem até zero ocupa cerca de 77–97 u no modelo discreto, antes de considerar paredes ou a perda de apoio. A reação padrão de dano parte de 180 u/s na horizontal, com desaceleração de 900 u/s². Reservar chão adicional para recuo, especialmente junto de espinhos e bordas.

O intervalo aproximado de regeneração para recuperar 10 pontos partindo de zero após o último gasto é de 1,5 s, se não houver ação bloqueadora. A progressão introdutória deve ter caminhada contínua ou rota alternativa para estado sem stamina. Onde houver salto obrigatório em uma revisão posterior, prever área plana e segura de espera nas duas direções e evitar sequências sob pressão. Um salto pode funcionar com a corrida bloqueada desde que o saldo cubra 10.

## Salto em espaço aberto

Com gravidade contínua, o modelo de referência dá 138,0 u de subida, ápice em 0,531 s, duração de 1,061 s e 212,2 u de alcance a 200 u/s. A ordem real por passo é aplicar −520 u/s imediatamente na decolagem e aplicar a gravidade nos passos aéreos seguintes, antes de deslocar. Sem contato e com partida em Y = 0, a altura no passo `n` é `520n/60 − 980n(n−1)/(2×60²)`. O máximo discreto é **142,31 u** no passo 32 (**0,533 s**, **4,45 tiles**). O retorno ao mesmo piso cruza entre os passos 64 e 65 (≈1,08 s). O modelo não inclui colisões laterais, margem do motor, terreno irregular ou interrupções.

| Cenário modelado | Alcance do eixo dos pés no mesmo nível | Observação |
|---|---:|---|
| Caminhando com direção mantida | ≈216 u (6,75 tiles) | 200 u/s em todo o voo. |
| Correndo com direção mantida | ≈216 u (6,75 tiles) | A corrida ajuda antes do impulso. Troca para 200 u/s na decolagem. |
| Partindo do repouso | 0 u sem direção. ≈216 u se houver direção em todos os passos do voo | Começar a mover após a decolagem reduz o alcance em ≈3,33 u por passo sem direção. |
| Corrida bloqueada, saldo ≥10 | ≈216 u a pé | A velocidade de voo é a mesma. |
| Saldo <10 | Sem impulso até recuperar saldo | Caminhada e queda de borda seguem disponíveis. |

Durante a preparação, reservar ≈34 u de deslocamento andando ou ≈67 u em corrida plena, além do espaço anterior à borda. O tempo de preparo é nominal e a transição depende da atualização da animação e do próximo passo físico. Para estimar um vão, reservar **pelo menos 19 u** do eixo à borda de decolagem e **19 u** da borda de chegada até o eixo no pouso, mais margem de execução. Em obstáculos sólidos elevados, programar o impulso antes de a frente da cápsula atingir a parede. Um teto ao longo de um salto livre no mesmo piso precisa de mais de 310,3 u sobre a decolagem para evitar tocar a cápsula em pé no ápice.

| Altura do topo acima da partida | Primeiro passo que libera essa altura | Último passo ainda acima, na descida | Distância horizontal na descida |
|---:|---:|---:|---:|
| 0 u | 0 | 64 | 213 u, ≈216 u até cruzar o nível |
| 32 u (1 tile) | 4, X ≈13 u | 60 | 200 u |
| 64 u (2) | 9, X = 30 u | 56 | 187 u |
| 96 u (3) | 14, X ≈47 u | 50 | 167 u |
| 128 u (4) | 23, X ≈77 u | 42 | 140 u |

A plataforma de teste ativa tem superfície física Y = −110 u e colisor de 192 × 20 u, em X = 205 a 397. O polígono desenhado mede 200 × 24 u e ultrapassa o apoio (topo visual em Y = −112). O piso de teste tem topo em Y = 0, com X entre −900 e 1500 e 80 u de espessura. O código e o modelo permitem analisar a subida para esse patamar, mas a aproximação lateral, a colisão por baixo e o sucesso de aterrissagem exigem verificação jogável. A travessia dos espinhos existentes por salto tem registro anterior de confirmação pelo usuário em [STATUS.md](STATUS.md). O registro histórico não estabelece uma medida de alcance.

## Dimensões propostas para o blockout

Medir vãos de borda a borda, altura de piso a piso e folgas pelo volume físico livre. A tabela de dificuldade assume chão plano de lançamento, direção contínua, plataforma de chegada com pelo menos 96 u de largura e trajetória desobstruída. Ao combinar altura e vão, usar o limite da mesma linha e preservar a distância de preparação.

| Classe | Desnível para cima | Vão máximo recomendado naquela classe | Aplicação |
|---|---:|---:|---|
| Fácil | 0–32 u (0–1 tile) | 64–96 u (2–3 tiles) | Introdução, destino visível e solo de recuperação. |
| Moderado | 32–64 u (1–2) | 96–128 u (3–4) | Percurso opcional. Usar o menor vão se a chegada for estreita. |
| Difícil | 64–96 u (2–3) | 96 u (3) com desnível de 96 u. Até 128–160 u (4–5) em vãos nivelados, após teste. | Desafio opcional, com aproximação ampla. Degraus de 96 u pedem decolagem mais cedo junto de paredes. |
| Limite técnico | 128–142 u (4–4,45) | ≈216 u entre eixos, no mesmo nível e sem contato. Um vão de 192 u (6 tiles) já excede o orçamento de pouso com 19 u de folga de cada lado. | Referência de cálculo. O envelope varia com a altura e o formato da chegada. |

| Uso | Dimensões iniciais | Aplicação |
|---|---:|---|
| Passagem em pé / corredor de trânsito | Altura ≥192 u (6 tiles). Corredor curto entre paredes ≥64 u (2) de largura livre | Em gargalo vertical, 64 u é o mínimo de blockout para a cápsula de 38 u. Aumentar se houver curva, aterrissagem ou atuação da câmera. |
| Túnel agachado e área de saída | Altura 128 u (4 tiles), comprimento inicial 96–160 u (3–5). Entrada e saída ≥96 u (3) planas com 192 u (6) de altura | Acionar o agachamento antes do vão. Conferir recorte visual na transição e a possibilidade de voltar. |
| Plataforma de jogador | ≥96 u (3 tiles), preferir 128–160 u (4–5) | Evitar chegada em tile isolado na rota inicial. |
| Obstáculo transponível | 32–64 u (1–2 tiles) de altura e 32–96 u (1–3) de largura para o primeiro lote | Usar a borda de saída no cálculo. Deixar pista plana para preparar e zona de pouso. |
| Fosso | 64–96 u (2–3 tiles) na introdução, 128 u (4) moderado e até 160 u (5) opcional no mesmo nível | Primeiro fosso deve ter fundo recuperável ou desvio; zona de morte depende de integração futura. |
| Pista livre de aproximação | 96–128 u (3–4 tiles) antes da borda. ≥96 u (3) após pouso | A pista acomoda a preparação e a correção do ponto de impulso. |
| Espinhos | Uma instância ≈123 × 33 u (3,85 × 1,03 tiles). Reservar ≥96 u (3 tiles) de piso plano entre a base visual e bordas ou plataformas próximas, e teto ≥320 u (10) na trajetória | Apresentar o conjunto inteiro antes da decisão, com passagem alternativa e sem inimigo na área imediata. |
| Espera de stamina e slot de checkpoint | 256 u de largura × 224 u de altura livre (8 × 7 tiles), spawn ≥128 u (4) de bordas ou perigos | Manter caixa de reaparecimento livre. Sem patrulha ou linha de ataque no slot; reservar pelo menos 320 u (10) de separação ao spawn de uma árvore, ou usar isolamento físico com saída legível. |

## Árvore humanoide e áreas de combate

- **Dimensões e contatos.** Silhueta em idle de ≈63 × 217 u. Corpo 48 × 212 u centrado em (0, −106). Hurtbox 50 × 204 u em (0, −102). Golpes escolhem entre duas animações de 8 quadros a 8 FPS, com impacto no quadro 005. O retângulo de impacto mede 88 × 48 u, centrado em (±65, −136), logo abrange 21 a 109 u à frente e Y de −160 a −112. Inicia a até 78 u na horizontal e com diferença vertical de até 36 u. Dano efetivo de 20 ou 25 HP e recuperação de 1 ou 1,5 s após o fim da animação. Consulta de linha na altura do soco bloqueia ataque através de corpos na máscara 1.
- **Patrulha e perseguição.** 40 e 55 u/s, raio de patrulha 120 u em relação ao nascimento (faixa nominal de 240 u), pausa de 1 s. Na cena inicia em X = 740 u, patrulha nominal X = 620–860 u. Detecção por área circular de 200 u em (0, −82), sobreposição da hurtbox e distância entre origens de até 200 u. A perseguição desconsidera alvos a mais de 260 u em X do ponto de nascimento e perde referência após 2 s sem detecção. Detecção por área pode alcançar o outro lado de uma parede. A verificação de obstrução está no golpe.
- **Paredes, bordas e plataformas.** Raios de chão em (±32, −6) até Y = +16 e de parede em Y = −26 até ±27 u. Além dos raios, `test_move` consulta a próxima passada do corpo. Na patrulha, borda/parede inverte a direção com pausa. Em perseguição, para diante da obstrução. O critério de abandono consulta a posição do alvo em relação ao nascimento, portanto o comportamento observado e o ponto de retorno devem ser conferidos em campo. Move-se por piso contínuo, ao nível e com altura suficiente. Colocá-la diretamente no piso da arena ou na plataforma designada. A IA carece de salto, corrida e caminho entre desníveis.
- **Dano e morte.** Knockback padrão de 72 u/s (40% de 180), desaceleração de 900 u/s² e trava na borda enquanto em `hurt` e apoiada, com 2 s de resistência a interrupção após a reação. Em morte zera o deslocamento horizontal, desativa detecção e dano, conserva apoio com círculo de 48 u de diâmetro centrado em (0, −24) e sai da camada corporal. O envelope da animação no sentido original vai de X ≈−66 a +83 u e Y ≈−221 a +1,2 u. O último quadro mede ≈149 × 41 u em alfa ≥128. Permanece por 3 s após terminar a morte.

| Espaço de combate | Recomendação de área livre | Critério |
|---|---:|---|
| Plataforma da árvore | ≥160 × 256 u (5 × 8 tiles), para encontro estacionário ou patrulha curta | Para o ciclo completo de patrulha, usar 320 × 256 u (10 × 8). São 240 u de curso com 40 u extras por ponta para o raio de chão e o corpo. |
| Árvore única | 640–896 × 384 u (20–28 × 12 tiles) | Piso contínuo. Reservar ≥160 u (5 tiles) de recuo e aproximação em ambos os lados da zona de troca de golpes. Considerar o alcance de 109 u, a frenagem do jogador e o envelope da morte. |
| Duas árvores | 960–1280 × 384–448 u (30–40 × 12–14 tiles) | Espaçar nascimentos ≥320 u para escalonar contato e evitar corredores de bloqueio. Testar sobreposição das zonas de perseguição. |
| Separação de perigo | ≥160 u (5 tiles) da borda visual dos espinhos até o fim da zona de combate ou curso previsto da árvore | Medir também com a perseguição ativa. A árvore pode caminhar sobre espinhos que ferem o jogador. |

## Estrutura preliminar da fase

**Proposta para o blockout** — 5248 × 960 u de área apresentável (164 × 30 células físicas, cerca de 4,1 × 1,33 vistas). A proposta anterior de 4160 × 960 u reservava apenas 512 u para o encerramento. Inserir ali a arena e o mirante comprimiria o combate, a saída e o respiro final. A proposta adiciona 1088 u de largura para dar espaço próprio ao santuário e ao mirante. A altura inicial de 960 u continua plausível para um percurso predominantemente horizontal, com desníveis e ramais curtos. Ajustar ambos os eixos após conferir a câmera, as rotas e o encontro especial.

Tomar X = 0 na borda esquerda e Y = 0 no piso de chegada como referência. As faixas agrupam momentos da progressão e podem compartilhar o mesmo enquadramento. Coordenadas, larguras e cotas abaixo são hipóteses para a primeira montagem.

| Faixa X em u | Largura e células | Momentos na ordem da rota | Implantação de partida |
|---|---:|---|---|
| 0–768 | 768 · 24 | 1. Chegada e portal destruído → 2. Clareira inicial segura | Nascimento proposto em (320, 0), vestígios em torno de X = 160, fora da faixa de circulação. Piso livre, espaço para ler HUD e ambiente, sem ameaça ou desnível obrigatório. |
| 768–1408 | 640 · 20 | 3. Introdução à movimentação → 4. Exploração da floresta | Caminhada e corrida em piso plano. Breve passagem opcional sob raiz com 128 u de altura e saída livre para levantar. Via principal a pé. |
| 1408–2176 | 768 · 24 | 5. Ruínas e vestígios ancestrais → 6. Plataformas e perigos contextuais | Enquadrar um marco megalítico antes da primeira armadilha. Candidato de espinhos em (1760, 0), em variante de rota com contorno a pé. Patamar opcional de 32 u, vãos de 64–96 u e pista de 96–128 u. Fundo recuperável. |
| 2176–3072 | 896 · 28 | 7. Primeiro encontro com a árvore humanoide | Nascimento candidato em (2624, 0), patrulha nominal X = 2504–2744. Reservar cerca de 768 × 384 u úteis em piso contínuo para aproximação, socos, reação, recuo e passagem após o combate. |
| 3072–3712 | 640 · 20 | 8. Passagens secretas → 9. Descanso | Ramal curto sob raízes ou acima de um desnível, com retorno ao caminho. Refúgio candidato perto de (3488, 0), espaço livre de 256 × 224 u e sem acesso da árvore. Reserva para checkpoint futuro. |
| 3712–4608 | 896 · 28 | 10. Santuário ancestral e encontro especial | Separar espaço de leitura do acesso e piso útil da arena. A largura é uma reserva baseada na arena de uma árvore; guardião, comportamento, dimensões finais e condição de encerramento dependem de definição. |
| 4608–5248 | 640 · 20 | 11. Mirante final e ligação futura | Travessia segura a partir da saída do santuário. Marco de observação candidato em X ≈ 4928. Cobrir a borda da câmera e reservar fechamento físico provisório onde a transição será conectada. |

### Câmera, segurança e retomada

- Para a caixa inicial `Rect2(0, −640, 5248, 960)`, o centro da câmera pode ir de X = 640 a 4608 e Y = −280 a −40. O snap no nascimento proposto (320, 0) coloca o centro em (640, −120). A vista inicial cobre X = 0–1280 e Y = −480–240. A vista final, com o centro no limite direito, cobre X = 3968–5248. Isolar o mirante da patrulha, da detecção e do alcance do futuro guardião, inclusive se parte do santuário ainda estiver visível.
- Conferir a caixa inicial com e sem clamp, no primeiro quadro e durante espera, respawn e primeiros passos. Considerar os limites reais da câmera, zona efetiva de ±240 u em X e ±160 u em Y, offset dos pés e envelopes visuais de todas as poses inimigas. Mesmo na ponta nominal de patrulha mais próxima, a árvore proposta está além da vista inicial. Verificar também a aproximação e perseguição, que dependem da posição do alvo e do caminho. Evitar detecção através de paredes na chegada e no refúgio com distância ou separação física suficiente.
- Dar ao jogador tempo de ver o inimigo e recuar antes da troca de golpes. Confirmar no blockout a margem de ≥160 u de recuo e de distância entre espinhos e zona de combate, usando a perseguição em ambas as direções. Para a leitura, manter visíveis a linha de apoio, o próximo pouso e a silhueta dos atores nas bordas e sob a área reservada ao HUD.
- Proteger o nascimento e a pausa após o combate com piso contínuo, sem colisões sobre o ponto de reaparecimento. O refúgio dá espaço para regeneração naturalmente. A recuperação de HP ou ativação de checkpoint depende de sistema futuro. Reservar saída caminhável e segura do santuário ao mirante, incluindo retorno em direção à arena conforme a regra futura de conclusão.

### Requisitos da próxima etapa

1. Registrar o retângulo de câmera, o caminho obrigatório e os retornos. Marcar posição de nascimento, vestígios do portal, limites físicos, ruínas, plataformas, espinhos, ramal, ponto de descanso, árvore, arena e mirante em unidades de mundo. Usar formas provisórias e medir a extensão visível nos extremos de subida e queda.
2. Conferir manualmente a passagem com as cápsulas em pé e agachada, a movimentação a 200/400/90 u/s, a preparação do salto a partir de caminhada ou corrida, o pouso e o retorno em direção inversa. Usar o envelope modelado de 142,3 u de subida e ≈216 u no mesmo nível como referência para folgas, com rota a pé para stamina vazia. Medir tetos, distância de preparação e largura dos apoios.
3. Posicionar a armadilha visível antes da decisão. Reservar piso para o knockback da armadilha (180 u/s horizontal e impulso de 220 u/s para cima, compensando a queda) e dos golpes comuns. Conferir a separação do combate, os raios da árvore, o envelope visual de morte, o alcance do jogador de 76 u e da árvore de 109 u e o retorno ao ponto de nascimento.
4. Usar percurso obrigatório compatível com o repertório existente. Esquiva, bloqueio, ataque aéreo, salto duplo, coyote time, jump buffer e descida obrigatória por plataforma one-way ficam fora do percurso. Confirmar travessia por baixo e apoio por cima antes de depender de one-way. Usar fossos recuperáveis ou barreiras enquanto a queda do jogador vivo carecer de recuperação.
5. Representar portal, santuário e saída regional por reservas espaciais. A cronologia do portal, guardião e condição de resolução, checkpoint e persistência, eventual zona de morte, itens e transição de mapas são dependências futuras. Revisar dimensões, ancoragens e segurança do mirante depois de definir esses sistemas.

## Blockout v1.0 implementado

A cena `res://maps/elyndor/elyndor_blockout_v01.tscn` mantém a cobertura de 5248 × 960 u, a grade de 32 u e o retângulo de câmera proposto. Os X candidatos do protagonista, do portal, da armadilha, da árvore, do descanso e do mirante foram mantidos. [BLOCKOUT_SPEC.md](BLOCKOUT_SPEC.md)

| Decisão de implantação | Medida efetiva e efeito no percurso |
|---|---|
| Piso contínuo com descidas | Três desníveis de 32 u em X = 1088, 1344 e 4672. O piso de chegada permanece em Y = 0, a arena e o santuário ficam em Y = 64 e a área final do mirante em Y = 96. O avanço por terra dispensa saltos. O retorno pelos degraus exige saltar. |
| Ruínas em dois níveis | Armadilha em (1760, −192), na varanda sólida de 512 u acessada por duas one-way. O percurso inferior passa com 224 u de folga sob a varanda. O vão introdutório de 96 u fica nas raízes opcionais da floresta, com chão de recuperação. |
| Primeiro encontro | Árvore em (2624, 64) e arena útil de 768 × 384 u. A patrulha e a perseguição usam os parâmetros da cena existente. |
| Segredo e descanso | O túnel de 128 u de altura e comprimento fica em galeria elevada com apoios laterais de 96 u. O percurso por baixo segue até o descanso, com reserva de 256 × 224 u para regeneração e checkpoint futuro. |
| Saída | Santuário aberto para travessia a pé. Mirante sem ameaças, com parede de encerramento e marcador para ligação futura. |

As dimensões da tabela são de implementação. A validação manual de travessia, escala, câmera, combate e segurança consta do [checklist do blockout](BLOCKOUT_SPEC.md#checklist-para-validação-manual).
