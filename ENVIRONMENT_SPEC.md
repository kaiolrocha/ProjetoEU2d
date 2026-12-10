# ENVIRONMENT_SPEC — Escala, composição e fundos

**Projeto** — ProjetoEU2d · **Versão** — 1.0 · 10/12/2026\
**Escopo** — Referência para o conceito externo e a futura Vertical Slice v0.1. O protótipo contém fundo plano, chão, uma plataforma sólida, três dummies, uma armadilha de espinhos e uma árvore humanoide. Consulte [TILESET_SPEC.md](TILESET_SPEC.md) para a grade e [LEVEL_DESIGN_SPEC.md](LEVEL_DESIGN_SPEC.md) para as folgas jogáveis.

## Escala vigente e medição dos recursos

Motor local Godot 4.7.2 stable oficial. O jogo usa 640 × 360 px lógicos, 16:9, janela inicial de 1280 × 720 px e mínima de 640 × 360 px. O stretch `canvas_items` com `keep` e escala fracionária renderiza à resolução útil da janela. Em 0,5× de zoom, uma vista mede 1280 × 720 u. Para arte ambiental em pixel art, 1 texel corresponde a 2 u e a 1 px lógico. Na janela inicial, o fator tela/lógico é 2. O renderizador configurado é Forward+ com D3D12 no Windows, teto de 60 FPS, VSync padrão e sem snapping global. O projeto usa Nearest por padrão. Protagonista, árvore, dummies e espinhos sobrescrevem para Linear. Os PNGs ativos amostrados importam sem perdas e sem mipmaps.

A caixa de silhueta foi medida nos PNGs com **alfa ≥128** e limites finais exclusivos. A tabela converte o primeiro quadro de cada pose de referência pela escala aplicada pelo nó visual e pelo zoom. As raízes dos personagens e da armadilha estão em escala unitária. O tamanho de cada canvas inclui transparência.

| Recurso | Arquivo ou quadro ativo e caixa ocupada em px | Transformação visual local | Silhueta no mundo (L × A) | Aparência lógica (L × A) |
|---|---|---|---:|---:|
| Protagonista em pé | 512 × 512, caixa (229, 128) a (292, 448) → 63 × 320 | `AnimatedSprite2D` centrado, origem nos pés, offset (0, −192) e escala 0,515 em execução. O preset legado da cena usa 0,24 e posição (0, −84). | 32,45 × 164,80 u | 16,22 × 82,40 px |
| Protagonista agachado | 512 × 512, primeiro `crouch_idle` tem 126 × 188 | Mesmo pivô (256, 448) e escala 0,515. | 64,89 × 96,82 u | 32,45 × 48,41 px |
| Árvore em idle | 1264 × 1264, caixa (502, 162) a (776, 1106) → 274 × 944 | Sprite centrado, offset (0, −474), escala 217/944. Nas outras sequências, calibra pela altura de referência da folha. | 62,99 × 217 u | 31,49 × 108,50 px |
| Dummy parado (3 instâncias) | 512 × 512, caixa (210, 129) a (302, 448) → 92 × 319 | Sprite sem centralização, offset (−256, −448), escala 0,515. | 47,38 × 164,29 u | 23,69 × 82,14 px |
| Espinhos | PNG 2172 × 724, região (526, 240, 1130, 304), silhueta 1121 × 298 | Sprite sem centralização, offset (−565, −301) na região, escala 0,11. | 123,31 × 32,78 u | 61,66 × 16,39 px |

A altura neutra ocupa ≈23% da área útil para o protagonista e ≈30% para a árvore. Na janela inicial, as silhuetas medem em tela aproximadamente o mesmo número de pixels físicos que medem em unidades de mundo. A densidade dos quadros ativos ilustrados varia com o recurso: ≈1,94 texel/u no protagonista e no dummy, 4,35 em idle da árvore e 9,09 nos espinhos. São referências de escala visual ao lado do cenário. A nova arte do cenário tem densidade de 0,5 texel/u.

### Folhas de origem e quadros

| Família | Tela da folha (px) | Célula de origem ou recorte | Quadro ativo (px) |
|---|---|---|---|
| Jogador idle | 1254 × 1254 | 627 × 627, 2 × 2 | 512 × 512 |
| Jogador walk, run, partida/frenagem, socos, começo/fim do salto e entrada/saída agachada | 1774 × 887 por folha | Grade de 443 × 443, 4 × 2, com sobras de 2 px à direita e 1 px abaixo | 512 × 512 |
| Jogador mortes direcionais | 1774 × 887 cada | Grade nominal 443 × 443 com ajustes entre poses segundo ANIM-016 | 512 × 512 |
| Jogador fases aéreas e caminhada agachada | 1760 × 880 | 440 × 440, 4 × 2 | 512 × 512 |
| Jogador hurt e idle agachado | 2172 × 724 | 543 × 724 por divisão nominal de quatro colunas, respeitando os limites de pose | 512 × 512 |
| Dummy idle / hurt | 1254 × 1254 / 2172 × 724 | Fonte de pose-base / hurt em quatro regiões de 543 × 724 | 512 × 512 |
| Árvore idle | 4096 × 1024 | Recortes irregulares em uma linha | 1264 × 1264 |
| Árvore walk / hurt | 2986 × 1280 por folha | Recortes irregulares em uma linha | 1576 × 1576 |
| Árvore ataque 1 / 2 | 2688 × 762 / 2688 × 750 | Recortes irregulares em uma linha | 936 × 936 |
| Árvore morte | 2986 × 1280 | Recortes irregulares em uma linha | 704 × 704 |

