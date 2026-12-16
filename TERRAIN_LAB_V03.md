# Terrain Lab V3 · Floresta de Elyndor

**16/12/2026 · Godot 4.7.2 · integração experimental para revisão**

Abra [project.godot](projeto-eu2d/project.godot) e a [cena V3](projeto-eu2d/tests/elyndor_terrain_lab_v03/elyndor_terrain_lab_v03.tscn). No editor 2D, selecione Player e pressione F para enquadrar o início. Use F6 para jogar. A cena inicial do projeto permanece como estava.

![Painel da floresta no início do V03](terreno/lab_v03/env_a_painel.jpg)

A V3 conserva do [V2](projeto-eu2d/tests/elyndor_terrain_lab_v02/elyndor_terrain_lab_v02.tscn) a câmera de seguimento, o ajuste de zoom em jogo, as guias e os ensaios de locomoção, degraus e plataformas. A composição agora fica salva na cena. O zoom inicial local é 0,375 para leitura das juntas. O V2 continua disponível para comparar densidades, filtros e bordas. A entrega também guarda a versão anterior e sua base [V1](projeto-eu2d/tests/elyndor_terrain_lab_v01/elyndor_terrain_lab_v01.tscn), que só existiam no workspace.

## Floresta fechada · ENV-A

Em F6, pressione **F2**. Desmarque uma camada para ocultá-la. Clique no nome da versão à direita para alternar **CHAT** e **GEMINI**. A troca conserva a visibilidade da camada e as escolhas das outras três. Feche com F2. **H** fecha o painel e alterna as legendas e guias. F2 também funciona com as legendas ocultas. As escolhas de jogo duram até encerrar a sessão.

Para comparar, use **2** e reduza quatro passos de zoom a partir da abertura. Comece com A01 isolada e adicione uma camada por vez. Compare as copas nas rampas e os troncos atrás das plataformas do setor 5. No setor 8, confira o contraste dos inimigos contra as árvores. O céu original continua visível onde não há floresta. A família I, as raízes e os outros objetos da pista são independentes da ENV-A.

| CHAT · setor 2 a 0,275 | GEMINI · mesmo enquadramento |
|---|---|
| ![CHAT nas rampas](terreno/lab_v03/env_a_chat.jpg) | ![GEMINI nas rampas](terreno/lab_v03/env_a_gemini.jpg) |

| Nó em `Ambiente/ENV-A` | Profundidade | Scroll Scale X / Y | Scroll Offset X / Y (u) | Opacidade |
|---|---|---|---|---|
| ENV-A01 | Floresta distante | 0,20 / 0,25 | −1450 / −1054 | 100% |
| ENV-A02 | Árvores colossais distantes | 0,35 / 0,45 | −2270 / −1080 | 79% |
| ENV-A03 | Floresta intermediária | 0,55 / 0,65 | −650 / −1140 | 86% |
| ENV-A04 | Floresta próxima | 0,80 / 0,90 | −1010 / −1220 | 88% |

No editor 2D, selecione o **Parallax2D** do plano. Use **Scroll Offset** para posicionar a arte, **Scroll Scale** para a velocidade, **Transform → Scale** com eixos vinculados para a escala e o alfa de **Visibility → Modulate** para a opacidade. A câmera controla Position em execução. Mantenha a escala própria de cada Sprite2D para conservar o encaixe. Os ícones de olho dos filhos CHAT e GEMINI permitem escolher a arte antes do F6. Deixe apenas uma versão visível por plano. Ao reduzir a escala ou mudar Y, confira de novo os extremos da câmera.

### Preparação das faixas

As oito [texturas de jogo](projeto-eu2d/sprites/environment/ancient_forest/env_a) substituem as cópias estáticas dos dois fundos provisórios só na V03. Os originais ficam em `arte-conceitual` no workspace. O arquivo `ENG 02 CHAT.png` corresponde às árvores colossais de A02. As matrizes recebidas medem 1448 × 1086 px (CHAT) e 2304 × 1728 px (GEMINI), ambas em 4:3 como a referência de 4096 × 3072 px.

