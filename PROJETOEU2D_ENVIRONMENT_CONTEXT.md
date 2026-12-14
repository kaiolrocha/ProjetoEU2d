# ProjetoEU2d · Contexto para produção ambiental de Elyndor

14/12/2026 · Entregar este texto com as referências e o guia da peça. Cada pedido deve especificar ID, orientação, vizinhos e variação. Produzir somente o item pedido. Os desenhos técnicos indicam posição e ocupação. Excluir da pintura todas as cores de legenda, linhas, cotas, símbolos, textos e fundos de guia.

## Mundo e autoridade visual

Elyndor, Raízes Esquecidas, é uma floresta ancestral de um metroidvania 2D. Em O Despertar, o amanhecer atravessa as copas, o vale se abre à esquerda e raízes monumentais dão escala. O terreno de jogo precisa ser legível contra a profundidade atmosférica. Usar **elyndor_terrain_master_v01.png** (1792×768) para acabamento, cor, escala relativa e matéria. Usar **O Despertar.png** (1916×821) para atmosfera e composição. **elyndor_terrain_experimental_v01.png** (1536×1024) serve apenas ao diagnóstico de recortes. Não herdar seus defeitos. Uma peça vizinha aprovada rege a emenda.

Preservar pintura de alta definição, volumes de pedra assimétricos, terra escura entre massas, estratificação, fissuras, musgo detalhado, raízes orgânicas de espessuras diversas e pequenas variações tonais. Organizar a leitura por grandes massas, luz local e detalhe fino. Manter contraste do protagonista. Evitar ruído uniforme, borrão, aparência plástica, cubos independentes e luz ou sombra projetada para fora do módulo.

## Decisões e espaço físico

- Godot 4.7.2. Vista lateral ortográfica pura, X à direita, Y para baixo. Frente do corte em elevação. Sugerir volume por pintura. Evitar vista aérea, isometria, faces em fuga e faixa superior larga. Uma única borda de apoio legível deve coincidir com as solas. Não criar caminho recuado atrás de uma borda frontal.
- Grade permanente de 32×32 u. Colisão independente. Priorizar 4×4 no piso, 4×4 e 8×8 em massas e paredes, 1×1 e 2×2 em ajustes, 8×8 ou maior nas grandes formações. A caixa de uma peça pode ser retangular, irregular ou ter cotas fora da grade.
- Arquitetura híbrida. As 47 máscaras indicam vizinhança de solo com cantos condicionados às faces. Gerar apenas interfaces solicitadas. Nunca preencher uma folha com todas as combinações por padrão.
- Linear com mipmaps no terreno. Alternativa Nearest com mipmaps. **Provisórios** para as demais famílias 32 px/célula na implementação e zoom 0,275, com futura revisão por área. A câmera e a densidade de exportação não determinam a resolução da pintura.
- **Em investigação** margens de detalhe, frequência de variantes, espessuras, atlas, rampas e tetos inclinados. Um guia experimental não autoriza produção final.

Tabela geral para peças fora do perfil A001–A008.

| Células | Caixa útil em u | Exportação candidata em px | Original útil sugerido em px |
|---|---|---|---|
| 1×1 | 32×32 | 32×32 | 128×128 ou mais |
| 2×2 | 64×64 | 64×64 | 256×256 ou mais |
| 4×4 | 128×128 | 128×128 | 512×512 ou mais |
| 8×8 | 256×256 | 256×256 | 1024×1024 ou mais |

Usar inicialmente 4 px por u no original. Estas são referências proporcionais. Preservar densidade e proporção dos detalhes entre tamanhos. Um bloco de 8×8 pode conter mais rochas sem dobrar o tamanho aparente de todas elas.

## Como ler os arquivos

**Guia cotada** mostra o perfil, a caixa física e o tamanho do canvas da peça. O cartaz com legenda é maior que esse canvas. **Mapa** com sufixo `_mapa.png` tem as dimensões diretas da referência. Verde petróleo pede massa contínua com alfa 255, branco pede vazio com alfa 0, violeta permite silhueta orgânica opcional. Ciano marca juntas, dourado apoio, coral limite sólido exposto. Em plataforma unidirecional o traço violeta indica espessura apenas visual. O círculo marca a origem local. Seguir as cotas mesmo quando o traço cobre vários pixels. Mapas são instruções coloridas opacas, jamais texturas ou máscaras de alfa prontas. O perfil exato prevalece sobre a rasterização da diagonal.

**Perfil A4 v2.1 · Família A v1.0.** A pintura A001 v02 está aprovada. Usar uma matriz RGBA 2048×2048 por peça a 16 px/u. Origem (0,208) px. Apoio Y=0 u, caixa 128×128 u, margem superior de 13 u para silhueta orgânica e núcleo opaco em X=[0,2048), Y=[208,2048). Preservar a leitura da sola. A textura termina em +115 u. Deixar o fechamento de 13 u para uma camada independente atrás da pintura. Os 4 u de sobreposição fazem parte do ensaio técnico. Não desenhar essa faixa no arquivo. Manter escala uniforme.

