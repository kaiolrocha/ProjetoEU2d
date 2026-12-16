# Elyndor · produção modular do terreno natural

**16/12/2026 · [Terrain Lab V3](../TERRAIN_LAB_V03.md).** [Cena persistente](../projeto-eu2d/tests/elyndor_terrain_lab_v03/elyndor_terrain_lab_v03.tscn) com paleta de 124 módulos A–H e 12 formações provisórias de I no cenário, em paleta própria e em galeria de referência. Os ensaios de rampa valem para os módulos e juntas da V3. O histórico abaixo registra a produção anterior.

**Lotes 04 e 05 · integração experimental ABC.** [Abrir relatório, instruções e capturas](abc/README.md) · [32 fichas](abc/fontes.json) · [juntas](abc/juntas.csv) · [interfaces mistas](abc/interfaces.csv). A face externa de C agora admite alfa orgânico com compensação em unidades físicas. Os gabaritos opacos e as metas de resolução anteriores são históricos. O padrão da experiência é 4 px/u com Linear sem amostragem de mipmaps. Aprovação visual da v02 pendente.

14/12/2026 · Godot 4.7.2 · **[A001 v2.1](a001/v21/README.md) · Arte v02 aprovada. Biblioteca [Família A v1.0](familia_a/README.md) integrada e testada. Família A aprovada. Família B autorizada.** [Avaliação v2.0](a001/v02/README.md) · [Histórico v1.0](a001/README.md).

[Rastreador local](environment_tracker.html) · [Inventário editável](inventario.csv) · [Contrato para geração](../PROJETOEU2D_ENVIRONMENT_CONTEXT.md) · [Parecer de rampas](RAMPAS.md) · [Guias PNG](png/)

## Biblioteca de superfícies

[Mapa editável](../projeto-eu2d/terrain/family_a/SurfaceMap.tscn) · [Laboratório F6](../projeto-eu2d/tests/family_a/FamilyA.tscn) · [Como montar e validar](familia_a/README.md) · [Matriz de juntas](familia_a/matriz.csv). Manter as cópias de produção de A002–A008 em `familia_a/fontes` e a fonte aprovada em `a001/v02`. Para a visão pública do CSV executar `python terreno/rastreador.py --public` depois de atualizar as métricas.

## Decisões e recorte

O usuário encerrou a comparação ampla dos [laboratórios 01](../TERRAIN_LAB_V01.md) e [02](../TERRAIN_LAB_V02.md) para iniciar produção progressiva. Grade 32 u, arquitetura híbrida, piso prioritário 4×4, colisão independente e Linear sem mipmaps na Família A são decisões de produção. Nearest com mipmaps é alternativa. Em A001–A008 prevalece o perfil A4 v2.1. Nas demais peças 32 px/célula segue como hipótese. Zoom 0,275 provisório. Permanecem em aberto a câmera por área, as faixas de acabamento, as dimensões finais de atlas, os gradientes e as necessidades de cada mapa. Preservar as cenas e o blockout.

As fontes de imagem ficam em [ancient_forest](../arte-conceitual/cenarios/ancient_forest/). Recortes históricos em [v01](../projeto-eu2d/sprites/environment/ancient_forest/terrain_lab_v01/) e [v02](../projeto-eu2d/sprites/environment/ancient_forest/terrain_lab_v02/), este com raw e fixed. Usar raw para identificar o problema original e fixed para reconhecer correções e simetrias. Não derivar os novos mestres dessas exportações.

## Lotes e conectividade

