# ProjetoEU2d — Contexto para geração de animações

**Revisão documental 1.2 · 12/12/2026.** Contexto derivado para gerar e avaliar arte no ChatGPT ou Gemini. Envie este arquivo com `sprite_master.png` e `arte_conceitual.png`. Para um movimento específico, inclua apenas referências aprovadas diretamente relevantes e descreva no prompt o ID, a geometria, os apoios e cada pose solicitada.

**Produção pausada desde 12/12/2026.** Use o contexto para revisar arte existente e orientar correções pontuais quando uma animação bloquear outra frente. Na retomada, consultar o estado da família em `STATUS.md` e, para lotes grandes, a seção 15 de `ANIMATION_WORKFLOW.md` sobre o piloto híbrido 3D → 2D. O fluxo abaixo documenta o método quadro a quadro, disponível para animações pontuais, efeitos e criaturas.

**Fontes e precedência.** `ANIMATION_SPEC.md` rege o contrato de imagem. `ART_DIRECTION_SPEC.md` rege a direção artística geral. `ANIMATION_ERRORS.md` registra as regressões. `TERRAIN_TRAVERSAL_SPEC.md` rege mecânica e percursos. `TERRAIN_TRAVERSAL_CHECKLIST.md` rege as fichas, contagens e aprovações da arte. `ANIMATION_WORKFLOW.md` rege o processo. Em caso de divergência, vale a fonte oficial do assunto. Revise este resumo após alterar uma dessas fontes e confirme estado, escopo e unidades antes de copiar números. Se duas fontes oficiais divergirem, registre a diferença para decisão.

## A. Identidade

ProjetoEU2d é um metroidvania de ação 2D. O primeiro recorte jogável é Elyndor, com exploração, travessia, locomoção e combate. A região usa pintura digital estilizada, profundidade atmosférica, uma floresta fria e sombras de vegetação, com luz seletiva quente e materiais orgânicos e pétreos legíveis. O protagonista tem ilustração 2D semirrealista quadro a quadro. Use `arte_conceitual.png` para identidade e acabamento e `sprite_master.png` para proporções, escala, enquadramento e comparação de cor.

## B. Contrato visual

- Preserve o rosto, cabelo preto cacheado, olhos castanho-escuros, tom de pele, idade aparente e biotipo do mestre. Conserve a camiseta preta, calça cargo preta, tênis escuros e corrente prateada. Modele dobras de tecido pela articulação e mantenha o acabamento constante entre quadros.
- As três tatuagens pertencem ao braço direito anatômico: ampulheta parcialmente sob a manga, frasco de veneno junto ao cotovelo e rosa dos ventos no antebraço. Braço esquerdo sem tatuagens. Em sobreposições, oculte detalhes pelo volume real da pose.
- Referência cromática aproximada: cabelo `#1F1A1A`, pele `#CF9275`, camiseta `#262326`, calça `#232124`, tênis `#282626`, sola `#A79E9F`. Use a luz, o volume, o contorno e a textura das imagens oficiais. Preserve a linguagem ilustrada do protagonista.
- Use perfil estrito voltado à direita, câmera lateral fixa, iluminação e perspectiva constantes, com o corpo inteiro em cada quadro. Preserve escala anatômica. No mestre, a cabeça e o tronco medem cerca de 39 e 55 px em largura máxima. Braço superior, antebraço e mão têm cerca de 52/49/26 px e coxa/perna inferior 67/70 px.

## C. Contrato de imagem

- PNG RGBA final de 512 × 512 px por quadro. Altura neutra nominal de 320 px, do topo em Y = 128 até a linha do chão em Y = 448. Pivô comum (256, 448). Margem mínima de 8 px de alfa zero em todas as bordas. Margem neutra inferior de 64 px. Perspectiva, eixo e proporções iguais em todos os quadros, com flexão e extensão naturais.
- Priorize a sequência completa em uma geração se a resolução, o espaço e a qualidade visual permitirem. Prefira folhas de 4 a 8 quadros. Use 9 a 12 ou mais quando a continuidade anatômica e biomecânica justificar. Use folhas menores ou quadros avulsos para correções pontuais, poses complexas ou problemas de qualidade. A quantidade por folha é flexível.
- Use células iguais e independentes em ordem esquerda–direita, cima–baixo. Avalie a folha pela qualidade visual, consistência anatômica, resolução individual, margens, transparência e ausência de contaminação. Nenhum membro, fragmento ou sombra pode cruzar uma célula.
- Fundo com transparência real. Sem cenário, degrau, linha de grade, letras, numeração ou efeitos externos incorporados. Use guias geométricas apenas durante a conferência.
- Preserve a origem e separe os PNGs finais. Use escala proporcional única por folha e translação referenciada ao pivô. Preserve as diferenças de altura provenientes da pose. Evite recentralizar silhuetas, forçar altura igual ou alinhar toda sola automaticamente em Y = 448.
- Recorte e revise no tamanho final em fundos claro e escuro. Confira alfa, contorno, margens e integridade da silhueta. Identifique os quadros em ordem com `nome_da_animacao_001.png`, `nome_da_animacao_002.png` e assim por diante.

