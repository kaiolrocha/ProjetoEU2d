# TILESET_SPEC — Terrenos e plataformas

**Projeto** — ProjetoEU2d\
**Versão** — 1.1 · consolidação de 10/12/2026\
**Motor local verificado** — Godot 4.7.2 stable oficial\
**Estado** — Proposta para produção futura da Floresta de Elyndor: Raízes Esquecidas. A direção artística está aprovada. A densidade, a filtragem e os encaixes da família inicial dependem de validação visual no Godot.

## Grade física e densidades candidatas

A grade ortogonal mede **32 × 32 u** em todos os casos. No zoom de 0,5×, cada célula ocupa 16 × 16 px lógicos e a vista de 1280 × 720 u contém 40 × 22,5 células. Com o stretch fracionário em `canvas_items`, o fator de apresentação **F** é a largura da área útil dividida por 640 (ou a altura dividida por 360). O tamanho físico do texel por eixo é **16 × F / N**, para uma célula gráfica de lado **N**. A janela inicial usa F = 2. Compare também 1080p (F = 3), 1440p (F = 4), 4K (F = 6) e uma escala fracionária real. [Projeção vigente](DISPLAY_SPEC.md) · [Godot 4.7 — múltiplas resoluções](https://docs.godotengine.org/en/4.7/tutorials/rendering/multiple_resolutions.html)

| Célula gráfica | Densidade e escala de nó | Px físicos/texel por eixo em 640×360 / 1280×720 / 1080p / 1440p / 4K | Estética e amostragem esperadas |
|---:|---|---|---|
| 16 × 16 px | 0,5 texel/u · 2× | 1 / 2 / 3 / 4 / 6 | Preserva recortes deliberadamente pixelados. Nearest dá nitidez na resolução lógica, com blocos marcados em fullscreen e maior contraste de acabamento com o protagonista e a árvore ilustrados em Linear. Linear suaviza as bordas, com provável perda de definição. Escala fracionária e deslocamentos subpixel podem alternar a largura aparente dos texels. |
| **32 × 32 px** | **1 texel/u · 1×** | **0,5 / 1 / 1,5 / 2 / 3** | Mais espaço para fraturas, estratos e musgo, com correspondência nominal de 1:1 na janela inicial. Linear é o candidato principal para casar bordas com os sprites. Nearest preserva textura pixelada em escala inteira alinhada e pode cintilar em redução ou movimento. Em 640 × 360, limitar detalhes finos, que podem oscilar até com Linear. |
| 64 × 64 px | 2 texels/u · 0,5× | 0,25 / 0,5 / 0,75 / 1 / 1,5 | Aproxima a densidade do protagonista (≈1,94 texel/u) e dá mais margem a detalhes pictóricos. O ganho é mais visível em 1440p e 4K. Na janela inicial e em 1080p há minificação. Nearest descarta amostras de modo perceptível. Linear ajuda nas bordas, mas detalhes muito finos ainda podem cintilar durante o seguimento. Comparar com uma redução pré-filtrada se necessário. |
| 128 × 128 px | 4 texels/u · 0,25× | 0,125 / 0,25 / 0,375 / 0,5 / 0,75 | Aproxima a densidade da árvore em idle (≈4,35 texels/u) e permite um original detalhado ou uma peça singular. Mesmo em 4K há minificação. Nearest tende a produzir aliasing. Linear sozinho não resolve a forte redução. O custo excede o ganho esperado no terreno repetível. Considerar 128 px apenas em estudos de fonte ou se um recurso independente justificar essa densidade. |

| Célula | Continuidade, geração e esforço de produção | Montagem no Godot e desempenho esperado |
|---:|---|---|
| 16 | Poucos pixels para transições e cantos côncavos. Encaixes mais baratos de revisar, porém a grade e o alfa exigem composição manual caso o gerador não os respeite. | Atlas menor e menor tráfego de textura. Exige escala 2× para encaixar na grade física ou derivado ampliado. |
| 32 | Espaço para texturas contínuas e contornos legíveis com esforço moderado. Gerar material ou módulos maiores, finalizar bordas e montar a grade com recorte preciso. | Escala unitária reduz conversões de colisão e coordenadas. Memória 4× a de 16 px. |
| 64 | Mais liberdade para texturas orgânicas e mais borda para revisar. Feições reconhecíveis revelam repetição e exigem variantes ou motivos que atravessem células. Gerador fornece matéria-prima. A malha final exige composição. | Escala 0,5× e validação dos colisores. Memória 16× a de 16 px e maior pressão sobre o cache, com o mesmo número de células. |
| 128 | A produção manual de 47 encaixes detalhados fica mais onerosa. Síntese de uma folha grande não garante células coerentes. Aproveitar textura de fonte ou partes independentes quando o detalhe sobreviver na tela. | Escala 0,25×, memória 64× a de 16 px e custo maior de carga e processamento de atlas. Sem benefício esperado de cobertura ou redução de chamadas de desenho. |

**Recomendação preliminar.** Usar **32 px por célula com Linear** como primeiro candidato para solo e plataformas. Comparar a mesma composição e as mesmas máscaras em 16, 32 e 64 px, com Nearest e Linear. Revisar imagem parada, deslocamento lento nos dois eixos, corrida, emendas, leitura de plataforma e silhuetas existentes na janela mínima, inicial e fullscreen com escala inteira e fracionária. Julgar pelo detalhe que permanece legível em movimento. Se 64 px trouxer ganho visível sem cintilação relevante, comparar custo, emendas e comportamento físico antes de decidir. Reservar densidades de 0,5–0,75 texel/u para massas distantes e 1–2 para vegetação próxima, ruínas singulares e outras peças independentes. As densidades por plano estão no [ENVIRONMENT_SPEC.md](ENVIRONMENT_SPEC.md).

## Especificação dos PNGs e atlas candidatos

PNG RGBA de 8 bits por canal, sRGB, com transparência real e sem guias, rótulos ou fundo desenhados. Adotar margem externa **M = N/8** e separação entre regiões **S = N/4**, com alfa zero, inclusive na célula reservada. A origem superior esquerda do recorte (coluna c, linha l, ambas a partir de zero) é **(M + (N + S)c, M + (N + S)l)**. Copiar N × N texels com limites finais exclusivos. Para k regiões em um eixo, a dimensão é **2M + kN + (k − 1)S**. O centro gráfico é (N/2, N/2) no recorte.

| N | Margem / separação | Passo | Solo 8 × 6 | Plataformas 4 × 1 | RGBA8 bruto dos dois atlas |
|---:|---:|---:|---:|---:|---:|
| 16 | 2 / 4 px | 20 px | 160 × 120 px | 80 × 20 px | 81,25 KiB |
| **32** | **4 / 8 px** | **40 px** | **320 × 240 px** | **160 × 40 px** | **325 KiB** |
| 64 | 8 / 16 px | 80 px | 640 × 480 px | 320 × 80 px | ≈1,27 MiB |
| 128 | 16 / 32 px | 160 px | 1280 × 960 px | 640 × 160 px | ≈5,08 MiB |

Valores calculados por largura × altura × 4 bytes, incluindo vazios. O arquivo PNG comprimido, a textura interna com padding, cópias e sobrecarga da GPU têm custos distintos. A quantidade de células desenhadas, a cobertura, o custo de sobreposição alfa e os materiais também influenciam o desempenho. Medir no primeiro lote ao avaliar uma densidade maior.

A primeira família usa terra escura com estratos, rocha natural e raízes pequenas. Pedra ancestral e musgo podem variar cor e textura mantendo a interface da mesma máscara. Coordenar altura do estrato, luz, valor, alfa e desenho nas faces compartilhadas. Conferir fileiras e cantos côncavos, incluindo combinações de variantes. Aproveitar superfícies longas ou texturas de origem para compor motivos contínuos em várias células e reduzir repetição. Se o gerador falhar na grade, compor uma folha a partir de peças e materiais avulsos, conferir as dimensões reais e preservar os originais.

O material de um tile sólido chega à face de contato. Traços que ultrapassam o apoio, como folhas, musgo e raízes, ficam em sobreposições independentes sem colisão. Usar a mesma densidade nas sobreposições que precisem encaixar na borda. Peças autônomas podem ter densidade própria. Variantes de encaixe usam a mesma malha e perfil físico, em atlas separado ou com posição anotada em manifesto. Evitar rotações e espelhamentos automáticos quando a luz ou os estratos têm direção.

## Terreno sólido e inventário de máscaras

Usar um `Terrain Set` em **Match Corners and Sides**, com um terreno sólido por família de borda e vazio nas demais regiões. O centro é sempre solo. Musgo e mudanças de material sem alteração de contorno são sobreposições ou variações com a mesma máscara. Transições diretas entre dois terrenos pintáveis exigem inventário próprio e ficam para depois do primeiro lote. [Godot 4.7 — TileSet](https://docs.godotengine.org/en/4.7/classes/class_tileset.html)

```text
NW 128      N 1      NE 16
 W   8    CENTRO     E   2
SW  64      S 4      SE 32
```

Some o valor de cada vizinho ocupado. Um canto só recebe bit quando **a diagonal e os dois cardeais adjacentes** são solo. Exemplo de canto NW: requer W, N e a célula NW. Se W e N forem solo e NW estiver vazia, desenhar o canto côncavo. Na Godot, usar o ID do terreno nos peering bits ativos e vazio (`-1`) nos demais. Lados compartilhados usam solo com solo e vazio com vazio. Uma diagonal isolada sem os dois cardeais forma um contato de quina, sem ligação visual. As máscaras representam conexões visuais e permanecem independentes da geometria física. Na montagem por código, caso venha a ser necessário, `set_cells_terrain_connect` deve considerar o vazio para escolher contornos (`ignore_empty_terrains = false`). [Godot 4.7 — TileMapLayer](https://docs.godotengine.org/en/4.7/classes/class_tilemaplayer.html)

Cada número na coluna de máscaras representa uma peça. O índice no atlas avança na ordem escrita, da esquerda para a direita e de cima para baixo. As colunas e linhas resultam de `índice % 8` e `índice / 8` com divisão inteira. Por exemplo, a máscara central completa 255 usa índice 46, célula (6, 5), origem de recorte (244, 204) no candidato de 32 px ou (122, 102) na referência de 16 px. A célula (7, 5) permanece transparente.

| Índices | Lados com solo | Máscaras em ordem | Função do grupo e vizinhança | Colisão |
|---|---|---|---|---|
| 0 | ∅ | 0 | Bloco isolado com quatro bordas expostas. | Quadrado |
| 1 | N | 1 | Ponta inferior vertical, ligada acima. | Quadrado |
| 2 | E | 2 | Extremidade esquerda de faixa de uma célula de altura. | Quadrado |
| 3–4 | N E | 3, 19 | Canto externo inferior esquerdo. NE aberto/fechado conforme bit. | Quadrado |
| 5 | S | 4 | Topo isolado sobre coluna, ligado abaixo. | Quadrado |
| 6 | N S | 5 | Coluna estreita com paredes livres em ambos os lados. | Quadrado |
| 7–8 | E S | 6, 38 | Canto externo superior esquerdo, ligado à direita e abaixo. | Quadrado |
| 9–12 | N E S | 7, 23, 39, 55 | Parede esquerda com estados dos dois cantos junto ao interior. | Quadrado |
| 13 | W | 8 | Extremidade direita de faixa de uma célula de altura. | Quadrado |
| 14–15 | N W | 9, 137 | Canto externo inferior direito, ligado acima e à esquerda. | Quadrado |
| 16 | E W | 10 | Centro de faixa sólida fina, bordas de cima e de baixo expostas. | Quadrado |
| 17–20 | N E W | 11, 27, 139, 155 | Borda inferior central. NE e NW podem formar reentrâncias. | Quadrado |
| 21–22 | S W | 12, 76 | Canto externo superior direito, ligado abaixo e à esquerda. | Quadrado |
| 23–26 | N S W | 13, 77, 141, 205 | Parede direita com estados dos dois cantos junto ao interior. | Quadrado |
| 27–30 | E S W | 14, 46, 78, 110 | Superfície central com SE e SW abertos ou fechados. | Quadrado |
| 31–46 | N E S W | 15, 31, 47, 63, 79, 95, 111, 127, 143, 159, 175, 191, 207, 223, 239, 255 | Quatro interiores diagonais independentes. 255 é preenchimento totalmente cercado. | Quadrado |

São **47 peças de terreno** porque cada configuração válida das quatro faces e dos cantos condicionais ocupa uma célula. A faixa sólida fina, as superfícies e as bordas já estão no conjunto. Variações de superfície, parede e preenchimento, preenchimento profundo e decorações de junção são opcionais. Quando a diferença for estritamente visual, o preenchimento profundo pode usar variante de 255, sem mudar a física. Aplicar a mesma interface de borda em toda a família para permitir a reutilização.

| Plataforma atravessável | Máscara E/W | Vizinhos compatíveis | Colisão |
|---|---:|---|---|
| Esquerda | 2 | Centro ou direita a leste | One-way, topo |
| Centro | 10 | Esquerda ou centro a oeste, centro ou direita a leste | One-way, topo |
| Direita | 8 | Esquerda ou centro a oeste | One-way, topo |
| Isolada | 0 | Extremidades livres | One-way, topo |

Para as quatro peças de plataforma, montagem manual em linha é suficiente. Propor faixa visual de 8 u de espessura, equivalente a N/4 texels (4, 8, 16, 32), alinhada ao topo, com o restante transparente salvo acabamento que preserve a leitura. Aplicar retângulo one-way de largura total e 8 u de espessura com o topo no nível da aresta superior. Solo e plataforma compartilham a malha e o datum de apoio. Em junção de peças, conferir continuidade visual, ausência de sobreposição física indevida e comportamento lateral. Atravessar a partir de baixo e pousar por cima são comportamentos a validar. A descida voluntária pela plataforma depende de funcionalidade futura. O conjunto inicial soma **51 peças base**, contando as quatro plataformas do atlas auxiliar.

## Montagem, importação e física

- Compartilhar um `TileSet` por família de mapa e por densidade usada na malha. Por candidato, configurar `TileSet.tile_size = (N, N)`, origem na malha de 32 u e escala uniforme **32/N** nos `TileMapLayer`. No candidato preferido de 32 px a escala é unitária. Em camadas com escalas diferentes, conferir coincidência das origens e coordenadas globais. Para usar escala unitária com fonte de 16 px, testar um derivado 2× por Nearest (32 px, margem 4, separação 8).
- Cada PNG vira um `TileSetAtlasSource` com `texture_region_size = (N, N)`, `margins = (M, M)`, `separation = (S, S)`, `texture_origin = (0, 0)` nos tiles e `use_texture_padding = true`. O padding acrescenta bordas na textura interna do motor. Importar em Lossless, sem redução e sem mipmaps no ensaio inicial. Se houver minificação problemática, revisar a frequência dos detalhes ou ensaiar pré-filtragem ou mipmaps com atenção às bordas do atlas. [Godot 4.7 — TileSetAtlasSource](https://docs.godotengine.org/en/4.7/classes/class_tilesetatlassource.html)
- Separar solo, plataformas e decoração em camadas. O colisor sólido vai de (−N/2, −N/2) a (N/2, N/2) em coordenadas locais do tile. O da plataforma ocupa a mesma largura e vai de −N/2 a −N/2 + N/4 no eixo Y, com one-way. Usar camada física 1 e máscara 0 para solo passivo, preservando o perfil de 32 u no mundo. Conferir apoio, margem one-way em escala, bordas, testes do jogador e os raios de chão e parede da árvore. [Godot 4.7 — TileData](https://docs.godotengine.org/en/4.7/classes/class_tiledata.html)
- Manter Navigation Layers e Custom Data Layers vazias no primeiro lote. A árvore atual consulta chão e paredes por raios e pelo movimento do corpo.

| Uso | Camada / máscara | Integração |
|---|---|---|
| Protagonista e árvore vivos | 1 / 1 | Ambos consultam corpos da camada 1. Após a morte, o cadáver deixa de bloquear por sua camada; conserva apoio pela máscara. |
| Terreno e plataforma atuais | 1 / 1 por padrão | São `StaticBody2D`. A plataforma do protótipo é sólida. |
| Dummy | 1 / 0 | Corpo estático. |
| Hurtboxes de jogador, árvore e dummy | 2 (`Hurtbox`) / 0 | Áreas passivas que recebem dano. |
| Hitboxes, detecção da árvore e espinhos | 0 / 2 | Filtram o receptor por código. Os espinhos só ferem o jogador. |
| Raios de chão/parede da árvore | máscara 1, corpos | A linha de golpe também usa a máscara corporal. |
| Limites do mapa, estruturas sólidas, plataformas novas | 1 / 0, proposto | Usar geometria física alinhada ao desenho. Limites de câmera cuidam do enquadramento. |
| Decoração | sem colisor | Sem área física. |
| Interação, portais ou checkpoint futuro | camada 3 candidata | Reservar apenas quando houver mecanismo. Um sensor 0/1 deverá identificar o jogador entre corpos da camada 1. |
| Zona de morte futura | camada 4 candidata | `Area2D` distinta, identifica jogador e aciona o fluxo de morte. O limiar atual só recupera o personagem já morto. |

## Diretórios e nomes propostos

Os recursos ativos atuais usam `res://sprites/player/`, `res://sprites/tree-enemy/`, `res://sprites/dummy/`, `res://sprites/traps/` e `res://ui/`. As cenas existentes ficam na raiz do projeto Godot. `novos-movimentos/` guarda fontes de animação e `olds/` é arquivo local. Adotar para o cenário, quando houver arquivos aprovados:

```text
projeto-eu2d/
  sprites/environment/<bioma>/tilesets/atlas_<bioma>_terrain.png
  sprites/environment/<bioma>/tilesets/atlas_<bioma>_platform.png
  sprites/environment/<bioma>/vegetation/<bioma>_tree_001.png
  sprites/environment/<bioma>/decor/<bioma>_rock_001.png
  sprites/environment/<bioma>/structures/<bioma>_arch_001.png
  sprites/environment/<bioma>/backgrounds/<regiao>_bg_01_far.png
  resources/tilesets/tileset_<bioma>.tres
  maps/<regiao>/map_<regiao>_01.tscn
  maps/<regiao>/parallax_<regiao>.tscn
arte-conceitual/cenarios/<bioma>/<regiao>_concept_v01.png
```

IDs de bioma e região em minúsculas, ASCII e `snake_case`. Numerar camadas da distante à próxima e variações com três dígitos. Os lotes entregues podem ter sufixo `_v01` ou `_v02`; registrar a versão aprovada no manifesto e no Git. Usar um caminho estável para cada recurso ativo e evitar cópias de atlas dentro das pastas de mapas. Guardar artes conceituais e arquivos de trabalho fora de `res://`.