[Guia](terreno/a001/v21/A4.svg) · [Mapa](terreno/a001/v21/A4_mapa.png) · [Interfaces](terreno/a001/v21/README.md#interfaces). A002 concentra rocha em lentes e A003 terra escura no centro. Conservar juntas e fase inferior segundo as tiras da A001, sem espelhar nem colar bordas. A002–A008 entregues sob nomes descritivos, catalogadas como v01 sem aprovação confirmada. [Matrizes, diagnóstico e avaliação](terreno/familia_a/README.md). Em A007 passar de rocha para terra e em A008 de terra para musgo, sempre de oeste para leste. Revisar a saída de A008 junto a A004. Não iniciar B antes da aprovação visual da família. Implementação provisória Linear com mipmaps em 512² (origem 0,52), alta 1024² (0,104) e econômica 256² (0,26). Aprovação da montagem pendente.

## Encaixe direto

1. A caixa útil define deslocamento entre origens. O canvas inclui as margens artísticas. A área ocupada inclui os detalhes realmente pintados. O núcleo opaco deve cobrir toda a massa obrigatória. Colisão segue o perfil físico. Padding e extrusão são externos ao recorte e adicionados só no empacotamento.
2. Juntas chegam retas ao limite, sem filetes de alfa parcial, cantos arredondados, contorno, bisel ou sombra exterior. Em uma face de contato não reservar margem transparente. Antialias apenas no contorno livre autorizado. PNG RGBA sem fundo, sem tabuleiro desenhado, sem halo claro ou escuro.
3. Subdividir cada face em intervalos de 32 u. Compatibilizar material, altura de musgo, luz, orientação dos estratos e cor em cada intervalo correspondente. Alinhar a borda de 8 com duas de 4 ou uma sequência 4+2+1+1. Manter o mesmo sentido de leitura do mundo. Não refletir motivos.
4. No piso inicial, reservar nas laterais um perfil neutro comum de solo e musgo baixo, de espessura constante na junta. Deixar a base mineral compatível com preenchimento. Evitar rocha singular ou raiz cortada na saída. Quando a raiz atravessar, fornecer par com posição, tangente, espessura e cor iguais ou desenhá-la em sobreposição contínua.
5. Em paredes e tetos manter fase vertical ou horizontal e espessura entre vizinhos. Quinas só expõem as faces indicadas. Em plataformas alinhar apoio, ventre, material e espessura. Nas rampas experimentais coincidir cotas e inclinação das pontas. Só mudar a tangente em transição pedida. Não suavizar ou inventar degraus.
6. Distribuir os elementos marcantes entre variantes. Evitar repetição rítmica de fissuras, pedras ou raízes diagonais. Preservar as bordas compatíveis. Aumentar a resolução não corrige emendas, alfa residual, inversões simétricas ou desalinhamento.

## Famílias e limites

A · pisos com pedra, terra, musgo e raiz. B · preenchimentos geológicos. C · paredes esquerda e direita. D · rampas e transições experimentais 1:4, 1:2 e 1:1. E · cantos, degraus, lábios e apoios exatos. F · plataformas de passagem por baixo ou massas suspensas sólidas. G · tetos, cavernas, reentrâncias e saliências. H · complementos sem colisão. I · penhascos, arcos, margens úmidas e formações específicas do mapa.

Protagonista de cápsula 38×168 u em pé e 38×106 u agachado. Apoio estreito de 10×32 u, degraus até 65 u em pé e 24 u agachado, escalada assistida acima de 65 até 96 u sob condições. Não arredondar essas medidas para a grade. Não desenhar passagem ou apoio utilizável onde não há geometria prevista. Raiz decorativa e raiz portante precisam de leitura distinta.

## Pranchas, versões e aprovação

Preferir peça única. Para A001–A008 o antigo A4 de 512×544 e a prancha dupla são históricos. Conferir dimensões efetivamente entregues. Evitar deformação, corte e interpolação para simular detalhe.

Nome sugerido `elyndor_a001_surface_4x4_v02.png`. Guardar o original intacto fora da pasta do jogo, junto do pedido, dimensões, recortes, versão e âncora. Usar derivados identificados por densidade, por exemplo `a001_512.png`. Nunca sobrescrever o mestre. Sem reconstrução automática, extensão refletida, deformação ou suavização da pintura como etapa obrigatória.

Revisar matéria e perspectiva com o usuário, medir alfa e cotas, montar a peça consigo e com vizinhas, testar derivado em movimento e só então registrar aprovação visual em jogo. Se uma interface falhar, solicitar nova versão localizada preservando a fonte. Aprovação de uma superfície não aprova a família completa, a densidade ou o zoom.