## D. Biomecânica e continuidade

Registre esquerda e direita anatômicas, membro próximo e distante, líder e sustentação. Trace a preparação, o primeiro contato, a transferência, a liberação e a recuperação. Uma sola ou palma carregada permanece no mesmo ponto do terreno até a troca de apoio. O braço livre equilibra e o apoio manual só aparece na técnica que o exige. Antecipe a mudança de piso pelo olhar, tronco, flexão e extensão das articulações. Mantenha entrada e saída compatíveis com a fase da passada, a postura e a animação seguinte.

O motor move a cápsula. Desenhe os membros em relação ao pivô físico de cada pose, preservando a trajetória de solas e palmas no terreno. Não some deslocamento global ao sprite. Valide a saída ligada à ação real e confira as duas direções em jogo. O espelhamento muda a aparência dos detalhes assimétricos e requer atenção ao lado anatômico.

## E. Prevenção de erros conhecidos

| Registros | Verificação antes de aprovar |
|---|---|
| ANIM-001, ANIM-003, ANIM-011 | Fixar os apoios no repouso e usar a mesma escala anatômica e pivô entre folhas, especialmente nas transições de corrida. |
| ANIM-002, ANIM-007, ANIM-016 a ANIM-019, ANIM-021 | Checar grade real, silhuetas completas, áreas de alfa e nenhum resíduo de vizinhos. Revisar acabamento do contorno e manter quadros independentes. |
| ANIM-004, ANIM-012 | Preparar salto antes de decolar. Fazer a flexão de aterrissagem coincidir com o contato, com continuidade da queda ao pouso. |
| ANIM-005, ANIM-006, ANIM-013 | Planejar entrada, repouso, deslocamento e saída do agachamento. Casar alturas, escala, apoios e postura entre as folhas. |
| ANIM-008, ANIM-009, ANIM-010 | Preservar alternância de braços em golpes e pernas na passada e conferir a alternância também nas suspensões de corrida. |
| ANIM-014, ANIM-015 | Tatuagens apenas no lado anatômico correto. Conservar a guarda de saída do jab como entrada do cross e conferir oclusões. |
| ANIM-020 | Identificar a perna atacante e a de sustentação em cada quadro. Conservar lateralidade mesmo com roupa escura e membros sobrepostos. |
| ANIM-022 | Fixar a sola posterior no piso inferior até o contato superior e a transferência. Rever o encaixe das duas solas nos quadros de maior elevação. |

## F. Terrain Traversal

### Classificação e gabaritos de produção

| Movimento | Uso vigente ou gabarito de arte | Percurso a pé de referência | Arte |
|---|---|---|---|
| Locomoção ajustada | Até 4 u nos dois sentidos | Acompanhar o apoio | Ciclo vigente |
| `step_up_low` | >4–12 u · produzir em 8 u (15,53 px) | 50 u em 0,257 s a 8 u | 6 em teste |
| `step_up_mid` | >12–24 u · produzir em 24 u (46,60 px) | 50 u em 0,310 s a 24 u | 8 em teste |
| `step_up_32` | >24–32 u · produzir em 32 u (62,14 px) | 50 u em 0,337 s a 32 u | 10 em teste |
| `high_step_up` | >32–42 u · gabarito 42 u (81,55 px) | 50 u em 0,371 s a 42 u | 6 quadros, em teste |
| `tall_step_up` | >42–65 u · gabarito 56 u (108,74 px) · validar 63–65 u | 50 u, 0,492 s no ensaio de 65 u | 12 quadros, em teste |
| `micro_step_down` | >4–16 u · gabarito 16 u · conferir 8 u | 42,61 u a 8 u e 45,81 u a 16 u | 4, aprovada em jogo |
| `step_down` | >16–32 u · gabarito 32 u | 52,21 u em 0,285 s a 32 u | 6, aprovada em jogo |
| `high_step_down` | >32–42 u · gabarito 42 u | 53,41 u em 0,318 s a 42 u | 8 quadros, em teste |
| `tall_step_down` | >42–65 u · gabarito 56 u · validar 63–65 u | 53,41 u em 0,496 s a 65 u, com pausa de 0,10 s no topo | 12 quadros, em teste |
| `assisted_climb` | >65–96 u · gabarito 96 u (186,41 px) · comando de salto junto à face | 62 u em 0,830 s a 96 u, incluindo 0,12 s de preparo | Poses com mãos propostas |

