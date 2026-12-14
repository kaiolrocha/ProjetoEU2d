# Floresta de Elyndor · Família A v1.0

14/12/2026 · Lote 03 · Godot 4.7.2 · **Família A aprovada pelo usuário. Família B autorizada, ainda não iniciada.**

[Abrir laboratório com F6](../../projeto-eu2d/tests/family_a/FamilyA.tscn) · [Mapa reutilizável](../../projeto-eu2d/terrain/family_a/SurfaceMap.tscn) · [Rastreador](../environment_tracker.html) · [Catálogo](../../projeto-eu2d/terrain/family_a/catalog.gd)

![Ambientação com os recursos do blockout](evidencias/ambiente_linear.png)

## Aprovação em jogo

O usuário aprovou A001 individual, repetição e junta própria, a sequência A002 → A007 → A003, a travessia e o contato das solas. O filtro padrão da biblioteca e do laboratório passa a **Linear sem mipmaps**. M permite comparar com o filtro anterior. Os arquivos importados conservam a cadeia de mipmaps para essa comparação.

A ressalva sobre o contato do fundo motivou um ajuste só no modo 7. Compensamos as margens transparentes do arco, estela, samambaia e flores em 7, 5, 12 e 6 u respectivamente. O teste confere cobertura na altura do solo. [Comparar com a montagem anterior](evidencias/ambiente.png). A faixa lisa inferior de 13 u continua provisória. A revisão do conjunto não atribui aprovação individual às demais juntas.

## Lote e preservação

A única mudança publicada entre 82a68a6 e o início desta entrega foi 69efa74, a [montagem experimental da A001](../a001/v21/README.md). A fonte [A001 v02](../a001/v02/elyndor_a001_surface_4x4_v02.png) já estava versionada e aprovada como pintura. As [sete outras matrizes](fontes/) são cópias integrais dos PNGs locais em `arte-conceitual/cenarios/ancient_forest`, nomeados com ID, hífen e nome abaixo. Adotamos v01 para catalogar essa primeira entrega sem versão no nome. O inventário separa aprovação visual do conjunto de parecer artístico individual.

[Diagnóstico completo](diagnostico.csv) com nomes recebidos, SHA-256, limites exclusivos, contagens de alfa, RGB médio das extremidades e base e correções por perfil. Cada matriz é PNG RGBA8 2048 × 2048, proporção 1:1. A tabela usa Y inicial com alfa ≥128, Y da primeira linha com todos os valores 255 e quantidade de pixels de alfa parcial a partir do apoio. Em todas, X ocupa [0,2048) e a base chega a 2048.

| ID | Pintura | Início | Opaca | Opacos % | Resíduos | Alfa mínimo sob apoio |
|---|---|---:|---:|---:|---:|---:|
| A001 | Piso contínuo neutro | 108 | 207 | 90,4006 | 128 | 254 |
| A002 | Rocha em lentes | 163 | 207 | 90,4037 | 420 | 253 |
| A003 | Terra escura dominante | 164 | 209 | 90,4190 | 242 | 252 |
| A004 | Musgo descontínuo | 164 | 211 | 90,4283 | 288 | 253 |
| A005 | Raiz incorporada | 164 | 216 | 90,4208 | 435 | 253 |
| A006 | Relevo miúdo | 164 | 222 | 90,4167 | 555 | 244 |
| A007 | Rocha para terra | 144 | 207 | 90,4144 | 307 | 253 |
| A008 | Terra para musgo | 135 | 204 | 90,5394 | 447 | 253 |

A004, A006, A007 e A008 têm vestígios de alfa até Y=0. Mantivemos a margem original. A crista de terra compactada passa sob o véu vegetal próximo de 208 px nas oito peças. A raiz alta de A001, a vegetação de A007/A008 e o musgo pendente não definem a superfície física. A006 ficaria 0,875 u mais alta se fosse ancorada pela primeira linha opaca. O ensaio conserva o alinhamento da faixa mineral e das solas com **Y=208 px em cada ficha**, com contato aprovado.

## Contrato e decisões

