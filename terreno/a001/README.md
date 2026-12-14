# A001 · Piso contínuo neutro · v1.0

14/12/2026 · Composição artística **aprovada** pelo usuário. Validação técnica **em teste**. Avaliação visual em jogo e integração definitiva **pendentes**.

## Revisão manual

Abrir [A001.tscn](../../projeto-eu2d/tests/a001/A001.tscn) no projeto Godot 4.7.2 e executar com F6 em janela independente. A cena lê os PNGs do checkout, fora de res://. Não faz parte da exportação do jogo. F5 e o blockout permanecem intactos.

| Tecla | Inspeção |
|---|---|
| 1 | Original à esquerda e derivado à direita. Retângulos de referência, jogador e colisor desativados |
| 2 | Quatro módulos em 512 u, um colisor contínuo |
| 3 | Dezesseis módulos em 2048 u. O zoom 0,275 mostra toda a faixa |
| 4 | Mesma extensão com câmera acompanhando o jogador. Usar comandos habituais e R para voltar ao início |
| O / T | Alternar original e d32 nos percursos / alternar âncora nominal Y=8 e experimental Y=13 em unidades de mundo |
| Z / F | Zoom 0,275 → 0,5 → 1 para inspeção / Linear ou Nearest, ambos com mipmaps |
| B / G / V | Alternar fundo / grade de 32 u / guias de apoio dourado, juntas coral e caixa ciano |
| H / F11 | Ocultar painel / tela cheia |

Começar em 2, pressionar Z duas vezes, B duas vezes e V. Comparar [Y=8](evidencias/quatro.png) e [Y=13](evidencias/quatro_y13.png) com T. Reativar V para observar a base inferior. Em 4 conferir contato em movimento. Em 3 voltar ao zoom 0,275 e comparar a repetição com e sem guias.

## Diagnóstico e limite do derivado

[Original v1.0](../../arte-conceitual/cenarios/ancient_forest/a_highly_detailed_painted_2d_game_tileset_art_imag_1.png) · [d32 e01](a001_v10_d32_e01.png) · [Métricas e SHA-256](diagnostico.json) · [Comparação individual](evidencias/individual.png)

- RGBA de 1217×1293 px, razão 0,94122, referência 512/544 ≈ 0,94118. A diferença é subpixel na redução. A largura corresponde a 128 u. A origem nominal em (0,76) corresponde a (0,32) no guia e (0,8) no d32. Foram mantidos todo o enquadramento e a proporção dentro do arredondamento de rasterização.
- Núcleo Y=76…1292, 1.481.089 pixels. Somente um com alfa 255, 1.469.839 parciais e 11.249 vazios. No interior X=[10,1207), Y=[140,1280), todos os 1.364.580 pixels têm alfa de 245 a 253. Isso separa o véu residual sobre pintura válida do vazio acima da massa. Nos 76 px de margem superior há 27.613 pixels não nulos, apenas 22 com alfa ≥240.
- Primeiro alfa ≥128 por coluna, excluídas oito colunas sem cobertura suficiente, tem mediana Y=115 e percentis 5 e 95 em 85 e 124. A raiz atinge Y=66. Com alfa ≥230 a mediana é Y=119 e o percentil 95 é 125. São indicadores da silhueta, sem uma linha de apoio única inferível do alfa. O plano aparente fica cerca de 4–5 u abaixo da cota nominal. O limiar de 1 incluiria ruído de fundo.
- As faces extremas oeste, leste e sul atingem no máximo alfa 16, 21 e 24. Para comparar cor, medir faixas pintadas de 19 px, X=[8,27) e [1190,1209), Y=[140,1280), alfa ≥240. RGB médio 57,56/46,18/29,50 e 54,80/44,24/27,81. Diferença absoluta média por canal entre perfis de linha 6,83 em 255, abaixo dos 10,63 entre duas faixas internas contíguas a oeste. Tons compatíveis em média, sem garantia de continuidade de motivos.
- Os últimos 76 px úteis amostrados antes da franja inferior apresentam RGB médio 54,84/45,83/33,69. Há alternância de terra e blocos, com estratos diagonais interceptados pelo limite. A última linha do d32 está opaca. A continuidade visual com um preenchimento real segue sem validação.

[diagnostico.py](diagnostico.py) verifica o hash da fonte, trabalha em cópia e elimina ruído de alfa ≤2. Satura apenas alfa ≥240 na preparação geral, preservando os valores intermediários. Redução BOX por área com alfa pré-multiplicado pelo Pillow em RGBA, sem filtro artístico adicional. Nas duas laterais e na base a partir de Y=14, cada um dos 370 texels de borda usa exclusivamente a própria janela de origem. Exige ≥15% das amostras com alfa ≥230 e ≥20% com alfa ≥128. Só então usa a média RGB das amostras ≥230 e alfa 255. É uma decisão experimental de cobertura de borda em baixa resolução, inclusive nos cantos. Não há espelho, reconstrução ou extrapolação de cor de outro texel.