Os `SpriteFrames` do jogador ainda contêm recortes legados para ataque (362 × 724 de 2172 × 724), crouch (360 × 720 de 2160 × 720) e salto/queda (≈310,29 × 724 de 2172 × 724). Os estados atuais referenciam os PNGs normalizados. Para a árvore, o pivô de cada quadro é (50%, 87,5%) e a escala de cada grupo é 217 dividido pela altura de origem de referência (944, 1180, 700, 698, 1179 e 523 px, na ordem idle, walk, ataques 1 e 2, hurt e morte). Os recortes da árvore não usam células fixas de origem. [ANIMATION_SPEC.md](ANIMATION_SPEC.md) · [ANIMATION_ERRORS.md](ANIMATION_ERRORS.md)

### Colisores vigentes

| Entidade | Geometria em u e centro em relação aos pés ou à base |
|---|---|
| Jogador | Cápsula de apoio 38 × 168 em (0, −84) ou 38 × 106 em (0, −53). Hurtbox 38 × 164 em (0, −82) ou 38 × 106 em (0, −53). Hitbox 54 × 26 em (±49, −124), até 76 u à frente. |
| Árvore | Cápsula de apoio 48 × 212 em (0, −106). Hurtbox 50 × 204 em (0, −102). Hitbox 88 × 48 em (±65, −136), até 109 u à frente. |
| Dummy | Corpo retangular 44 × 152 em (0, −76) e hurtbox de torso 48 × 54 em (0, −115). Instâncias em (−450, 0), (1060, 0) e (1111, 1). |
| Espinhos | Sete polígonos de dano de 9,6 × 17 u cada. Centros X em −49,3 / −32,9 / −16,5 / −0,4 / 15,8 / 32 / 48,5, com Y = −24,1 u. Envelope total de X −54,1 a +53,3 e Y −32,6 a −15,6 u. Base de madeira decorativa. Cena instancia a armadilha em (−180, 0). |

## Câmera, HUD e composição de salas

Na cena principal, a câmera roda em física após o jogador, com offset de enquadramento de (0, −120) u em relação aos pés, sem look-ahead. A zona morta efetiva é **±240 u em X e ±160 u em Y**. Em px lógicos ela mede **240 × 160**, com X de 200 a 440 e Y de 100 a 260 para o ponto acompanhado. Se ele estiver centrado, os pés ficam em Y ≈240 px. A câmera persegue só o excedente de cada eixo, com amortecimento exponencial de 11 s⁻¹ em X e 12 s⁻¹ em Y. Ao ultrapassar a zona num salto ou queda, o centro passa a seguir suavemente. Da zona central, uma subida de 142 u cabe na meia-altura de 160 u. Durante a morte, X fica fixo e o seguimento vertical continua. `CombatHealth.respawned` chama `snap_to_target()`, que reposiciona imediatamente. A cena limita a vista em X de −900 a 1500 e Y de −640 a 320, com centro limitado a X de −260 a 860 e Y de −280 a −40. Se um eixo de novo mapa for menor que a vista, o script centraliza o eixo.

O HUD fica no `CanvasLayer` 10. Vida em (12, 12) com 112 × 16 px. Stamina em (12, 31) com 86 × 10 px. Manter livre de informação decisiva a caixa de união aproximada de X = 12 a 124 e Y = 12 a 41 px lógicos. A moldura segura do HUD tem 12 px nos quatro lados. Para obstáculos, inícios de saltos e sinais narrativos do cenário, usar inicialmente 24–32 px lógicos de respiro nas margens (48–64 u) sempre que a jogabilidade permitir. [UI_SPEC.md](UI_SPEC.md)

