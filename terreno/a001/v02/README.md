# A001 · Piso contínuo neutro · avaliação v2.0

14/12/2026 · Registro histórico da avaliação v2.0. O usuário aprovou a arte v02. Consultar a [consolidação v2.1](../v21/README.md) para o padrão provisório e a montagem em revisão. [Histórico v1.0](../README.md).

## Inspeção na Godot

Abrir [A001v02.tscn](../../../projeto-eu2d/tests/a001/v02/A001v02.tscn) com F6 em janela independente. Os PNGs ficam fora de res:// e exigem o checkout local. A cena reutiliza os controles de montagem da v1 e instancia o protagonista do projeto.

| Teclas | Ação |
|---|---|
| 1 / 2 / 3 / 4 | [Individual](mode0.png), [quatro](mode1.png), [dezesseis](mode2.png), [travessia](mode3.png) com controles habituais e câmera móvel |
| E / Q | Reduzir ou aumentar resolução em ciclo, mantendo posição e escala. 128 apenas para comparação |
| M / Z | Linear com ou sem amostragem de mipmaps / zoom 0,275 → 0,5 → 1 → 2 → 4 |
| T / ↑ ↓ | Alternar apoio da fonte entre 208, 188, 128 e 0 px / subir ou descer a arte em 0,25 u |
| G / V | Grade de 32 u / limite físico ciano, juntas coral e apoio dourado. Em 1 a caixa é referência, sem colisão ativa |
| B / H / R | Fundos azul, creme, magenta, preto e branco / painel / reiniciar posição |

Comece em 2 com B duas vezes e zoom 1. Use V para comparar a sola com o solo sem a linha dourada. Em 3 observe a repetição sem guias. Em 4 compare M durante a corrida. Em 1 use zoom 2 para alternar E e Q sobre a raiz e o musgo.

## Geometria e conectividade

A [fonte RGBA](elyndor_a001_surface_4x4_v02.png) é uma cópia byte a byte do arquivo local de extensão dupla. SHA-256 b722deb125bc90a812ca6bfd7c862888bdbba1aa3b483217b4e51805df546fcb. A largura de 2048 px define 16 px/u. Cada módulo ocupa 4 × 4 células de 32 u. Um único retângulo contínuo de altura 128 u atende cada faixa jogável.

- Dos 4.194.304 pixels, 370.638 são transparentes, 31.991 parciais e 3.791.675 opacos. As primeiras 106 linhas são vazias. Com alfa ≥128 o primeiro pixel por coluna aparece entre Y=108 e 203, com P5/mediana/P95 em 140/188/202. A raiz e o musgo antecipam a silhueta.
- **Y=208 é uma hipótese de contato.** Todas as colunas já alcançaram alfa 255 até Y=207. A faixa clara de terra e o início do corte escuro sugerem uma borda de poucos pixels de mundo, aproximadamente Y=200–224 (1,5 u de profundidade aparente). O musgo pendente prolonga visualmente a borda. A raiz sobe até 6,375 u acima do apoio. A mediana Y=188 antecipa o contato em 1,25 u e pode deixar a sola suspensa nas áreas baixas.
- Com origem (0,208), a arte vai de −13 a +115 u. Sobram **2048 × 1840 px, ou 128 × 115 u**, abaixo do apoio. Dos 3.768.320 pixels desse núcleo, 128 têm alfa 254 e os demais 255. Ambas as laterais nesse intervalo e a última linha inteira são opacas. A faixa magenta de 13 u na [montagem](mode1.png) é a diferença entre o fim da textura e o colisor.
- A diferença RGB absoluta média por canal entre as colunas extremas é 9,19/255 contra 3,92 entre vizinhas internas no núcleo. Há cobertura horizontal, mas os cortes de rocha, raízes e diagonais se repetem a cada 128 u. Na base, os últimos 128 px têm RGB médio 51,6 / 43,6 / 31,4. O corte atravessa pedras e terra. A compatibilidade com outro preenchimento exige teste de cor e continuidade dos estratos.

## Comparação de custo e imagem

