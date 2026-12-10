# ENVIRONMENT_SPEC — Escala, composição e fundos

**Projeto** — ProjetoEU2d · **Versão** — 1.1 · 10/12/2026\
**Escopo** — Direção visual e escala de produção para a Floresta de Elyndor: Raízes Esquecidas. O protótipo contém fundo plano, chão, uma plataforma sólida, três dummies, uma armadilha de espinhos e uma árvore humanoide. Consulte [TILESET_SPEC.md](TILESET_SPEC.md) para a grade e [LEVEL_DESIGN_SPEC.md](LEVEL_DESIGN_SPEC.md) para as folgas jogáveis.

## Escala vigente e medição dos recursos

Motor local Godot 4.7.2 stable oficial. O jogo usa 640 × 360 px lógicos, 16:9, janela inicial de 1280 × 720 px e mínima de 640 × 360 px. O stretch `canvas_items` com `keep` e escala fracionária renderiza à resolução útil da janela. Em 0,5× de zoom, uma vista mede 1280 × 720 u. Na janela inicial, o fator tela/lógico é 2. A densidade ambiental é definida por família de recurso e está em validação. No terreno, a proposta inicial é de 1 texel/u, com 2 texels por px lógico e correspondência nominal de 1:1 na janela inicial. O renderizador configurado é Forward+ com D3D12 no Windows, teto de 60 FPS, VSync padrão e sem snapping global. O projeto usa Nearest por padrão. Protagonista, árvore, dummies e espinhos sobrescrevem para Linear. Os PNGs ativos amostrados importam sem perdas e sem mipmaps.

A caixa de silhueta foi medida nos PNGs com **alfa ≥128** e limites finais exclusivos. A tabela converte o primeiro quadro de cada pose de referência pela escala aplicada pelo nó visual e pelo zoom. As raízes dos personagens e da armadilha estão em escala unitária. O tamanho de cada canvas inclui transparência.

| Recurso | Arquivo ou quadro ativo e caixa ocupada em px | Transformação visual local | Silhueta no mundo (L × A) | Aparência lógica (L × A) |
|---|---|---|---:|---:|
| Protagonista em pé | 512 × 512, caixa (229, 128) a (292, 448) → 63 × 320 | `AnimatedSprite2D` centrado, origem nos pés, offset (0, −192) e escala 0,515 em execução. O preset legado da cena usa 0,24 e posição (0, −84). | 32,45 × 164,80 u | 16,22 × 82,40 px |
| Protagonista agachado | 512 × 512, primeiro `crouch_idle` tem 126 × 188 | Mesmo pivô (256, 448) e escala 0,515. | 64,89 × 96,82 u | 32,45 × 48,41 px |
| Árvore em idle | 1264 × 1264, caixa (502, 162) a (776, 1106) → 274 × 944 | Sprite centrado, offset (0, −474), escala 217/944. Nas outras sequências, calibra pela altura de referência da folha. | 62,99 × 217 u | 31,49 × 108,50 px |
| Dummy parado (3 instâncias) | 512 × 512, caixa (210, 129) a (302, 448) → 92 × 319 | Sprite sem centralização, offset (−256, −448), escala 0,515. | 47,38 × 164,29 u | 23,69 × 82,14 px |
| Espinhos | PNG 2172 × 724, região (526, 240, 1130, 304), silhueta 1121 × 298 | Sprite sem centralização, offset (−565, −301) na região, escala 0,11. | 123,31 × 32,78 u | 61,66 × 16,39 px |

A altura neutra ocupa ≈23% da área útil para o protagonista e ≈30% para a árvore. Na janela inicial, as silhuetas medem em tela aproximadamente o mesmo número de pixels físicos que medem em unidades de mundo. A densidade dos quadros ativos ilustrados varia com o recurso: ≈1,94 texel/u no protagonista e no dummy, 4,35 em idle da árvore e 9,09 nos espinhos. São referências de escala visual ao lado do cenário. Essas densidades descrevem os arquivos dos atores e da armadilha. O cenário usa densidades próprias, preservando as escalas e âncoras dos recursos existentes.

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
| Espinhos | Sete polígonos de dano de 9,6 × 17 u cada. Centros X em −49,3 / −32,9 / −16,5 / −0,4 / 15,8 / 32 / 48,5, com Y = −24,1 u. Envelope total de X −54,1 a +53,3 e Y −32,6 a −15,6 u. Base de madeira decorativa. A cena versionada instancia a armadilha em (−180, 0). A cópia local a oculta visualmente. Sua área de dano continua configurada. |

## Câmera, HUD e composição de salas