| Lote | Entrega e função de edição | Critério para avançar |
|---|---|---|
| 01 | Mestre e terreno experimental, referência histórica | Avaliação registrada, fontes preservadas |
| 02 | Escala e modularidade, comparação já suficiente | Transportar incertezas para as peças reais |
| 03 A | Módulos horizontais 4×4, sequência oeste–leste e variações | Repetição própria e mista, sola e base mineral |
| 04 B | Miolo 4×4 e 8×8, resíduos 1×1 e 2×2 | Testar sob A, duas fases de junta e vazio interno |
| 05 C | Parede manual 4×4 e 8×8, cadeia norte–sul e transições | Coluna, encontro com B e quina de A |
| 06 D | Perfil por extremidade, cota e gradiente, manual | Reter até revisão física. Prosseguir com 07 sem esperar |
| 07 E | Transições locais, quinas e apoios de precisão | Testar primeiro os desníveis de 32 u do blockout, depois casos fora da grade |
| 08 F | Meio, pontas e isolada por tipo e espessura | Verificar queda, passagem inferior e retorno nas raízes opcionais |
| 09 G | Teto em cadeia, juntas parede–teto e peças suspensas sob medida | Conferir vãos e impacto inferior antes de compor cavernas |
| 10 H | Sobreposições e objetos livres, sem peering | Comparar repetição com e sem complementos e custo de sobreposição |
| 11 I | Grandes módulos reutilizáveis, objetos únicos e composições | Aprovar silhueta e rota no trecho real. Reservar margens úmidas à demanda do mapa |
| 12 | Consolidar biblioteca, padrões, atlas e cobertura de edição | Medir lacunas, apagar e repintar, conferir custo e regressões de todas as famílias usadas |

A ordem numérica identifica lotes. B e C podem usar perfis provisórios de quina antes da produção de E. Cada lote inclui uma montagem descartável na Godot, sobreposição com os colisores, verificação em movimento, registro do custo de textura e revisão do usuário. O lote 12 consolida a integração. Priorizar variantes que resolvam repetição observada na escala da [área](../arte-conceitual/cenarios/ancient_forest/LEVEL_DESIGN_ELYNDOR.md).

**Classes do CSV.** Tile básico cobre uma célula ou ajuste reutilizável. Transição muda material ou perfil. Módulo ocupa várias células. Especial tem cota ou comportamento próprio. Sobreposição acrescenta detalhe. Objeto tem âncora independente. Composição reúne peças reutilizadas em uma formação. Para H e I as caixas são estimativas para orçamento, sem gabarito fechado. Em G composto, G4 é o componente de teto. Uma orientação oposta requer sua própria pintura quando a iluminação ou a silhueta mudar.

**47 máscaras.** Conservar N/E/S/O (O equivale a W) e diagonais somente com ambos os lados adjacentes. Nenhuma família exige agora o conjunto completo. Só considerar autotiling completo no solo genérico pintável envolvendo B e bordas A/C/E se mapas reais exigirem vazios e contornos arbitrários. Miolo homogêneo pode usar uma única conexão plena. Para as demais famílias usar os subconjuntos ou atributos da tabela. Não expandir o produto cartesiano de material, máscara e tamanho.

## Integração na Godot

1. Conservar um mapa de ocupação na grade de 32 u e colisores próprios do trecho. Para prototipar, usar camadas visuais sem colisão, separando massa, acabamento, especiais e decoração. Compartilhar transformação do mundo. No derivado d, escala uniforme 32/d para sprites. Em camadas escaladas ajustar também a célula local para d, ou manter a camada de 32 e usar sprites ancorados para outras densidades. Não aplicar escala à física.
2. Reservar primeiro perfis e cotas de rota. Preencher retângulos interiores livres com 8, depois 4, 2 e 1. Manter lista de origem, extensão ocupada e ID. Para A001–A008, desenhar a textura inteira a partir de (0,−13) u, com centro (64,51) u e escala uniforme 128/largura. Apoio em Y=0. Reservar a faixa [111,128) u atrás da arte somente sobre interior autorizado.
3. [Teste de edição](edicao.gd) em memória, executado com o mesmo comando da sonda trocando o nome do script. TileSet de 32, TileMapLayer sem colisão, regiões de atlas 4×4 e 8×8 em âncoras (0,0) e (4,0). A célula (1,1) devolveu −1. Apagá-la manteve as duas âncoras. Pintá-la criou uma terceira entrada, que sobreviveu à remoção da origem. Portanto reservar explicitamente a área desenhada. Para abrir um buraco apagar o módulo pela origem, recompor o restante com menores e rever o contorno. Bloquear a camada de massas durante retoques.
4. Alternativa para resíduos editáveis: um TileMapPattern copiado de 16 células básicas recolocou 16 e conservou 15 ao apagar uma. Usar padrões salvos para conjuntos repetidos. O teste verifica dados via API, não alinhamento renderizado, edição manual com desfazer ou fidelidade de um atlas com mipmaps. Verificar esses aspectos com o primeiro derivado. Sem autotiler próprio nesta etapa.