Godot 4.7.2, Forward+ D3D12, Intel UHD Graphics, 1280 × 720. [Registro](execucao.txt). Cada link mostra o mesmo módulo projetado em 512 px no zoom 2.

| Largura | RGBA8 MiB | Com mips MiB | Carga ms | Quadro ms com / sem mips | Gradiente 2× | Resíduo em movimento com / sem mips |
|---|---:|---:|---:|---:|---:|---:|
| [2048](detail0.png) | 16 | 21,333 | 239,02 | 2,83 / 5,17 | 6,10 | 1,16 / 10,96 |
| [1024](detail1.png) | 4 | 5,333 | 61,15 | 2,97 / 2,91 | 6,46 | 1,17 / 10,31 |
| [512](detail2.png) | 1 | 1,333 | 13,28 | 2,56 / 3,30 | 6,75 | 1,17 / 8,84 |
| [256](detail3.png) | 0,25 | 0,333 | 3,94 | 3,48 / 2,89 | 2,93 | 1,20 / 6,34 |
| [128 ref.](detail4.png) | 0,0625 | 0,083 | 1,64 | 2,76 / 2,70 | 1,66 | 1,25 / 3,09 |

Memória dos texels RGBA8, sem alinhamento do driver ou cópias temporárias. Os 16 módulos compartilham uma textura. M desativa a amostragem e mantém a cadeia alocada. A carga síncrona inclui leitura, pré-multiplicação, geração de níveis e criação da textura. As trocas maiores podem interromper a fluidez. O tempo por quadro é a média de 90 quadros em deslocamento com 16 peças, sem limite de FPS nem VSync. Uma passagem por condição não estabelece um vencedor de desempenho. Na execução limitada a 60 FPS as médias ficaram entre 16,64 e 16,68 ms.

O gradiente mede a diferença RGB horizontal média no interior. Em 2×, 512 conserva a textura das pedras e os fios finos melhor que 256. O contraste ligeiramente maior que em 2048 pode refletir o filtro Lanczos. Em 128 a perda é acentuada. A 0,275× cada módulo mede apenas 70,4 px na tela. O resíduo mede quanto o quadro deslocado meio pixel difere da média dos quadros em 0 e 1 px, em níveis de 0 a 255. É um indicador de instabilidade subpixel, sensível também ao contraste. Os mipmaps aproximam as cinco versões e reduzem a cintilação esperada. A percepção em movimento ainda requer revisão humana. [Corrida](run0.png) com passagem pela primeira junta confirmada nas cinco larguras.

## Proposta para produção

Separar caixa física, largura desenhada, origem na fonte e extensão pintada. Calcular escala uniforme por largura e posicionar o topo em −128 × apoio_px / largura_fonte. Guardar a origem normalizada junto da arte para servir a todos os derivados. O gabarito 512 × 544 continua útil para margem de 8 u e núcleo completo. Uma fonte quadrada com margem exige outra solução para a base.

1. Testar uma camada de preenchimento independente começando pouco acima de +115 u, atrás da superfície. Preserva a pintura completa e permite revisar a junta separadamente.
2. Se a peça precisar fechar sozinha, solicitar extensão artística inferior em nova versão até 2048 × 2256 px para apoio 208. Manter a fonte atual intacta. Deslocar para Y=0 faria o jogador flutuar. Esticar verticalmente alteraria a pintura.

Manter a matriz 2048. Priorizar a comparação de 256 e 512 em jogo e incluir 1024 para aproximações de 4× em janela 1280 × 720. Repetir na maior janela e câmera previstas antes de escolher uma densidade. Manter Linear com mipmaps como ponto de partida.

## Reprodução

Na raiz do projeto Godot, executar com o binário 4.7.2 no PATH. O primeiro comando é opcional e recria apenas os quatro PNGs menores diretamente da matriz com Lanczos e alfa pré-multiplicado temporário. O teste grava capturas em %TEMP%/a001_v02. As métricas usam Python, Pillow e NumPy.

~~~powershell
godot --headless --script res://tests/a001/v02/derive.gd
godot --disable-vsync --resolution 1280x720 --script res://tests/a001/v02/check.gd
py ../terreno/a001/v02/metrics.py
~~~