O [importador](tools/import_elyndor_env_a.gd) usa um recorte central em altura e reserva a sobra lateral para a transição entre períodos. Remove barras transparentes de A03 GEMINI e A04 CHAT, zera resíduos de alfa até 5/255 e combina as laterais com pesos de alfa. A01 é opaca. A02–A04 têm transparência real. A Godot importa os PNGs sem perdas com filtro linear herdado da cena.

| Faixa | CHAT em px | GEMINI em px |
|---|---|---|
| A01 | 1280 × 720 | 2048 × 1152 |
| A02 | 1408 × 792 | 2176 × 1224 |
| A03 | 1376 × 774 | 2176 × 1224 |
| A04 | 1408 × 792 | 2176 × 1224 |

Cada Sprite2D usa escala uniforme de 4096 dividida pela largura em pixels. A cobertura é **4096 × 2304 u**, com repetição horizontal de 4096 u e sem repetição vertical. A maior vista tem 2844,44 × 1600 u. Os deslocamentos reservam espaço para o movimento vertical dentro dos limites do V03. Para refazer os derivados com as fontes locais, use `& $godot --headless --path projeto-eu2d --script ../tools/import_elyndor_env_a.gd` antes da importação normal. Os arquivos já preparados bastam para jogar.

## Percurso

Use os números de 0 a 9 da fileira superior para mudar de setor e definir o ponto de retorno da sessão. Termine a transposição atual antes de trocar. Use + e − para ajustar a aproximação de 0,225 a 0,65. H alterna as legendas e as guias do setor. F3 ativa os contornos físicos dos módulos, em verde-água para sólidos e dourado para plataformas unidirecionais e vermelho para o alcance máximo dos espinheiros, inclusive em repouso.

| Tecla | Início X em u | Ensaio |
|---|---:|---|
| 0 | 12.240 | Espinheiro permanente à direita. Para o reativo, use 6 e volte à esquerda. |
| 1 | 96 | Clareira, partida, parada, giros em pé e agachado, alternância de caminhada e corrida |
| 2 | 1.632 | Rampas 1:4, 1:2, 1:1, base, topo, mudança de gradiente, crista e vale |
| 3 | 6.880 | Degraus de 4, 12, 16, 24, 32, 42, 56 e 65 u nos dois sentidos |
| 4 | 10.848 | Apoio de 10 u, subida de 96 u com direção e salto junto à face, queda na saída e lábio de estudo |
| 5 | 12.960 | Saltar por baixo das raízes e pousar em cima. Comparar o bloqueio inferior das peças sólidas |
| 6 | 16.160 | [Caverna e tetos](terreno/lab_v03/galeria.jpg), passagem agachada em G011, X 19.008–19.264 |
| 7 | 19.872 | Trilha das raízes, ruína, ressaltos, vegetação e rota elevada opcional |
| 8 | 23.520 | Corteceiro e Lacraia-das-Raízes |
| 9 | 26.592 | Aranha de Musgo e Guardião Ancestral. Usar chutes nos adversários baixos |

## Como construir no editor

1. Para trabalhar livremente, salve uma cópia da cena. Expanda **Terreno**, **Plataformas**, **Tetos** ou **Organicos**. Clique na instância desejada na árvore. Mova com W, duplique com Ctrl+D ou remova com Delete. Arraste outros arquivos de [modules](projeto-eu2d/terrain/v03/modules) para a árvore. As peças levam arte e colisão juntas. O script da pista só controla atalhos e guias.
2. Em **Terreno/Paleta** abra o painel TileMap e escolha uma das oito fontes A–H do [TileSet](projeto-eu2d/terrain/v03/modules.tres). As coleções usam cenas. Pinte a célula de origem e apague com o botão direito. A camada está deslocada em −16, −16 para o centro da célula coincidir com a grade de 32 u. O editor não reserva as células vizinhas cobertas por uma peça grande. Um piso A ocupa quatro colunas. Evite pintar sobre as instâncias já presentes.
3. Use **Organicos/PaletaOrganica** para pintar H separadamente e **FundoMineral/Preenchimento** para os tiles B003–006 de 128 u. Conserve a escala 0,25 desta última camada. A faixa de preenchimento recortada sob cada cota fica em FundoMineral. Ao mover um trecho inteiro, selecione também as bases correspondentes. B e H são visuais.
4. O pivô de A marca o apoio esquerdo, com 13 u de franja acima. D e E usam o canto superior esquerdo da caixa física. Uma D001 em (0, −32) liga (0, 0) a (128, −32). Uma E009 em (0, −32) eleva o piso 32 u em X 32. F marca o apoio superior. Para alturas fora da grade, use Transform no Inspetor. Em [sources.json](projeto-eu2d/terrain/v03/sources.json) constam fontes, caixas e perfis de D em diante.
5. Para ajustar uma colisão em todas as ocorrências, abra a cena da peça e edite o CollisionPolygon2D. Para uma variante isolada, salve a peça com outro nome e instancie a cópia. Em uma instância da pista, a opção de filhos editáveis também permite inspecionar os polígonos. Confira a junta com F3 e teste nos dois sentidos. As raízes H não devem bloquear o jogador.
6. Os marcadores P1–P9 em Ensaios são destinos dos atalhos. Mantenha espaço para a cápsula. Ao ampliar a pista além de 29.568 u, ajuste também os limites da Camera2D e o fundo.

