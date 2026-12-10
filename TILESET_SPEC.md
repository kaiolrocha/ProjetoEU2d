# TILESET_SPEC — Terrenos e plataformas

**Projeto** — ProjetoEU2d\
**Versão** — 1.0 · levantamento de 10/12/2026\
**Motor local verificado** — Godot 4.7.2 stable oficial\
**Estado** — Especificação para produção futura. A grade, o formato e o inventário abaixo formam a referência técnica do primeiro lote. Materiais, paleta, variantes e peças especiais dependem da aprovação artística e do blockout.

## Escala e escolha da grade

A área lógica é de 640 × 360 px (16:9). Com zoom de 0,5×, a câmera mostra 1280 × 720 unidades de mundo (u). Para a nova arte de cenário em pixel art, **1 texel de arquivo = 2 u = 1 px lógico**. O stretch fracionário determina quantos pixels físicos cada pixel lógico ocupa. Na janela útil inicial (1280 × 720 px) são 2 px físicos por eixo para cada texel ambiental.

| Célula no PNG | Célula no mundo | Células por vista (L × A) | Avaliação |
|---|---:|---:|---|
| 8 × 8 px | 16 × 16 u | 80 × 45 | Boa precisão para detalhes e ajustes. Pouco espaço por peça para material, contorno e cantos internos. |
| **16 × 16 px** | **32 × 32 u** | **40 × 22,5** | Degraus e recuos de 32 u, boa leitura das bordas e malha reutilizável. |
| 24 × 24 px | 48 × 48 u | 26,7 × 15 | Dá mais espaço ao acabamento. Perde a subdivisão de 32 u nos saltos e passagens. |
| 32 × 32 px | 64 × 64 u | 20 × 11,25 | Útil para módulos de quatro células. Como base, restringe as alturas de salto a poucos degraus. |
| 48 × 48 px | 96 × 96 u | 13,3 × 7,5 | Útil para conjuntos arquitetônicos. Um degrau já vira desafio elevado. |
| 64 × 64 px | 128 × 128 u | 10 × 5,6 | Útil para maciços e cenografia. Um degrau fica perto do ápice máximo. |

O protagonista em pé mede 164,8 u de silhueta no primeiro quadro (5,15 tiles), com cápsula de 168 u de altura (5,25 tiles). A árvore mede 217 u (6,78 tiles) e tem cápsula de 212 u. O salto sobe até 142,3 u no modelo de passos de física (4,45 tiles). As células de 16 px deixam os patamares de 32 e 64 u disponíveis para o início da fase. Para quebrar a repetição visual, compor motivos maiores sobre várias células ou adicionar objetos independentes. [ENVIRONMENT_SPEC.md](ENVIRONMENT_SPEC.md) · [LEVEL_DESIGN_SPEC.md](LEVEL_DESIGN_SPEC.md)

## Especificação dos PNGs

| Propriedade | Valor para a entrega externa |
|---|---|
| Formato | PNG RGBA de 8 bits por canal em sRGB, sem grade, rótulos, fundo ou marca d’água desenhados. |
| Grade | 16 × 16 px por célula, X para a direita, Y para baixo. Linhas e colunas começam em zero. |
| Margem e espaçamento | 2 px em cada borda do arquivo e 4 px entre células, com alfa 0. Células reservadas transparentes. |
| Recorte da célula (c, l) | Origem superior esquerda (2 + 20c, 2 + 20l). Copiar 16 px em cada eixo. |
| Origem no mapa | Malha ortogonal, base do mapa na origem local escolhida para o nível. Centro do tile em (8, 8) no recorte, `texture_origin = (0, 0)`. Um piso apoiável começa na aresta superior da célula. |
| Atlas de terreno | **160 × 120 px**, 8 colunas × 6 linhas, 47 peças base e 1 célula reservada. |
| Atlas de plataformas | **80 × 20 px**, 4 colunas × 1 linha. Ordem esquerda, centro, direita, isolada. |
| Variações | Atlas separado na mesma malha ou capacidade ampliada mediante manifesto. Preservar máscara, linhas de encaixe, perfil de colisão e orientação da peça base. |

Cada célula de solo ocupa fisicamente o quadrado inteiro. O material principal deve chegar à borda de contato e ter continuidade nos lados indicados pela máscara. Reservar transparência dentro da célula para recortes visuais que mantenham a leitura de suporte. Vãos e reentrâncias que o jogador precisa perceber pertencem a células vazias ou a uma peça especial com geometria conferida. Uma faixa de raízes, musgo ou grama que ultrapasse a borda deve usar sobreposição decorativa com a mesma densidade. Evitar rotação ou espelhamento automático em arte com iluminação e estratos direcionais.