## Ficha de interfaces

Cada junta deve registrar eixo e intervalo em u, material, perfil de cor e luz, espessura do musgo, saídas de raízes e versão do vizinho. Ler N/S da esquerda para a direita e O/E de cima para baixo. Amostrar a última e a primeira fileira em contato e comparar também faixas internas de 2 u. Aprovada A001, guardar tiras de referência como derivados, sem colá-las repetidamente na pintura. Em encontros 8–4 comparar os intervalos [0,128) e [128,256) u contra peças separadas. Testar também 4+2+1+1 e ordem invertida. Nenhum buraco de alfa na massa, nenhuma linha persistente sob movimento.

- **A/B/C/E/G.** Em A001 propor musgo de 2 u na junta lateral, terra escura até 16 u, mistura mineral abaixo, base final de 8 u mineral neutra. Evitar raízes atravessando as juntas iniciais. Em B compartilhar interfaces minerais quando a escala permitir, reservar transição dedicada onde o estrato mudar. Parede mantém contorno externo na mesma coluna. Teto mantém a mesma cota inferior. Conferir as duas faces parciais de cada quina interna.
- **D.** O envelope inclui massa sob o perfil. Cada avanço de 128, 64 ou 32 u desloca a origem 32 u para cima na subida. Alinhar extremos em mundo e completar o trecho inferior excedente com B. Os guias de pé, topo, crista e vale usam 1:2 como exemplo. O de mudança usa 1:4 e 1:2. A geometria não constitui licença para produção.
- **F.** Uma raiz one-way permite atravessar de baixo e pousar de cima. Uma massa sólida bloqueia por baixo e pelos lados. Manter famílias e colisores separados mesmo com silhuetas semelhantes.
- **Empacotamento.** Guardar recorte sem padding. Começar com PNG individual Lossless, sem limite de tamanho e mipmaps gerados. Para atlas testar como ponto de partida 4 px extrudidos por lado e 8 px de separação total em d32, fora da área útil. Replicar texels da borda opaca e dilatar só RGB sob alfa zero nas silhuetas. Conferir margens, separação e padding interno do TileSetAtlasSource para evitar dupla contagem. Mips profundos podem misturar vizinhos mesmo assim. Testar vizinhos contrastantes e, se houver sangramento, separar texturas ou isolar níveis antes de ampliar o atlas. Evitar arredondamento por peça. Testar fases de câmera 0 e 0,5 px de saída sem alterar snapping global.

## Triagem física

Aplicar a [especificação](../TERRAIN_TRAVERSAL_SPEC.md) e o [checklist](../TERRAIN_TRAVERSAL_CHECKLIST.md). Até 4 u a locomoção se ajusta. Faixas de subida terminam em 12, 24, 32, 42 e 65 u. Na descida os cortes são 16, 32, 42 e 65 u, com pausa de 0,10 s em 65. Acima de 65 u ou sem destino válido há risco de queda. Escalada assistida até 96 u requer chão, direção, Espaço, topo sólido, espaço e apoio até 36 u. Suspensão é verificação própria. O tampo 10×32 u é um caso testado. As cotas permanecem exatas.