## Espinheiros vivos

Em **Armadilhas**, selecione a instância para mover, duplicar e configurar dano, invulnerabilidade e impulso. As raízes ficam no centro inferior da arte, com a origem sobre o piso. As sete imagens RGBA têm 544 × 192 px, pivô (272, 176) e escala 0,25. A largura útil é de aproximadamente 128 u.

- [Permanente](projeto-eu2d/hazards/permanent_thorns.tscn) em X 12.620. Aproxime-se pela direita ou esquerda, salte ou permaneça em contato. Usa o mesmo processamento de DamageHit e CombatHurtbox do espeto original. Os valores iniciais são 25 HP e 0,5 s de invulnerabilidade.
- [Reativo](projeto-eu2d/hazards/reactive_thorns.tscn) em X 15.960, entre a última plataforma suspensa e a galeria. Entre no sensor e recue para testar a esquiva. A sequência iniciada se completa mesmo se o jogador sair. Os seis quadros mostram repouso, aviso colorido (0,65 s no V3), projeção (0,12 s), ataque (0,26 s), retração (0,16 s) e recuperação (1,2 s). Só o quarto quadro causa dano. Se o jogador continuar no sensor, outro ciclo começa após a recuperação.
- Abra a cena correspondente para editar DamageArea/Thorns. No reativo, DetectionArea/Range controla a proximidade e o Inspetor da raiz controla tempos e cor. Sensor e dano são áreas independentes sem bloqueio físico. O grupo de risco só interfere na transposição quando a área monitora contatos.

### Calibração do reativo no V3

Use 6 e corra à esquerda desde o marcador. Para repetir, saia do sensor e aguarde o repouso. No Inspector, selecione **Armadilhas/EspinheiroReativo → Ciclo**. Os tempos em segundos são Warning Time (aviso), Extension Time (projeção), Strike Time (exposição com dano), Retraction Time (retração) e Rest Time (recuperação). O aviso de 0,65 s foi salvo na instância do V3. A cena reutilizável conserva o padrão de 0,32 s para outros mapas.

A partir da detecção, o centro de Frank precisa avançar 124 u de meio sensor, 64 u de meia largura visual e dois raios de 19 u da área vulnerável. São 226 u a 400 u/s, ou 0,565 s em corrida estabilizada. O aviso inclui 0,085 s de margem antes de projetar. A exposição só começa após mais 0,12 s. Partir parado já dentro do sensor reduz a folga.

O teste thorns_test.gd a 60 Hz parte a 200 u do centro e cruza nos dois sentidos. A corrida atingiu 400 u/s na detecção, com 43,7 u de folga observada no primeiro quadro de projeção e zero dano. A caminhada a 200 u/s recebeu 25 HP de dano em cada sentido. A folga medida inclui a discretização dos contatos e das fases. O controlador e o Input Map desta versão não oferecem dash, portanto essa modalidade ficou sem teste.

## Grandes formações em teste

**FormacoesI_Provisorias** contém doze instâncias de fundo editáveis. Para pintar mais, selecione **PaletaI** dentro desse grupo e escolha a peça na [paleta provisória](projeto-eu2d/terrain/v03/provisional_i/formations.tres). Para posicionar livremente, arraste uma das [cenas I001–I012](projeto-eu2d/terrain/v03/modules/I_provisoria) para o grupo. O pivô fica na base da silhueta. Oculte o grupo para comparar a leitura da rota. Os arcos, penhascos e demais massas são decorativos e não oferecem apoio.