Na cena principal, a câmera roda em física após o jogador, com offset de enquadramento de (0, −120) u em relação aos pés, sem look-ahead. A zona morta efetiva é **±240 u em X e ±160 u em Y**. Em px lógicos ela mede **240 × 160**, com X de 200 a 440 e Y de 100 a 260 para o ponto acompanhado. Se ele estiver centrado, os pés ficam em Y ≈240 px. A câmera persegue só o excedente de cada eixo, com amortecimento exponencial de 11 s⁻¹ em X e 12 s⁻¹ em Y. Ao ultrapassar a zona num salto ou queda, o centro passa a seguir suavemente. Da zona central, uma subida de 142 u cabe na meia-altura de 160 u. Durante a morte, X fica fixo e o seguimento vertical continua. `CombatHealth.respawned` chama `snap_to_target()`, que reposiciona imediatamente. A cena limita a vista em X de −900 a 1500 e Y de −640 a 320, com centro limitado a X de −260 a 860 e Y de −280 a −40. Se um eixo de novo mapa for menor que a vista, o script centraliza o eixo.

O HUD fica no `CanvasLayer` 10. Vida em (12, 12) com 112 × 16 px. Stamina em (12, 31) com 86 × 10 px. Manter livre de informação decisiva a caixa de união aproximada de X = 12 a 124 e Y = 12 a 41 px lógicos. A moldura segura do HUD tem 12 px nos quatro lados. Para obstáculos, inícios de saltos e sinais narrativos do cenário, usar inicialmente 24–32 px lógicos de respiro nas margens (48–64 u) sempre que a jogabilidade permitir. [UI_SPEC.md](UI_SPEC.md)

- **Salas e travessia.** Fornecer cobertura apresentável de pelo menos 1280 × 720 u por enquadramento. Para a primeira fase, partir de uma proposta de 960 u de cobertura vertical, com folga acima dos patamares e abaixo do piso. Um salto deve mostrar borda de saída, espaço livre e destino antes da decolagem. Evitar que um corte do fundo ou do primeiro plano pareça um degrau real.
- **Combate e perigos.** Preferir arenas simples de 640–896 u de largura para uma árvore, revelando o oponente e a zona de recuo antes do contato. Expor espinhos e destino de salto com pelo menos 96 u livres na aproximação. Conferir aproximações pela esquerda e pela direita, incluindo a câmera presa aos limites. Manter os ataques, pés e trajetórias legíveis contra o fundo.
- **Composição.** Relacionar estruturas e passagens ao corpo em pé (168 u) e à árvore (212 u). Separar superfície jogável e fundo com contraste de valor, contorno e textura. Manter bordas físicas consistentes de um material para outro. Reduzir detalhe e contraste nas camadas distantes, especialmente atrás de protagonistas escuros ou sob o HUD.
- **Limites e saídas.** Cada mapa futuro define seu `level_bounds` global. Preencher até as extremidades da vista na entrada, saída, no ponto mais alto e nas quedas, com arte ou fechamento visual. Fazer o bloqueio jogável com geometria própria. Reservar área limpa para a chegada e para o reposicionamento de câmera em futuras ligações.

## Fundos e parallax

A névoa e as copas dão profundidade, enquanto monólitos, arcos e árvores monumentais marcam trechos específicos. Usar uma base opaca que cubra toda a vista, sobreposta por planos PNG RGBA. As dimensões do levantamento (640 × 360 px fixos e faixas de 768 × 448 a 1024 × 480 px a 0,5 texel/u) servem como opções econômicas para fundos suaves ou repetíveis. Para alcançar a profundidade e a variedade do conceito, avaliar a combinação abaixo.

Em painéis sem repetição, a dimensão mínima estimada em texels é **d × (1280 + |sX| × ΔX)** por **d × (720 + |sY| × ΔY)**. A densidade é d em texels/u e Δ representa o curso efetivo do centro da câmera na área coberta, com scroll s. Arredondar para cima e acrescentar sangria. Para 5248 × 960 u, o curso total é ΔX = 3968 u e ΔY = 240 u. Para painéis, a tabela usa como ponto de partida setores com curso de até 1280 u em X e 240 u em Y. Recalcular se os limites, a ancoragem ou os trechos mudarem.