- **Salas e travessia.** Fornecer cobertura apresentável de pelo menos 1280 × 720 u por enquadramento. Para a primeira fase, usar 960 u de cobertura vertical, com folga acima dos patamares e abaixo do piso. Um salto deve mostrar borda de saída, espaço livre e destino antes da decolagem. Evitar que um corte do fundo ou do primeiro plano pareça um degrau real.
- **Combate e perigos.** Preferir arenas simples de 640–896 u de largura para uma árvore, revelando o oponente e a zona de recuo antes do contato. Expor espinhos e destino de salto com pelo menos 96 u livres na aproximação. Conferir aproximações pela esquerda e pela direita, incluindo a câmera presa aos limites. Manter os ataques, pés e trajetórias legíveis contra o fundo.
- **Composição.** Relacionar estruturas e passagens ao corpo em pé (168 u) e à árvore (212 u). Separar superfície jogável e fundo com contraste de valor, contorno e textura. Manter bordas físicas consistentes de um material para outro. Reduzir detalhe e contraste nas camadas distantes, especialmente atrás de protagonistas escuros ou sob o HUD.
- **Limites e saídas.** Cada mapa futuro define seu `level_bounds` global. Preencher até as extremidades da vista na entrada, saída, no ponto mais alto e nas quedas, com arte ou fechamento visual. Fazer o bloqueio jogável com geometria própria. Reservar área limpa para a chegada e para o reposicionamento de câmera em futuras ligações.

## Fundos contínuos e de sala

Valores iniciais para arte em pixel art. Escolher uma cor opaca na base e exportar cada camada restante em PNG RGBA com vazios transparentes. As medidas são por imagem ou faixa que se repete.

| Camada | Arquivo inicial (L × A em px) | Cobertura a 2 u/texel | `scroll_scale` inicial (X, Y) | Repetição e alfa |
|---|---:|---:|---|---|
| Céu ou fundo distante fixo | 640 × 360 | Uma vista lógica, em camada de tela | (0, 0) | Opaco, sem repetição. Se mover no mundo, usar o formato de 768 × 448 e prever cobertura. |
| Distante intermediária | 768 × 448 | 1536 × 896 u | (0,15, 0,10) | Horizontal contínua, vazios de céu transparentes. |
| Intermediária | 896 × 448 | 1792 × 896 u | (0,35, 0,20) | Horizontal contínua, massas separadas com alfa. |
| Próxima | 1024 × 480 | 2048 × 960 u | (0,65, 0,40) | Horizontal contínua ou painéis próprios por sala. |
| Primeiro plano decorativo | Faixa opcional de 1024 × 480, ou PNGs avulsos | Até 2048 × 960 u por faixa | (1,10, 0,90) | Preferir peças soltas, com transparência e silhueta baixa nas laterais. |

