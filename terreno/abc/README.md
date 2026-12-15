# O Despertar · terreno ABC e Elyndor v02

**Experimento jogável em Godot 4.7.2 · 14/12/2026.** A aprovação visual da fase e das juntas permanece aberta. A versão anterior e a cena inicial do projeto não foram modificadas nesta entrega.

## Jogar e inspecionar

Abra [project.godot](../../projeto-eu2d/project.godot), aguarde a importação e use F6 na cena desejada. A montagem acontece em execução.

- [Elyndor v02](../../projeto-eu2d/maps/elyndor/elyndor_blockout_v02.tscn) usa os comandos existentes. Siga à direita, salte nos desníveis maiores e use chutes contra os alvos baixos. F3 mostra volumes estruturais em verde e caixas de pintura em âmbar. Para comparar resoluções, selecione a raiz e altere Density antes de F6.
- [TerrainABC](../../projeto-eu2d/tests/abc/TerrainABC.tscn) abre com seguimento. F alterna seguimento, P muda 4 → 8 → 2 px/u, + e − mudam a aproximação e F3 alterna guias. Os números fixam a câmera. A pista contínua tem 16.384 u. As vitrines elevadas são amostras de inspeção.
- [Família A](../../projeto-eu2d/tests/family_a/FamilyA.tscn) mantém os sete modos originais e as 64 juntas ordenadas.

| Tecla | Captura | Tecla | Captura |
|---|---|---|---|
| 0 | [Conjunto](lab0.jpg) | 1 | [A](lab1.jpg) |
| 2 | [B](lab2.jpg) | 3 | [C](lab3.jpg) |
| 4 | [AB](lab4.jpg) | 5 | [BC com 4×4 e 8×8](lab5.jpg) |
| 6 | [ABC e quinas](lab6.jpg) | 7 | [Parede e colisão](lab7.jpg) |
| 8 | [Carga](lab8.jpg) | P | [Econômico](perfil2.jpg) · [Padrão](perfil4.jpg) · [HD](perfil8.jpg) |

## Percurso

[Antes, v01 local](v01.jpg) · [Chegada](inicio.jpg) · [Primeiro encontro](encontro.jpg) · [Combate em aproximação](combate.jpg) · [Maciço](maciço.jpg) · [Raízes](raizes.jpg) · [Mirante](mirante.jpg)

A extensão passou de 5.248 para 9.472 u com 74 superfícies em 14 patamares. A partir de X=320 há 9.152 u até a face final. Há espaço para recuar e descansar entre territórios. A rota é linear, sem ramal secreto, chefe, checkpoint novo ou gatilho de conclusão. As massas frias ao fundo são cenário. As quinas retas de A sobre C são provisórias até E. Nenhuma passagem exige rampa ou escalada.

| Faixa X em u | Uso |
|---|---|
| 0–1024 | Clareira segura, árvore com brilho residual e estela. O portal já desapareceu. A sequência narrativa permanece reservada. |
| 1024–2048 | Ruínas, degraus e primeira descida. |
| 2048–3456 | Bark Stalker em (2816,64), espaço para observar a patrulha. |
| 3456–4736 | Subida em três saltos de 96 u até a arcada em Y=−224 e descida. |
| 4736–8704 | Lacraia em (5376,−64), Aranha de Musgo em (6784,32) e árvore humanoide em (8064,−64). |
| 8704–9472 | Última subida, arco, estela e limite de expansão. |

As quatro cenas em enemies possuem animação, IA, colisão, dano e morte. A aranha usa o comportamento terrestre existente. Conceitos adicionais do bestiário não possuem outras cenas de inimigo nesse diretório. Player, Health, Stamina, HUD, golpes e follow_camera são os existentes. Zoom 0,275, zona morta (240,160), limites (−256,−1088,9984,1856). Camadas forest_far e forest_near em paralaxe, raízes, pilares, arcos, estelas e vegetação do blockout visual, com gradientes locais de luz e profundidade. Silhuetas de árvores recortadas, repetição mineral e separação dos fundos merecem revisão no zoom de jogo.

## Lotes 04 e 05

[Inventário](../inventario.csv) · [32 fichas, matrizes, SHA-256 e derivações](fontes.json) · [Diagnóstico](silhuetas.jpg) · [Alfa](alfa.csv)