## Terreno sólido e inventário de máscaras

Usar um `Terrain Set` em **Match Corners and Sides**, com um terreno sólido por família de borda e vazio nas demais regiões. O centro é sempre solo. Musgo e mudanças de material sem alteração de contorno são sobreposições ou variações com a mesma máscara. Transições diretas entre dois terrenos pintáveis exigem inventário próprio e ficam para depois do primeiro lote. [Godot 4.7 — TileSet](https://docs.godotengine.org/en/4.7/classes/class_tileset.html)

```text
NW 128      N 1      NE 16
 W   8    CENTRO     E   2
SW  64      S 4      SE 32
```

Some o valor de cada vizinho ocupado. Um canto só recebe bit quando **a diagonal e os dois cardeais adjacentes** são solo. Exemplo de canto NW: requer W, N e a célula NW. Se W e N forem solo e NW estiver vazia, desenhar o canto côncavo. Na Godot, usar o ID do terreno nos peering bits ativos e vazio (`-1`) nos demais. Lados compartilhados usam solo com solo e vazio com vazio. Uma diagonal isolada sem os dois cardeais forma um contato de quina, sem ligação visual. As máscaras representam conexões visuais e permanecem independentes da geometria física. Na montagem por código, caso venha a ser necessário, `set_cells_terrain_connect` deve considerar o vazio para escolher contornos (`ignore_empty_terrains = false`). [Godot 4.7 — TileMapLayer](https://docs.godotengine.org/en/4.7/classes/class_tilemaplayer.html)

Cada número na coluna de máscaras representa uma peça. O índice no atlas avança na ordem escrita, da esquerda para a direita e de cima para baixo. As colunas e linhas resultam de `índice % 8` e `índice / 8` com divisão inteira. Por exemplo, a máscara central completa 255 usa índice 46, célula (6, 5), origem de recorte (122, 102). A célula (7, 5) permanece transparente.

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

Para as quatro peças de plataforma, montagem manual em linha é suficiente. Entregar uma faixa visual inicial de 4 texels de espessura (8 u) alinhada ao topo, com o restante transparente salvo acabamento que preserve a leitura. Aplicar retângulo one-way contínuo de largura total e espessura inicial de 4 texels, com canto superior do colisor no topo da célula. Atravessar a partir de baixo e pousar por cima são comportamentos a validar. A descida voluntária pela plataforma depende de funcionalidade futura. O conjunto inicial soma **51 peças base**, contando as quatro plataformas do atlas auxiliar.

## Montagem, importação e física

- Compartilhar um recurso `TileSet` por família reutilizável de mapa. Cada PNG vira um `TileSetAtlasSource`, com `texture_region_size = (16, 16)`, `margins = (2, 2)`, `separation = (4, 4)` e `use_texture_padding = true`. O padding do motor protege a amostragem do recorte, independentemente dos espaços transparentes do arquivo. Importar em Lossless, sem mipmaps e sem reduzir tamanho. Aplicar Nearest no `TileMapLayer` e manter a mesma escala para todas as camadas do terreno. Conferir emendas nas escalas fracionárias e com câmera em movimento. [Godot 4.7 — TileSetAtlasSource](https://docs.godotengine.org/en/4.7/classes/class_tilesetatlassource.html)
- Configuração inicial proposta: `TileSet.tile_size = (16, 16)` local e escala uniforme (2, 2) nos `TileMapLayer`. Usar origem alinhada à malha de 32 u. Validar encaixe, raios, one-way e margem efetiva com o motor instalado. Se a integração pedir escala unitária, exportar um derivado 2× por Nearest (célula 32 px, margem 4, separação 8) e usar `tile_size = (32, 32)`. A fonte de 16 px e os sprites do jogo permanecem na resolução original.
- Usar camadas de mapa separadas para terreno sólido, plataformas e decoração. Para cada tile sólido, colisor retangular local de (−8, −8) a (8, 8) em relação ao centro. Isso cobre piso, teto e paredes. Plataformas usam física one-way. Usar a camada física 1 no `TileSet`, máscara 0 para terreno passivo. No protótipo, a árvore usa raios de chão/parede e consulta corporal. Validar passagem pela face lateral do one-way e apoio nas emendas. Reservar polígonos especiais e rampas para requisitos aprovados. [Godot 4.7 — TileData](https://docs.godotengine.org/en/4.7/classes/class_tiledata.html)
- Manter Navigation Layers e Custom Data Layers vazias no primeiro lote. A IA da árvore usa chão e parede, sem navegação por malha. Adicionar metadados como material de passos somente quando houver um jogo ou ferramenta que os consuma.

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