A [preparação offline](tools/import_elyndor_thorns.py) recebe a pasta com as duas artes aprovadas dos espinheiros e lê as fontes de I indicadas em sources.json. A remoção de branco nas cópias JPEG pode exigir revisão de franjas. As fontes originais ficam no workspace. As texturas de jogo são distribuídas prontas.

## Inventário e critérios

| Família | Integração |
|---|---|
| A · 8 | Superfícies aprovadas do catálogo existente a 4 px/u, Linear. A001 com extensão dupla tem o mesmo SHA-256 da fonte aprovada. A005 JPEG encontrado entre os B foi descartado da seleção. |
| B · 12 e C · 12 | Preenchimentos com as variantes Terra e paredes com compensação da face. Preservados os recursos ABC. |
| D · 26 | Pranchas de ensaio, D-S01 v02. Perfil físico por segmento, incluindo as transições. A sondagem distingue inclinação de borda. O alcance de encaixe acompanha o avanço horizontal nas rampas marcadas e na saída para A. A fase principal continua inalterada. |
| E · 28 | Quinas internas e externas, degraus, apoio estreito e lábio E028. E029 e E030 reutilizam B001 e B002. Os perfis de E-S04 e E-S05 foram medidos separadamente apesar da arte quase idêntica. |
| F · 14 | Os arquivos F001 a F004 representam quatro pranchas. F001–007 permitem passagem por baixo. F008–014 são sólidos. Nenhum comando novo para descer através da plataforma. |
| G · 14 | Tetos pelos guias, saliência, entrada, saída, galeria, reentrância, cavidade e formação suspensa. Corrigido o sentido de G-S01 no derivado. Contornos compostos aproximados por amostragem da silhueta. |
| H · 10 | Raízes, musgo, seixos, rochas, fissura, terra e folhas sem colisão. Uma única versão de H-S01 na paleta. |
| I · 12 | **Provisória, sem revisão artística.** [Galeria de referência](projeto-eu2d/tests/elyndor_terrain_lab_v03/familia_i_provisoria.tscn) acima da pista, em Y −2.200. I008 v02 como amostra. Fundos JPEG preservados na galeria. Derivados transparentes no cenário e em paleta experimental separada, sem colisão. |

O [importador offline](tools/import_elyndor_v3.py) requer as fontes locais, o atlas HTML v1.7, Python, Pillow, NumPy e OpenCV. Os derivados e as cenas são autônomos. Não execute o importador para editar o mapa. Ele refaz as texturas e os recursos de animação. Preserva os originais e não grava a composição da pista.

## Animação e combate

A [variante de teste](projeto-eu2d/player/PlayerTransitions.tscn) herda o Player existente. A [camada visual](projeto-eu2d/player/locomotion_transitions.gd) usa 66 quadros em dez atlas, canvas de 512 × 512, pivô (256, 448), escala 0,515. A base mantém os tempos de contato, stamina, caixas de dano e comandos. Aceleração e giro de corrida acompanham o tempo físico de partida. Saída do piso, transposição, salto, dano e ataque interrompem a camada.

| Estado em teste | Quadros por sequência |
|---|---:|
| walk_start, walk_stop, walk_to_run, run_to_walk | 6 |
| idle_turn, walk_turn, run_turn | 8 |
| crouch_turn, crouch_walk_start, crouch_walk_stop | 6 |

As dez folhas novas ainda precisam de avaliação visual em movimento, inclusive lateralidade, deslizamento das solas e ligação com a passada seguinte. Para ensaiar em outro mapa, instancie PlayerTransitions. O Player das fases anteriores conserva as animações aprovadas.

As doze folhas de aterrissagem, recuperação e queda controlada continuam com estado **Folha local** no checklist. Mantidos land, a queda por gravidade, os passos existentes e a escalada assistida. Ledge Grab está pendente de implementação e só há uma pose local de suspensão. E028 serve para avaliar a geometria. Escalada livre, novas armas e conversão 3D permanecem fora da entrega.