Os oito A existentes permanecem intactos. Os doze B são JPEG RGB 2048², inclusive extensões compostas. B001 Terra e B002 Terra têm entradas próprias, abreviadas B001T e B002T no atlas local. O A005 encontrado junto aos B não substitui a matriz oficial. Os doze C vêm de oito PNG RGBA individuais 2048² e duas pranchas PNG RGBA. Produção individual de C001–006, dupla 007/008, individual 009, dupla 010/011 e individual 012. C002 v03, as duplas v02 e C012 v02 correspondem às correções e ao refinamento indicados. O usuário confirmou a renomeação da segunda dupla. Não há versões anteriores das outras correções nessa pasta.

As duas duplas medem 2816 × 1408. A coluna 1407 pertence ao lado interno esquerdo opaco e a 1408 ao exterior transparente da próxima peça no limiar 128. O recorte sem reamostragem preserva 1408² por célula, comprovado por igualdade de pixels. [C007](elyndor_c007_wall_4x4_v02.png) · [C008](elyndor_c008_wall_4x4_v02.png) · [C010](elyndor_c010_wall_8x8_v02.png) · [C011](elyndor_c011_wall_8x8_v02.png).

A [primeira dupla 007/008](../familia_c/elyndor_c007_c008_wall_sheet_v01.png) fica arquivada para outras áreas. Sua luz suave, paleta cinza-terrosa e volume mineral mais naturalista desviaram da pintura de referência. As correções retomam a identidade do conjunto. O lote pode acelerar a produção, mas exige controle de estilo, alfa e resolução. Não há evidência causal de que agrupar as peças tenha produzido o desvio.

A avaliação de alfa separa o exterior e o núcleo por conectividade de quatro vizinhos no limiar 128. As contagens são de pixels candidatos. C010 tem 436 px de vazios fechados e C011 tem 252 px desconectados do núcleo a 4 px/u. C006 tem 536 pixels claros parcialmente transparentes na fonte. Não houve remoção de cor ou erosão automática. Todas as C aguardam revisão de borda, halos, raízes e musgo. O diagnóstico em fundo contrastante segue a ordem C001–012, quatro por linha.

## Construção e juntas

[Formation](../../projeto-eu2d/terrain/abc/formation.gd) recebe IDs, âncora em u, pivô opcional e pilhas por face. Usa SurfaceMap, ElyndorSurface, catálogo e colisões agrupadas da Família A. A origem de A é (0,13) na pintura, com apoio em Y=0, núcleo de 115 u e B desde Y=111. Os 4 u sobrepostos fecham a faixa inferior de 13 u sem mover o pé. B tem origem superior esquerda e não emite colisores. O piso contínuo usa um retângulo por cota contígua. A fase tem dois limites físicos com núcleo de 96 u e 14 retângulos de piso ativos. Os pisos da paisagem têm camada e máscara zeradas.

C001–006 expõem leste, C007–012 oeste. Cada âncora usa o recuo mediano nativo da silhueta em u, deslocando o canvas para fora. Não há espelhamento ou esticamento. As fichas registram 17 alturas, pontas e percentis 5/95. A mediana vai de 18,25 a 55,75 u. Em C011 o desvio no percentil 95 chega a 23,82 u. Por isso as faces de contato perto dos pés usam C002 e C007 menores. A seleção de perfil mantém o mesmo pivô. C001 econômica varia exatamente 1 u na mediana após filtragem, o máximo observado. A tolerância de auditoria inclui esse limite. Os detalhes não bloqueiam movimento. Segmentos ou polígonos acompanhariam mais concavidades com mais formas, manutenção e risco de agarrar o personagem. A face retangular é previsível e não reproduz cada saliência. O miolo recuado 64 u fecha pilhas de larguras distintas.

- [A/A](../familia_a/juntas.csv) mantém a avaliação anterior. [B/B e C/C](juntas.csv) cobre 288 pares de B nos dois eixos e 72 empilhamentos de mesma face, inclusive cruzados. As faixas de três pixels em amostra 128² comparam cor normalizada e as pontas compensadas comparam altura em u. A triagem não detecta toda interrupção mineral.
- [A/B e B/C](interfaces.csv) compara 240 janelas de largura comum no padrão. Verifica opacidade e diferença RGB nos dois lados da interface. Os limites de diferença média são 12, 22 e 35 níveis e os de degrau são 4, 10 e 20 u. Vale a pior classe entre recomendada, tolerável, restrita e incompatível. São alertas de revisão, sem homologação artística.
- [ABC](lab6.jpg) mostra a cobertura provisória. O primeiro ensaio revelou vazios na troca de larguras. Recuar o miolo e cobrir a coluna interna fechou esses vazios. Evitar C001 sob outra parede leste por causa da faixa clara superior. B008 contrasta com terra e raízes. Na fase fica abaixo da primeira fileira de módulos grandes, com modulação local de luminosidade. O laboratório mantém as cores originais.