A grade permanece em 32 u. Cada módulo reserva 4 × 4 células, ou 128 × 128 u. Origem visual esquerda normalizada (0, 0,1015625), escala uniforme 128/largura, margem superior de 13 u e massa pintada até +115 u. Derivados quadrados de 256, 512 e 1024 px usam apoios 26, 52 e 104 px e escalas 0,5, 0,25 e 0,125. Na matriz a escala é 0,0625. A variante de 128 px permanece histórica.

[Preparação](build.py) diretamente da fonte com Lanczos em RGBa pré-multiplicado e retorno a RGBA. Só nos derivados o núcleo recebe alfa 255 após a filtragem, preservando a margem. Importação lossless, mipmaps completos, sem limite de tamanho, repetição, correção automática de bordas ou conversão de cor adicional. A faixa [111,128) u usa [fechamento provisório](../../projeto-eu2d/terrain/family_a/provisional.gd) #342c1f atrás de cada pintura com 4 u de sobreposição. O rodapé liso fica visível por 13 u. O cálculo aceita a interseção com o interior autorizado. Para B001–B010, substituir a cor por janelas de material em escala de mundo, recortadas por trecho. Esta versão aceita apenas caixas inteiras, sem faces recortadas dentro da caixa.

A [montagem](../../projeto-eu2d/terrain/family_a/surface_map.gd) desenha retângulos ancorados em Node2D, com uma textura compartilhada por ID no perfil ativo. Usa recursos nativos para posições e catálogo gerado para as fichas. Não há dependência dos scripts de laboratório no mapa. A ocupação explícita evita a ambiguidade de regiões de atlas em TileMapLayer observada no [teste de edição](../README.md). A colisão usa um StaticBody2D com retângulo por trecho contíguo na mesma cota. O complemento visual não cria forma física. Decoração e guias ficam separadas.

**Empacotamento.** Um atlas 4 × 2 a 512 ocuparia 2048 × 1024 antes de extrusão, os mesmos 2.097.152 texels dos oito arquivos. Com 4 px extras por lado seriam 2080 × 1040 e cerca de 3,15% mais texels, além do risco de mistura nos níveis menores. Poderia reduzir trocas de textura, mas carregaria a folha inteira mesmo para uma peça. Mantivemos PNGs independentes. Não houve benchmark de atlas. Em exportações seletivas incluir a pasta de perfis, pois os caminhos são dinâmicos.

## Edição manual

1. Na Godot, instancie `res://terrain/family_a/SurfaceMap.tscn` em uma cena de trabalho. Mantenha escala unitária, rotação zero e posição múltipla de 32. Use um mapa comum para as superfícies que devem compartilhar ocupação.
2. Expanda **Pieces** no Inspetor. Abra o recurso inicial e escolha **Id**. **Cell** recebe coordenadas inteiras da célula superior esquerda. Para continuar, adicione elementos e crie um **novo ElyndorSurface** em cada posição. Evite compartilhar o mesmo recurso entre posições.
3. Exemplo de sequência com células (0,0), (4,0), (8,0), (12,0), (16,0) e IDs A002, A007, A003, A008, A004. O rótulo mostra a orientação. Consulte o catálogo para a entrada e saída de material. Não espelhe.
4. Troque o ID para substituir, altere Cell para mover ou remova a entrada para apagar. A primeira posição válida prevalece. Entradas sobrepostas são ignoradas com aviso no nó. Mapas independentes não se fiscalizam entre si. Confira **Editor Grid**, alterne **Profile** e salve a cena. A colisão é montada ao executar.

## Laboratório

Abra [FamilyA.tscn](../../projeto-eu2d/tests/family_a/FamilyA.tscn) com F6 no checkout completo. A inspeção da fonte depende dos PNGs externos ao projeto Godot.