Usar `Parallax2D` por plano, com os `Sprite2D` de topo esquerdo ancorado em (0, 0), escala 2× nos sprites de mundo e período de `repeat_size.x` igual à largura renderizada em u (por exemplo, 1536 para 768 px). Para trechos horizontais, manter repetição vertical desligada (`repeat_size.y = 0`). Se houver exploração vertical contínua, usar painéis com costuras superior/inferior revisadas ou repetir verticalmente com período correspondente à altura renderizada. Validar o recorte e o período com o zoom e a origem reais, especialmente ao atravessar a emenda nos dois sentidos. [Godot 4.7 — Parallax2D](https://docs.godotengine.org/en/4.7/classes/class_parallax2d.html) · [Godot 4.7 — 2D Parallax](https://docs.godotengine.org/en/4.7/tutorials/2d/2d_parallax.html)

- **Faixas contínuas.** Bordas esquerda/direita casam em cor, alfa, altura do horizonte e detalhe. Conferir três cópias lado a lado. Usar 16–32 px de sobreposição entre módulos internos para esconder costuras quando houver composição manual. Achatar a composição de um período ao exportar e manter as bordas de repetição justapostas. Torna-se opcional variar a silhueta no meio do período para reduzir padrões óbvios.
- **Fundos de sala e região.** Usar painéis sem repetição com pontos de ancoragem definidos por sala. Com ΔX e ΔY sendo o curso total da câmera em u, dimensionar pelo menos `(1280 + |sX| × ΔX)/2` por `(720 + |sY| × ΔY)/2` texels, arredondando para cima e acrescentando margem de sangria. Exemplo inicial de sala: 768 × 448 para camadas lentas centradas, ampliando se o percurso exceder a cobertura. Transições entre painéis podem usar 32–64 px de sobreposição com composição de valor compatível.
- **Importação e cobertura.** Usar Nearest, PNG sem perdas e sem mipmaps para pixel art. Uma arte ilustrada aprovada pode usar Linear, fonte maior e revisão própria das bordas em movimento. Manter cobertura opaca em toda a vista, inclusive nos extremos da câmera. Verificar emendas em escala fracionária. [Godot 4.7 — Importing images](https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/importing_images.html)

## Vegetação, estruturas e decorações independentes

Exportar PNGs separados por objeto com alfa real, mantendo proporções e a densidade de 1 texel por 2 u. Registrar tamanho e ponto de ancoragem em pixels no manifesto de cada lote. Para objetos apoiados, usar centro da base como âncora, com a linha de contato anotada no canvas. Em objetos suspensos, marcar o ponto de fixação na parede ou teto. A sobreposição entre copas e ruínas é aceitável em camadas de fundo. No primeiro plano, abrir a silhueta nas regiões em que jogador, inimigos, tetos e obstáculos precisam ser lidos.

| Família | Faixa de arquivo proposta (L × A) | Ancoragem e uso |
|---|---|---|
| Árvores de cenário | 64–160 × 128–240 px | Centro da base do tronco. Copa pode ultrapassar a malha e sobrepor planos de fundo. |
| Arbustos e vegetação baixa | 16–64 × 12–48 px | Centro inferior, variações de forma e densidade. |
| Raízes e galhos | 32–128 × 16–72 px | Centro de contato ou encaixe lateral. Definir collider próprio quando forem apoio, teto ou parede. |
| Pedras e cogumelos | 8–48 × 8–48 px | Base, preferir grupos de alturas diferentes. |
| Ruínas, portais e arcos | 64–192 × 80–224 px | Base no eixo principal. Dimensionar o vão livre pelas cápsulas. Se atravessável a pé, abertura de pelo menos 96 × 192 u na proposta. |
| Elementos de primeiro plano | 48–160 × 64–192 px | Apoio de base ou suspensão, com oclusão limitada às margens e passagens ornamentais. |

Separar por `z_index`: fundos, decoração atrás do cenário, terreno, elementos interativos e atores, decoração à frente e HUD. Apoiadores sólidos compartilham camada física 1 e colisor alinhado à face relevante. Objetos interativos usam cena própria e área de interação futura. Decoração puramente visual permanece sem colisor. Variar silhueta e ritmo de repetição, conservando o material, a luz principal e o tipo de ancoragem aprovados. [TILESET_SPEC.md](TILESET_SPEC.md)

## Direção artística pendente de aprovação

Ponto de partida conceitual: floresta antiga, fantasia medieval sombria, terra, pedras, raízes, musgo, ruínas medievais, árvores antigas e arbustos. A atmosfera sugerida é misteriosa e melancólica. A árvore humanoide existente é referência de escala. Hollow Knight e Castlevania: Belmont's Curse entram como referências gerais de apresentação para um jogo 2D de ação e plataforma. A arte conceitual externa e a aprovação definem a identidade original da região.

| Campo | Definição futura |
|---|---|
| Bioma definitivo | Pendente |
| Nome da região | Pendente |
| Paleta de cores | Pendente |
| Iluminação | Pendente |
| Atmosfera | Pendente |
| Referência conceitual principal | Pendente |
| Identidade arquitetônica | Pendente |
| Materiais predominantes | Pendente |

## Resumo para produção gráfica externa

- **Render e escala.** Godot 4.7.2, 640 × 360 lógicos (16:9), zoom 0,5× e vista de 1280 × 720 u. Trate 1 texel ambiental como 2 u. Protagonista neutro ≈32 × 165 u (cápsula 38 × 168) e árvore ≈63 × 217 u (cápsula 48 × 212). O piso deve apoiar a silhueta no eixo dos pés. A escala do cenário equivale a cerca de 82 texels de altura para o jogador e 109 para a árvore.
- **Terreno.** Célula de 16 × 16 px, ou 32 × 32 u. Atlas de solo 160 × 120 px (8 × 6) e de plataformas 80 × 20 px (4 × 1). Margens externas de 2 px, separação de 4 px. Origem da célula em (2 + 20 × coluna, 2 + 20 × linha). Entregar 47 formas de terreno para faces e cantos e quatro peças de plataforma. A conexão usa os quatro lados e as diagonais somente quando ambos os lados adjacentes estão ocupados. Cada borda externa respeita a face física do quadrado. As plataformas one-way alinham o topo físico ao visual.
- **Saltos e arena.** A subida modelada é de 142,3 u e o alcance ideal no mesmo piso é de ≈216 u a pé ou correndo. Para uso inicial, desnível de 0 a 32 u, vão de 64–96 u e pouso ≥96 u. Espaço livre para uma árvore de 640–896 × 384 u ou 320–448 × 192 texels. A visão de referência comporta 40 × 22,5 tiles. Rotas iniciais a pé continuam disponíveis enquanto o salto estiver bloqueado por stamina.
- **Fundos e exportação.** Fundo fixo opaco de 640 × 360 px. Camadas móveis de 768 × 448 a 1024 × 480 px, repetíveis horizontalmente quando contínuas, com alfa e contornos que encaixam. PNG RGBA sem perdas, grade precisa, sem mipmaps, sem redução automática e filtro Nearest para a nova pixel art. Os sprites ilustrados existentes seguem em Linear. Paleta, materiais, iluminação e nome da região aguardam aprovação conceitual.