## Custo e testes

[Laboratório](render.csv) · [Fase e combate](fase.csv) · [Percurso local](percurso.txt) · [Percurso com arquivos do índice](percurso_indice.txt)

Godot 4.7.2, Forward+, D3D12 Intel UHD, janela 1280×720, limite de projeto 60 FPS. Amostras de 60 quadros no laboratório e 90 por situação na fase, sem controle do cache. FPS arredondados por amostra curta. Memória de texturas é global da engine, inclui personagens e cenário. Os monitores de processo e física têm atualização periódica e não representam tempos exclusivos de terreno.

| px/u | Laboratório MiB | Fase MiB | Carga fase ms | Chegada / combate FPS |
|---|---:|---:|---:|---:|
| 2 | 258,8 | 590,8 | 4919 | 60,6 / 60,4 |
| 4 | 306,3 | 638,3 | 5046 | 60,7 / 60,4 |
| 8 | 471,3 | 803,3 | 7163 | 60,9 / 60,5 |

O perfil padrão usa 32 texturas independentes, Linear sem amostragem de mipmaps. Os 70 PNGs novos são lossless sem mipmaps. Os A mantêm a importação existente. Cada lado mede 32, 64, 128 ou 256 u multiplicados pela densidade. Em HD C010 e C011 permanecem em 1024 px. A fase contém cinco personagens, 23 objetos de colisão, 42 formas na árvore incluindo áreas e formas inativas. Chegada e combate registraram 205 e 235 chamadas. O laboratório tem três pisos agrupados incluindo vitrines e duas paredes. A carga caiu de 405 chamadas para 215 após separar o desenho em regiões de 1024 u e revisar a composição.

O [atlas de teste](atlas.jpg) usa duas páginas 4096² RGBA, margem extrudada de 2 px por lado, 447 ms adicionais de montagem, 39 chamadas e 370 MiB globais contra 306 MiB. A diferença média entre os JPEGs da vista de carga foi 0,011 nível RGB. Não houve vazamento evidente nessa vista. Sem ganho mensurável no limite atual, manter arquivos independentes simplifica substituições e economiza memória. O ensaio não mede pico de VRAM nem dispositivos móveis.

A auditoria passou em hashes, recortes, perfis, orientação, importação, escala e opacidade dos B. A pista passou até X=16364,99 com apoio contínuo. O teste da fase usa entrada física simulada, dano injetado para impacto e morte, reaparecimento real e depois deslocamento contínuo sem teleporte. Verificou marcha, corrida, início e parada, salto, pouso, agachamento, caminhada baixa, soco, chute, hurt, recuo, paredes e quatro mortes inimigas. Caminhar sem defesa falhou no primeiro inimigo. O teste com chutes e saltos chegou a X=9452,576. A vida restante variou entre execuções. As capturas de pontos específicos usam reposicionamento e o close de combate usa zoom 0,85.

Antes e depois passaram Família A, melee, Step-Up, Terrain Traversal (1382), Lacraia (180 + 107) e Aranha (276). Bark Stalker repetiu três falhas locais em corrida, dano e morte na armadilha. O TestLevel local move SpikeTrap de (−180,0) para (140,−3). Na cópia do índice com cache de importação reutilizado, Bark Stalker e a travessia v02 passaram. Não houve nova falha observada. A avaliação humana de ritmo, legibilidade, juntas e naturalidade continua necessária.

## Reprodução na raiz

~~~powershell
python terreno/abc/build.py
godot --headless --path projeto-eu2d --import
python terreno/abc/check.py
godot --headless --path projeto-eu2d --fixed-fps 60 --script res://tests/abc/verify.gd
godot --headless --path projeto-eu2d --fixed-fps 60 --script res://tests/abc/lab_test.gd
godot --path projeto-eu2d --resolution 1280x720 --disable-vsync --script res://tests/abc/render.gd
godot --path projeto-eu2d --resolution 1280x720 --disable-vsync --script res://tests/abc/profiles.gd
python terreno/rastreador.py --public
~~~

Python usa Pillow e NumPy. O [rastreador público](../environment_tracker.html) inclui as capturas e o inventário futuro. Com o HTML local v1.1 disponível, executar também `python terreno/abc/atlas.py` para gerar a cópia v1.2 ao lado dele. O atlas de trabalho contém documentação local e permanece fora do commit.