| Tecla | Função |
|---|---|
| 1 | [Individual](evidencias/painel.png). O alterna matriz original sem fechamento e derivado |
| 2 | Quatro repetições de A001 a A006 |
| 3 | 64 pares ordenados, incluindo os limites direcionais |
| 4 | [Rocha → terra](evidencias/transicao0.png), [terra → musgo](evidencias/transicao1.png) e [cadeia completa](evidencias/transicao2.png) |
| 5 | [Faixa de 2048 u](evidencias/misto.png) |
| 6 / 7 | Travessia livre / montagem com fundos, arco, estela, samambaia e flores do blockout |
| PgUp / PgDn ou [ / ] | Anterior / próximo item do modo |
| Q / E, M | Perfil anterior / próximo, Linear com ou sem uso de mipmaps |
| Z, setas | 0,275 → 0,5 → 1 → 2 → 4×, deslocamento nos modos 1–5 |
| G, C, V | Grade, colisores, caixa e origem com apoio dourado e margem violeta |
| F, B | Fechamento, fundos azul, creme, magenta, preto e branco para inspecionar transparência |
| H, R, F11 | Painel, retorno ao início, tela cheia em janela independente |
| A/D, Shift, Espaço, S | Movimento, corrida, salto e agachamento nos modos jogáveis |

A sequência mista usa os sufixos **01 06 02 07 03 08 04 01 05 03 01 02 06 01 04 03**. A001 separa motivos orgânicos. As diagonais de pedra ainda se repetem. Na composição, o fundo frio separa a silhueta da massa escura, mas a base suspensa e a diferença de acabamento entre folhagem do blockout e piso são provisórias. Avaliar a coerência com O Despertar antes de qualquer adoção.

## Conectividade oeste → leste

[64 recortes renderizados](evidencias/interfaces.png) · [Medições por par](juntas.csv) · [Matriz CSV](matriz.csv). Linha à esquerda, coluna à direita. T indica compatibilidade técnica pendente de revisão visual, R indica ressalva, O indica orientação não recomendada. Reservam-se N para não avaliada, A para aprovada e I para incompatível. Nenhuma recebeu aprovação automática.

| ↓ / → | 01 | 02 | 03 | 04 | 05 | 06 | 07 | 08 |
|---|---|---|---|---|---|---|---|---|
| 01 | A | R | R | T | T | T | O | O |
| 02 | T | T | T | T | T | T | A | O |
| 03 | T | R | T | T | T | T | O | T |
| 04 | R | R | R | T | T | T | O | O |
| 05 | R | R | R | T | T | T | O | O |
| 06 | R | R | R | T | R | T | O | O |
| 07 | O | O | A | O | O | O | O | O |
| 08 | O | O | O | R | O | O | O | O |

3 A, 23 T, 14 R, 24 O. Todas as combinações têm apoio comum e cobertura técnica. O restringe os encaixes das transições aos materiais previstos. A triagem compara a coluna de contato, as bandas internas de 2 u, luz média RGB, os primeiros 16 u e últimos 8 u. R sinaliza diferença absoluta média RGB acima de 15/255, base acima de 18/255 ou diferença de cobertura vegetal acima de 2 u. Esta última estima área verde-amarela nos 20 u superiores dividida pela largura, com G>B+12 e G≥R−8. Pode incluir terra e sombra. Os limiares são experimentais.

As diferenças médias RGB de 02→07, 07→03, 03→08 e 08→04 foram 9,75, 9,53, 11,29 e 9,70. A última junta apresenta 10,85 contra 8,12 u de cobertura estimada. A mudança de material é discreta pelo compartilhamento de motivos minerais. Conferir a progressão na cadeia e a interrupção de musgo em 08→04. Não observei ruptura dominante de raiz nos recortes. A raiz central da A005 e as diagonais minerais exigem revisão em sequência. O teste contra magenta não avalia naturalidade, halos sutis ou coerência de luz.

## Custo e renderização do ensaio original com mipmaps

Estes números antecedem a escolha de Linear sem mipmaps. Medidas na Intel UHD Graphics, D3D12 Forward+, sem limite de FPS e sem VSync, faixa mista, painel oculto. Um carregamento síncrono com montagem por troca de perfil e tela, cache de disco não controlado. Dez quadros de aquecimento e 60 por amostra. A câmera avança 2 u por quadro no ensaio móvel. A coluna de tempo mostra repouso / movimento no zoom 0,275. [48 medições de quadro e FPS](evidencias/render.csv) com índices de zoom 0–3 para 0,275 / 0,5 / 1 / 2 e pan 0 ou 1. O tempo de montagem se repete nas linhas do mesmo perfil e tela.