As divisões high/tall são fichas de arte para a mesma família de degraus altos no motor. A descida a 63/64 u é contínua. Acima de 65 u, ou sem destino alcançável, o motor espera 0,10 s sobre o apoio antes da queda convencional se a direção for mantida. A 42 u, é possível parar na aproximação ao soltar a direção. A escalada é assistida pela cápsula. A futura pose de mãos deve ancorar palmas e soltar após transferência ao joelho ou ao pé superior. As animações de Ledge Grab e as novas reações de aterrissagem continuam em planejamento.

### Geometria e trajetórias de pose

As cápsulas medem 38 × 168 u em pé e 38 × 106 u agachado. Use 200 u/s a pé, 400 u/s na corrida e 90 u/s agachado como referências. X cresce na direção do deslocamento, Y cresce para baixo. A quina fica em X = 0. A superfície inicial fica em Y = 0. A escala de produção e reprodução dos PNGs normalizados de travessia é 0,515 u/px. Para um contato (Xc, Yc) e pivô físico (Xp, Yp), use `x = 256 + (Xc − Xp)/0,515` e `y = 448 + (Yc − Yp)/0,515`.

A margem de 8 px deixa 56 px úteis abaixo do pivô, cerca de 28,84 u. Nas subidas altas, associe o duplo apoio a uma fase em que ambas as solas cabem inteiras. Registre incompatibilidade se a trajetória impedir o contato dentro do canvas. Preserve o pivô, a silhueta e a escala. Evite usar as coordenadas de Y do ensaio de 65 u como gabarito de 56 u. As diferenças de nível de 63, 64 e 65 u valem 122,33, 124,27 e 126,21 px, respectivamente.

Os pontos abaixo são relativos ao piso de partida nas condições dos perfis.

| Caso a pé | Pivô (X, Y) em ordem | Duração prevista da rota |
|---|---|---:|
| Subir 32 u | (−38, 0) → (−19,45, 0) → (−19,45, −24,02) → (−9,50, −32,45) → (+12, −32,08) | 0,337 s |
| Descer 32 u | (−19, 0) → (−0,54, 0) → (+10,51, 0) → (+19,51, +5,70) → (+33,21, +31,92) | 0,285 s |
| Subir 42 u | (−38, 0) → (−19,45, 0) → (−19,45, −34,02) → (−9,50, −42,45) → (+12, −42,08) | 0,371 s |
| Descer 42 u | Mesma aproximação inicial de 32 u; termina em (+34,41, +41,92) | 0,318 s |
| Subir 65 u | (−38, 0) → (−19,45, 0) → (−19,45, −57,02) → (−9,50, −65,45) → (+12, −65,08) | 0,492 s |
| Descer 65 u | (−19, 0) → pausa em (−0,54, 0) → (+10,51, 0) → (+19,51, +5,70) → (+34,41, +64,92) | 0,496 s |
| Escalar 96 u | (−38, 0) → preparo em (−19,45, 0) → (−19,45, −88,02) → (−9,50, −96,45) → (+24, −96,08) | 0,830 s |

### Ordem proposta das poses das subidas em teste

- **`step_up_low`** · 001 aproximação, 002 flexão curta, 003 elevação do líder, 004 contato no topo, 005 transferência e liberação posterior, 006 saída.

- **`step_up_mid`** · 001 aproximação, 002 flexão, 003 elevação do líder, 004 passagem pela quina, 005 contato no topo, 006 transferência, 007 avanço do posterior, 008 saída.

- **`step_up_32`** · 001 aproximação, 002 flexão com o posterior apoiado, 003 elevação inicial do líder, 004 líder passa pela quina, 005 preparação da sola para o topo, 006 contato, 007 transferência, 008 liberação posterior, 009 avanço da segunda perna, 010 saída.

#### Quatro poses-chave de `tall_step_up` v1.0

Gabarito de 56 u, piso inferior Y = 0, topo Y = −56 u, quina X = 0. A separação das solas na pose de duplo apoio é de 108,74 px. Use a esquerda anatômica como líder e a direita como sustentação inicial neste lote. Mãos livres para equilíbrio. Caminhada a 200 u/s, avanço de 50 u (X −38 → +12), sem loop. A referência de 0,492 s pertence à rota de 65 u. A produção tem quatro poses-chave e o número de quadros finais continua em aberto.

1. **001 · Preparação apoiada.** Pé direito plantado e joelho direito fletido. A perna esquerda começa a subir. Inclinar moderadamente o tronco, com cabeça para a direção da passada e braços livres.
2. **002 · Contato superior.** A sola esquerda vence a quina e assenta no topo. Flexionar quadril e joelho esquerdos, com o direito ainda sustentando no piso inferior. Validar os 108,74 px entre os apoios sem alongar as pernas.
3. **003 · Transferência e liberação.** Manter a sola esquerda ancorada e iniciar extensão do joelho esquerdo. Quadril e tronco acompanham a elevação física. A direita solta depois da troca de carga e prepara a recuperação.
4. **004 · Saída.** A esquerda carrega no topo. A direita vence a quina e avança. Tronco, quadril e braços retomam a dinâmica de `walk` v2.0, em passada contínua.