**Resultado.** Dos 16.384 texels do núcleo contratual, 15.726 são opacos, 313 parciais e 345 vazios. A partir de Y=14 há 122 linhas totalmente opacas. Em Y=13 restam 25 texels parciais. A âncora Y=8 deixa um vão visível sob as solas. Y=13 melhora o contato em repouso, mas desloca toda a base para Y=123 u. A colisão permanece em 0…128 u. O topo tem irregularidades locais que exigem avaliação ao longo das passadas.

**Alternativas para decisão do usuário.** Manter a pintura intacta como capa com âncora Y=13 e testar depois uma massa inferior independente que cubra a diferença de 5 u, revendo o contrato da capa. Outra opção é autorizar uma intervenção localizada numa cópia para compatibilizar apoio e base com as 128 u opacas. Não foi realizada nenhuma dessas intervenções. A normalização de alfa isolada não consegue criar a altura ausente.

## Resultados na Godot

[Log](evidencias/execucao.txt) · [Medições de juntas](juntas.csv) · [Caminhada](evidencias/walk.png) · [Corrida](evidencias/run.png) · [Salto](evidencias/jump.png) · [Retorno ao chão](evidencias/land.png)

Player.tscn local, sem alterações de mecânica. Idle apoiado, caminhada até X=388,67, corrida até 902,00, inversão até 622,00, salto a Y=−106,08 na amostra e retorno a Y=−0,026. Zero falhas nas verificações. Os percursos usam uma caixa contínua para isolar as emendas gráficas. O teste confirma retorno ao chão e não certifica cada quadro da animação. A faixa de 16 evidencia repetição da diagonal de rocha e da raiz a cada 128 u. Em 0,275 isso representa só 35,2 px lógicos por módulo.

Intel UHD Graphics, D3D12, Forward+, limite de 60 FPS. Com câmera avançando 2 u/quadro, 12 quadros de aquecimento e 90 de medição por condição, sem captura durante a medição. Links nas médias de FPS levam aos respectivos quadros estáticos.

| Saída | Zoom | Linear mip · FPS / P95 ms | Nearest mip · FPS / P95 ms |
|---|---|---|---|
| Janela 1280×720 | 0,275 | [60,00](evidencias/window_0_0.png) / 17,74 | [59,99](evidencias/window_0_1.png) / 17,55 |
| Janela 1280×720 | 0,5 | [60,01](evidencias/window_1_0.png) / 17,46 | [60,04](evidencias/window_1_1.png) / 17,64 |
| Tela cheia 1920×1080 | 0,275 | [59,96](evidencias/full_0_0.png) / 17,36 | [60,01](evidencias/full_0_1.png) / 17,70 |
| Tela cheia 1920×1080 | 0,5 | [59,99](evidencias/full_1_0.png) / 17,31 | [60,00](evidencias/full_1_1.png) / 17,44 |

As duas imagens ficam residentes e são compartilhadas entre repetições. Dados RGBA com mipmaps de 8.388.432 bytes para a fonte e 92.820 bytes para d32. Totais do laboratório em janela / tela cheia, aproximadamente 83,0 / 82,9 MiB de memória estática do motor, 245,6 / 249,9 MiB em texturas e 288,1 / 292,3 MiB de vídeo incluindo texturas. Os monitores não devem ser somados. O ensaio curto e limitado não mede folga da GPU nem isola o custo do terreno.

[juntas.py](juntas.py) compara preto e branco nas oito condições, em fases 0 e 0,5 pixel. Faixa de cinco pixels de largura centrada em cada junta visível, entre Y de mundo 16 e 120 u, âncora nominal. Foram 15 juntas em 0,275 e nove em 0,5. Diferença máxima zero em 90.000 amostras. Sem vazamento detectável no miolo. A métrica exclui o topo e a base e não mede repetição, contraste de motivos ou cintilação temporal.

## Reprodução

Na raiz do repositório, com NumPy e Pillow e projeto já importado. A verificação alterna temporariamente para tela cheia, retorna à janela e encerra. As capturas brutas ficam em %TEMP%/ely_a001_v10.

```powershell
python terreno/a001/diagnostico.py
$godot = ".\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe"
& $godot --path projeto-eu2d --windowed --resolution 1280x720 --script res://tests/a001/verify.gd
python terreno/a001/juntas.py
```