Agachado até 24 u de degrau. Em G medir altura livre em toda a largura da cápsula de 38 u e ao longo do deslocamento. Reservar folga acima de 106 u agachado e 168 em pé. Começar com 128 e 192 u em passagens planas respectivamente. Ensaiar entrada, tentativa de levantar, pulo baixo (245 u/s), salto (520 u/s), queda e saída. Para salto integral em pé no plano, reservar inicialmente 320 u (168 + cerca de 138 de voo + folga). Reavaliar no perfil real. Ver [rampas](RAMPAS.md) para exclusões.

## Lote 03 · contrato vigente de A001 a A008

A arte v02 da A001 foi aprovada. [Guia comum](a001/v21/A4.svg) · [Mapa 2048²](a001/v21/A4_mapa.png) · [Tiras O/E/S e contrato](a001/v21/README.md#interfaces). Caixa 128² u, origem (0,208) px a 16 px/u. Linear sem mipmaps. Padrão provisório 512², alta 1024² e econômica 256². A faixa de 13 u segue provisória até B. A aprovação do conjunto inclui a travessia e o contato das solas. O rastreador distingue as juntas avaliadas individualmente. A007 e A008 são direcionais. Usar os recortes reais da A001 como referência acima das hipóteses de material. O gerador local de guias antigos não substitui o perfil v2.1.

## Lote 03 · pedido inicial preservado como histórico

Anexar [contexto](../PROJETOEU2D_ENVIRONMENT_CONTEXT.md), [mestre](../arte-conceitual/cenarios/ancient_forest/elyndor_terrain_master_v01.png), [O Despertar](../arte-conceitual/cenarios/ancient_forest/O%20Despertar.png), [guia A4](png/A4.png) e [mapa limpo](png/A4_mapa.png). Acrescentar [experimental](../arte-conceitual/cenarios/ancient_forest/elyndor_terrain_experimental_v01.png) somente se for preciso explicar um defeito. Nas variantes incluir A001 aprovada e, se usada, a [prancha dupla](png/A4_dupla.png).

> Pintar A001, uma superfície horizontal contínua de Elyndor vista de lado. Seguir o mapa A4 de 512×544 px ou múltiplo uniforme. Apoio a 32 px do alto. Manter integralmente opaco o retângulo inferior de 512×512. Na junta de cada lado usar 8 px de musgo raso, terra escura até 64 px abaixo do apoio e mistura mineral até a base. Reservar os últimos 32 px para transição mineral neutra. Variar grandes pedras e fissuras no centro. Evitar motivo dominante recorrente. Deixar a raiz fina terminar no interior. Preservar bordas retas e conectáveis. Fora da massa só admitir pequenas pontas dentro da margem indicada. Entregar uma peça RGBA sem cenário, personagem, sombras externas ou inscrições.

Primeiro avaliar A001 em quatro repetições e depois numa faixa de 2048 u. Se o encaixe passar, pedir A002 rochosa e A003 terrosa com os mesmos extremos. Testar todos os pares ordenados, inclusive autorrepetição, e misturar em sequência sem cadência fixa. Só então decidir sobre musgo, raiz e transições. Ensaiar sobre uma camada de cor contrastante antes de B. Revalidar a base ao chegar B. Conferir repouso, caminhada, corrida, inversão e salto em 720p e fullscreen, zoom provisório 0,275 e inspeção a 0,5. Registrar resolução real, memória, tempo de quadro, leitura das solas e recortes das emendas. Reprovar se houver fundo visível no núcleo, halo, degrau aparente, repetição dominante, plano profundo ou necessidade de reconstruir bordas.

## Manutenção

Editar o CSV em UTF-8 separado por ponto e vírgula, mantendo IDs e zeros iniciais. Com Python e Pillow no Windows executar `python terreno/guias.py` para redesenhar guias e `python terreno/rastreador.py` para validar referências e publicar o HTML offline. O HTML é uma visão do CSV. Registrar versão, trecho e evidência em Observações. Planejado → Em produção → Em teste → Aprovado, ou Em revisão. Integração pendente → Integrado → Em teste. Avaliação visual pendente até revisão do usuário. Suporte existente indica capacidade física geral, sem aprovação automática da peça. Não contar remissões, alternativas ou composições como encomendas.