Depois de aprovar as poses, usar os eventos de aproximação, preparo, elevação inicial e pronunciada do líder, passagem pela quina, preparação da sola, contato, transferência, extensão, liberação, recuperação e saída. A sequência dessas ocorrências serve para planejar os intermediários. Gerar primeiro `tall_step_up_keymaster.png` como grade 2 × 2 em ordem de leitura, preferencialmente 2048 × 2048 px, com células de 1024 px e normalização posterior. Referências diretas: `walk` v2.0 e as variantes inferiores quando aprovadas. Validar 56, 63, 64 e 65 u nas duas direções, com atenção especial à margem e ao ANIM-022.

O pé inferior só cabe até 28,84 u abaixo do pivô com a margem de 8 px. Localize o duplo apoio num momento compatível no percurso, mantenha a sola posterior até a transferência e registre incompatibilidades se os tempos físicos impedirem a pose.

### Continuidade em outras geometrias

- Em degraus sem apoio das mãos, prepare sobre a sola posterior, passe a quina com o líder, assente o líder, transfira a carga e libere a posterior. Nas descidas, a posterior sustenta no topo enquanto a líder procura o nível inferior e amortece o contato.
- O tampo estreito mede 10 × 32 u. Use faces X = 0 e X = +10, topo Y = −32 e chão Y = 0. O pivô avança 81,58 u na amostra de X −38,33 → +1,35 → +43,25. Confirme que a região carregada da sola cabe no tampo. Mãos livres.
- Agachado, a assistência cobre até 24 u. Perfis de referência a 24 u: 50 u / 0,628 s subindo e 49,01 u / 0,559 s descendo. Mantenha tronco e braços contidos sob teto. O pulo agachado de 245 u/s alcançou 32,72 u de ápice e 49,52 u de avanço em 33 passos de física a 60 Hz no plano a 90 u/s. Compare impulso, pose aérea recolhida e absorção no plano e no vão de 28 u.
- Nas escadas, alterne o líder e as cotas sem reiniciar a passada. Pisos de 50 u na amostra. Elevações regulares 0/16/32/48/32/16/0 u e irregulares 0/8/40/96/63/31/0 u. Rampas contínuas acompanham o apoio e a inclinação.
- Na borda, estabilize a última sola no lado seguro, represente a espera e solte em direção à fase aérea. A 65 u, o perfil a pé percorre 18,46 u até a pausa. No ensaio de saída de 96 u, X −18,33 → −0,50 na pausa → +2,60 na soltura → +92,60 ao encontrar o piso. Para uma pose de pouso, alinhe solas no primeiro contato e depois absorva e recupere conforme a intensidade e a saída pedida.

### Famílias de transposição em estudo (TR-021)

O conceito das três famílias está aprovado. `step_over` transfere o peso direto para o piso de saída com apoio posterior no piso até o contato dianteiro. `narrow_step_over` carrega uma sola sobre o tampo antes de transferir peso ao piso de saída. `running_hurdle` usa impulso de corrida e voo curto com primeiro contato após a face posterior. Mãos livres nas três. Os contratos, variantes, gabaritos e quadros aguardam aprovação. O tampo de 10 u de largura × 32 u de altura acima é uma referência da física vigente para a segunda família.

Nas candidatas, conferir a elevação sobre as duas faces, o alcance da sola e a recuperação posterior separadamente. No duplo apoio, projetar cada sola a partir do pivô físico daquele marco. A 32 u de elevação, uma sola que ainda esteja no piso inicial ultrapassa a margem inferior útil de 28,84 u. As poses de produção só devem ser solicitadas após aprovação dos marcos, da lateralidade e do gabarito de cada variante. [Estudo e fichas](TERRAIN_TRAVERSAL_SPEC.md#estudo-tr-021--famílias-de-transposição-de-obstáculos)

## G. Fluxo artístico

1. Leia o prompt individual e confira referências anexadas, gabarito, apoios, lado anatômico, entrada e saída.
2. Gere só as poses-chave solicitadas. Confira identidade, silhueta e contatos frente ao mestre e ao gabarito.
3. Após a aprovação dessas poses, produza os intermediários seguindo a diretriz de folhas da seção C. Preserve identidade dos membros, fase e continuidade. Use a duração física como referência para distribuir eventos.
4. Normalize em PNGs sequenciais e confira cada quadro e uma prévia animada. Apresente as imagens para avaliação e indique qualquer pose cuja geometria ou apoio ainda dependa de conferência no jogo.