As 17 fontes da Aranha coincidiram com o manifesto por SHA-256. A Lacraia já possui os clipes de locomoção, giro, ataque, recuperação, dano e morte. As pranchas e poses-chave locais não justificam duplicar esses atlas. Reutilizadas as quatro cenas de inimigos existentes com IA e combate. O teste do Corteceiro agora lê a posição da armadilha editável em TestLevel e faz a corrida no lado livre.

## Validação e limites

### Ensaio da ENV-A

Na Godot 4.7.2, o editor carregou os quatro planos com os deslocamentos salvos. O [teste da floresta](projeto-eu2d/tests/elyndor_terrain_lab_v03/env_a_test.gd) verificou os controles, as velocidades, as proporções e a cobertura em 576 vistas por execução, sem falhas em modo headless e em OpenGL Compatibility. São 18 níveis de zoom, duas versões e 16 posições por combinação. A câmera visita os quatro cantos e passa por três posições em torno da primeira emenda de cada plano. Em modo gráfico, o teste procura o céu de diagnóstico nas linhas superior, central e inferior com a pista oculta.

As capturas em Forward+ (D3D12) mostram o percurso com a pista ativa, incluindo [corrida e salto na rampa](terreno/lab_v03/env_a_salto.jpg). CHAT mantém mais névoa visível no setor 2. GEMINI escurece os troncos atrás do jogador. A repetição das silhuetas e o contraste nas combinações mistas ainda dependem de revisão artística. Permanecem os cortes anteriores no topo da raiz da clareira e no preenchimento mineral em vistas abertas. O [registro anterior da trilha](terreno/lab_v03/trilha.jpg) continua disponível.

O teste geral V03, os espinheiros com as formações I e as 1382 verificações de Terrain Traversal passaram. Para repetir o ensaio gráfico da floresta, execute na raiz depois de importar o projeto.

```powershell
& $godot --rendering-method gl_compatibility --resolution 640x360 --fixed-fps 60 --path projeto-eu2d --script res://tests/elyndor_terrain_lab_v03/env_a_test.gd
```

### Espinheiros e formações

- Após integrar os espinheiros e as doze formações, o [teste específico](projeto-eu2d/tests/elyndor_terrain_lab_v03/thorns_test.gd) confirmou contato, aviso seguro, esquiva, ataque, retorno, paleta e ausência de colisões na decoração. Regressões V3, Terrain Traversal e Corteceiro sem falhas. Para repetir, use o comando abaixo com thorns_test.gd no lugar de verify.gd.

### Registro da montagem inicial anterior aos espinheiros

- Importação limpa e abertura no editor da Godot 4.7.2. Antes de F6 foram encontrados 837 Sprite2D, 322 CollisionPolygon2D e oito fontes de cenas. Seleção, duplicação e deslocamento de D001 conferidos em uma cópia. Pintura e remoção por TileMapLayer testadas. As capturas desta página são de execução em OpenGL Compatibility.
- [Teste da V3](projeto-eu2d/tests/elyndor_terrain_lab_v03/verify.gd) a 60 Hz, zero falhas. Dez transições, interrupção por salto e ataque, [rampas](terreno/lab_v03/rampas.jpg) de X 1.680 a 6.580 e volta em três modos, zero quadros sem apoio ou transposição indevida. Custo de corrida zerado somente no teste prolongado. Degraus nos dois sentidos, apoio estreito, subida de 96 u, pouso unilateral, impacto inferior sólido, galeria, trecho agachado, percurso natural e quatro vitórias com 60 HP restantes.
- V1, V2, ABC, Auto Step-Up, combate do protagonista e Corteceiro passaram. Terrain Traversal passou em 1.382 verificações, Aranha em 276 e Lacraia em 180 de base e 107 de combate.
- Restam revisão visual das juntas, densidade e repetição mineral, encaixes das quinas e raízes, folgas nos tetos compostos e leitura das solas a 45°. A validação cobre a montagem testada. Outras combinações de módulos, patrulha em declives, balanceamento e aprovação final de arte continuam abertos.

Para repetir na raiz, com o executável console da Godot em `$godot` no PowerShell, execute

```powershell
& $godot --headless --path projeto-eu2d --import
& $godot --headless --fixed-fps 60 --path projeto-eu2d --script res://tests/elyndor_terrain_lab_v03/verify.gd
```