| Plano | Densidade candidata | Scroll X / Y | Formato de partida e uso |
|---|---:|---:|---|
| Atmosfera fixa | Definida em px de tela | 0 / 0 | 1280 × 720 px opacos em Linear para gradiente e cor, preenchendo toda a área útil. Comparar com 640 × 360 para uma base mais econômica. |
| Floresta distante | 0,5 texel/u | 0,15 / 0,10 | 1024 × 416 px cobrem a faixa inteira estimada com sangria. Pode ser contínua e repetível quando composta de silhuetas pouco reconhecíveis. |
| Árvores monumentais | 0,75 texel/u | 0,25 / 0,15 | Faixa de até 1792 × 640 px para a cobertura total estimada, ou troncos e copas independentes ancorados em vistas específicas. |
| Ruínas distantes | 0,75 texel/u | 0,30 / 0,18 | Painéis de cerca de 1344 × 640 px por setor nas condições acima, sobre a floresta distante. Localizar silhuetas reconhecíveis junto aos marcos do percurso. |
| Vegetação intermediária | 0,75 texel/u | 0,40 / 0,22 | Painéis de 1408 × 640 px por setor, com grupos avulsos para variar intervalos e preencher junções. |
| Vegetação próxima | 1 texel/u | 0,65 / 0,40 | Painéis de 2176 × 896 px por setor como referência de cobertura. Preferir grupos de raízes e vegetação independentes quando transparentes na maior parte da área. |
| Névoa em vários planos | 0,5–0,75 texel/u | Segue a profundidade | Faixas difusas contínuas nos planos distantes e manchas avulsas próximas. Presença alta ao longe e baixa nas zonas jogáveis. |
| Primeiro plano decorativo | 1–2 texels/u | 1,10 / 0,90 como ponto de partida | Folhagem e silhuetas soltas nas margens do quadro. Dimensionar por peça e preservar áreas claras ao redor dos pés, perigos e golpes. |