| px | MiB base + mips por textura | MiB oito com mips | Montagem ms 720p / 1080p | 720p ms | Tela cheia 1080p ms |
|---|---|---:|---|---|---|
| 256 | 0,25 + 0,083 | 2,67 | 51,6 / 126,6 | 3,22 / 2,63 | 4,79 / 4,20 |
| 512 | 1 + 0,333 | 10,67 | 137,8 / 149,5 | 2,07 / 2,12 | 4,54 / 4,25 |
| 1024 | 4 + 1,333 | 42,67 | 427,0 / 483,9 | 2,41 / 2,14 | 4,84 / 4,86 |

Estimativas RGBA8 com cadeia completa (+33,3%), sem multiplicar por instância. Uma matriz decodificada exige 16 MiB antes dos mips. Buffers de conversão, captura e coexistência de perfis na troca são temporários. Pico de RAM e VRAM real não foram medidos. No padrão a 0,275, 482/472 FPS em janela e 220/235 em tela cheia são taxas do ensaio curto. Não permitem inferir ganhos nem prever o jogo completo. Evitar carregar 1024 durante travessia.

[Movimento](evidencias/movimento.csv) compara três fases 0, ½ e 1 px na junta central. Erro médio do quadro intermediário contra a média dos extremos de 1,03–1,06 níveis RGB a 0,275×. A 2× o perfil 256 suaviza a textura, com diferença horizontal média 2,92 contra 6,81 em 512. Manter 512 provisório e reavaliar em câmera real. Nenhum vazamento com R−G≥160 nos 64 pares a 512/1× ou nas 36 fases de janela, descontando os dois primeiros pixels de tela do apoio. A verificação de alfa dos 24 derivados cobre também a primeira linha.

## Verificações e revisão

[Repouso](evidencias/idle.png) · [Caminhada](evidencias/andar.png) · [Corrida](evidencias/correr.png) · [Salto](evidencias/salto.png) · [Agachamento](evidencias/agachar.png) · [Saída headless](execucao.txt).

A posição chegou a X=1557,331 com Y=−0,074774, sem perda de apoio no trecho medido. Foram observados início e parada de corrida, inversão, subida, ápice, queda, pouso e caminhada agachada. O quadro de corrida capturado está em suspensão. O contato das solas foi aprovado na revisão do usuário. As cenas oficiais continuam preservadas.

Na raiz, com Godot no PATH, Python, NumPy 2.3.5 e Pillow 13.0.0. O modo de conferência compara também os bytes dos PNGs. Outras versões do codificador podem gerar diferenças. Omitir `--check` somente para reconstruir derivados, fichas e diagnósticos.

~~~powershell
python terreno/familia_a/build.py --check
godot --headless --path projeto-eu2d --import
godot --headless --path projeto-eu2d --fixed-fps 60 --script res://tests/family_a/verify.gd
godot --headless --path projeto-eu2d --fixed-fps 60 --script res://tests/terrain_traversal_test.gd
godot --path projeto-eu2d --resolution 1280x720 --disable-vsync --script res://tests/family_a/render.gd
python terreno/familia_a/metrics.py
godot --path projeto-eu2d --resolution 1280x720 --script res://tests/family_a/render.gd -- --ambiente
python terreno/rastreador.py --public
~~~

A opção `--ambiente` captura apenas o modo 7 com o filtro atual. Sem essa opção, o ensaio mantém o filtro histórico com mipmaps. O renderizador grava em %TEMP%/elyndor_family_a e alterna para tela cheia. As suítes complementares usam o mesmo comando headless com os scripts em [tests](../../projeto-eu2d/tests/). Step-Up, melee e Root Centipede (180 + 107 verificações) passaram. Terrain Traversal passou em 1.382 verificações. Bark Stalker apresentou três falhas no workspace em corrida e armadilha. O teste passou em 69efa74 limpo, reproduziu as três falhas com a troca isolada pelo TestLevel local e passou na cópia limpa com a biblioteca. A cena local já deslocava SpikeTrap de (−180,0) para (140,−3) antes desta entrega. Preservada fora do commit.