- Usar `Parallax2D` por plano móvel. Ancorar a faixa repetível no topo esquerdo e aplicar escala de **1/d** ao sprite. Com o nó de parallax em escala unitária, propor `repeat_size.x` igual à largura do período renderizado em u. Usar repetição vertical zero como referência para este percurso e ajustar origens pelos extremos reais da câmera. [Godot 4.7 — Parallax2D](https://docs.godotengine.org/en/4.7/classes/class_parallax2d.html) · [Godot 4.7 — parallax 2D](https://docs.godotengine.org/en/4.7/tutorials/2d/2d_parallax.html)
- Nas faixas, casar luminância, alfa, horizonte e formas de ponta a ponta. Conferir três cópias consecutivas e ida e volta em movimento. Nos painéis com marcos, prever 32–64 px de sobreposição de partida para transição sem salto de valor. Os módulos decorativos podem se sobrepor com transparência real. Distribuir landmarks distintos entre chegada, ruínas, santuário e mirante.
- Começar a avaliação com Linear para névoa, fundos pictóricos e volumes ilustrados. Comparar Nearest nas peças em pixel art deliberada. Manter exportação sem perdas, cobertura opaca nos extremos da câmera e inspeção de costura, halos, repetição e leitura na área útil inicial e em fullscreen. As medidas e velocidades são hipóteses para revisar depois do blockout.

## Vegetação, estruturas e decorações independentes

Exportar PNGs separados por objeto com alfa real, mantendo proporções e registrando a densidade por peça. As medidas abaixo descrevem o volume esperado em u, a partir das faixas de arquivo do levantamento a 0,5 texel/u. Converter cada eixo por d texels/u no momento de exportar. Candidatos para objetos próximos usam 1–2 texels/u. Registrar tamanho e ponto de ancoragem em pixels no manifesto de cada lote. Para objetos apoiados, usar centro da base como âncora, com a linha de contato anotada no canvas. Em objetos suspensos, marcar o ponto de fixação na parede ou teto. A sobreposição entre copas e ruínas é aceitável em camadas de fundo. No primeiro plano, abrir a silhueta nas regiões em que jogador, inimigos, tetos e obstáculos precisam ser lidos.

| Família | Caixa de mundo proposta (L × A) | Ancoragem e uso |
|---|---|---|
| Árvores de cenário | 128–320 × 256–480 u | Centro da base do tronco. Copa pode ultrapassar a malha e sobrepor planos de fundo. |
| Arbustos e vegetação baixa | 32–128 × 24–96 u | Centro inferior, variações de forma e densidade. |
| Raízes e galhos | 64–256 × 32–144 u | Centro de contato ou encaixe lateral. Definir collider próprio quando forem apoio, teto ou parede. |
| Pedras e cogumelos | 16–96 × 16–96 u | Base, preferir grupos de alturas diferentes. |
| Ruínas, portais e arcos | 128–384 × 160–448 u | Base no eixo principal. Dimensionar o vão livre pelas cápsulas. Se atravessável a pé, abertura de pelo menos 96 × 192 u na proposta. |
| Elementos de primeiro plano | 96–320 × 128–384 u | Apoio de base ou suspensão, com oclusão limitada às margens e passagens ornamentais. |

Separar por `z_index`: fundos, decoração atrás do cenário, terreno, elementos interativos e atores, decoração à frente e HUD. Apoiadores sólidos compartilham camada física 1 e colisor alinhado à face relevante. Objetos interativos usam cena própria e área de interação futura. Decoração puramente visual permanece sem colisor. Variar silhueta e ritmo de repetição, conservando o material, a luz principal e o tipo de ancoragem aprovados. [TILESET_SPEC.md](TILESET_SPEC.md)

## Direção artística aprovada

**Floresta de Elyndor: Raízes Esquecidas**, Região I, é uma floresta ancestral de um universo fragmentado. A linguagem pictórica híbrida combina pixel art semirrealista detalhada e ilustração 2D. A [primeira arte conceitual aprovada](arte-conceitual/cenarios/ancient_forest/elyndor_concept_v01.png) orienta texturas, paleta, luz, vegetação, arquitetura, composição e convivência com o protagonista e a árvore. O layout, as medidas espaciais, o portal, os inimigos e o HUD desenhados no quadro são ilustrativos. As decisões e a paleta completa permanecem no [ART_DIRECTION_SPEC.md](ART_DIRECTION_SPEC.md).

| Elemento | Diretriz para produção |
|---|---|
| Materiais | Solo orgânico escuro em estratos (#53463A), rocha fraturada (#80796A), raízes, madeira envelhecida e pedra ancestral. Contatos jogáveis reconhecíveis pela silhueta da superfície e pelo material. |
| Paleta e saturação | Verdes ancestrais, musgo (#74835A), oliva e minerais. Névoa azul-esverdeada (#406B65, #94ADA7). Saturação seletiva, moderada no cenário, baixa no fundo e reservada para focos luminosos, outonais e dimensionais. |
| Luz, temperatura e contraste | Amanhecer nebuloso com luz difusa fria e feixes dourados localizados (#E0C28A). Sombras suaves, abertura luminosa em clareiras, cavernas escuras e zonas de descanso ligeiramente quentes. Reforçar valor e contorno de apoio, inimigos e perigos. |
| Arquitetura ancestral | Blocos megalíticos, arcos, monólitos e inscrições geométricas desconhecidas. Desgaste e natureza dominam as superfícies, com leitura preservada dos vestígios. |
| Vegetação | Árvores monumentais, copas, raízes expostas, samambaias, musgos e vegetação de densidade variável. Respiros na chegada, nas arenas e no mirante. |
| Composição e profundidade | Vista lateral. Detalhamento seletivo em marcos e materiais próximos, redução de frequência, contraste e saturação ao longe. Manter personagem escuro, adversários e HUD legíveis contra a mata. |
| Atmosfera | Mistério, melancolia e descoberta. Névoa em várias profundidades, feixes moderados, vento vegetal e folhas, poeira e insetos discretos. Esporos e distorções dimensionais intensos apenas em pontos narrativos. |

## Portal dimensional

DA-038 prevê destruição após a chegada, com vestígios permanentes na clareira inicial. Reservar espaço no cenário para quatro estados futuros.

| Estado | Função visual a estudar |
|---|---|
| Ativo | Estrutura megalítica com energia dimensional visível durante a chegada. |
| Instável | Mudança localizada na energia e nas rachaduras, preparando a ruptura. |
| Em destruição | Separação temporária da estrutura, dos fragmentos, das partículas e da contribuição de luz. |
| Destruído | Vestígio legível como antigo portal, sem função de travessia prevista para o início. Integrar pedra danificada, musgo e raízes ao espaço seguro. |

Planejar estrutura, energia, rachaduras, fragmentos de pedra, partículas, iluminação e som como recursos independentes conforme a sequência exigir. Aparência final, dimensões, quantidade de quadros, duração, gatilho, cronologia cinematográfica, efeitos e integração física e técnica ficam para a etapa do portal. No blockout, reservar volume, posição e espaço de passagem e representar apenas o vestígio com geometria simples.

## Integração técnica de referência

- **Personagens e HUD.** Usar os sprites, animações, pivôs, escala e filtragem atuais. O protagonismo visual depende do contraste do cenário com a silhueta e da reserva de HUD de X = 12–124 e Y = 12–41 px lógicos. [DISPLAY_SPEC.md](DISPLAY_SPEC.md) · [UI_SPEC.md](UI_SPEC.md)
- **Terreno e apoio.** Célula física de 32 u. Recomenda-se ensaiar 32 px/célula e Linear, comparando 16 e 64 px antes da escolha de produção. As 47 máscaras e as quatro peças one-way mantêm perfis físicos legíveis. [TILESET_SPEC.md](TILESET_SPEC.md)
- **Jogabilidade.** Usar as métricas de cápsula, salto, agachamento, combate e stamina para dispor terreno e zonas seguras. O dano usa hurtboxes na camada 2 e o apoio usa corpos na camada 1. Manter espinhos visíveis, saídas caminháveis e profundidade com cobertura até os limites da câmera. [LEVEL_DESIGN_SPEC.md](LEVEL_DESIGN_SPEC.md) · [STAMINA_SPEC.md](STAMINA_SPEC.md)
