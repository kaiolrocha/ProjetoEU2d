# DISPLAY_SPEC — Exibição e câmera

**Projeto** — ProjetoEU2d  
**Versão** — 1.4\
**Motor verificado** — Godot 4.7.2  
**Documentos complementares** — [ANIMATION_SPEC.md](ANIMATION_SPEC.md), [UI_SPEC.md](UI_SPEC.md)

> Consultar antes de produzir mapas, tilesets, fundos, cenários e novos recursos gráficos. Compor cada trecho jogável no enquadramento desta especificação e preservar as medidas físicas do mundo.

## 1. Área útil e apresentação

| Parâmetro | Padrão |
|---|---|
| Área lógica | 640 × 360, horizontal, 16:9 |
| Janela independente | Área cliente inicial de 1280 × 720 px, redimensionável e centralizada na tela principal quando gerenciada pelo projeto |
| Área cliente mínima | 640 × 360 px |
| Stretch | `canvas_items`, aspecto `keep`, escala `fractional` |
| Tela cheia | F11, `Window.MODE_FULLSCREEN` |
| Taxa de quadros | Teto de 60 FPS com VSync. Física à taxa já usada pelo projeto de 60 passos/s |
| Renderizador | Forward+, driver D3D12 no Windows |
| Amostragem | Nearest por padrão de projeto e no HUD. Linear nos sprites ilustrados atuais. PNG sem perdas e sem mipmaps nos recursos amostrados |
| Pixel snapping | Desativado para transformações e vértices. Suavização da câmera em coordenadas contínuas |

A área lógica fixa e o zoom uniforme de **0,5×** exibem **1280 × 720 unidades de mundo**. O protagonista ocupa cerca de **23%** da altura útil e a árvore, **30%**. Na janela inicial, essas proporções correspondem a cerca de 165 e 217 pixels físicos, respectivamente. Isso mantém a leitura das silhuetas e deixa espaço para plataformas, a trajetória do salto e a aproximação dos inimigos.

A v1.0 rasterizava tudo em 640 × 360 antes de ampliar o quadro. A redução eliminava detalhes das ilustrações e o filtro Nearest realçava os degraus dos contornos. A v1.1 usa `canvas_items` para desenhar diretamente na resolução útil da janela. O filtro Linear do protagonista, dummies, árvore e espinhos preserva transições de borda mais suaves nas escalas atuais. [Godot — Stretch Mode](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html#stretch-mode)

### Projeção para a tela

A escala fracionária usa o maior retângulo em 16:9 que cabe na área cliente. As barras preenchem a diferença de proporção. No modo janela e na prévia incorporada, a área útil desconta as decorações, a barra de ferramentas e o espaço reservado pelo sistema. As medidas abaixo são estimativas em pixels físicos, sujeitas ao arredondamento do motor. [Godot — Stretch Scale Mode](https://docs.godotengine.org/en/4.7/tutorials/rendering/multiple_resolutions.html#stretch-scale-mode)

| Área disponível | Fator | Imagem útil | Barras por lado |
|---|---:|---:|---|
| 1280 × 720 | 2× | 1280 × 720 | 0 |
| 1366 × 768 | ≈ 2,13× | ≈ 1365 × 768 | Até 1 px no total pelo arredondamento |
| 1656 × 932 (exemplo de prévia) | ≈ 2,59× | ≈ 1656 × 932 | Até 1 px no total pelo arredondamento |
| 1920 × 1080 | 3× | 1920 × 1080 | 0 |
| 2560 × 1440 | 4× | 2560 × 1440 | 0 |
| 3840 × 2160 | 6× | 3840 × 2160 | 0 |
| 2560 × 1080 (ultrawide) | 3× | 1920 × 1080 | 320 px nos lados |

A v1.3 usa escala fracionária para que tamanhos intermediários aproveitem a janela mantendo o campo de visão. Na prévia incorporada, o menu da barra do jogo deve estar em **Keep Aspect Ratio** para redimensionar o espaço da prévia em 16:9. A área útil continua abaixo da barra do editor. Para testar F11, desativar **Embed Game on Next Play** e iniciar novamente em janela independente. Em telas com pouca área útil, as decorações e a barra de tarefas podem impedir que o cliente inicial de 1280 × 720 caiba por inteiro. [Godot — Game embedding](https://docs.godotengine.org/en/4.7/tutorials/editor/game_embedding.html)

## 2. Medidas dos recursos ativos

Silhuetas medidas no primeiro quadro de `idle` com alfa ≥ 128. A unidade de mundo é a unidade 2D usada pelos colisores do nível. No zoom inicial, **2 unidades de mundo equivalem a 1 px lógico**. Na janela inicial de 1280 × 720, cada pixel lógico cobre 2 × 2 pixels físicos que o canvas pode renderizar individualmente.

| Recurso | Canvas e silhueta na textura (L × A) | Transformação visual | Silhueta no mundo (L × A) | Colisor em repouso |
|---|---|---:|---|---|
| Protagonista | 512 × 512, 63 × 320 px | 0,515× | ≈ 32 × 165 | Cápsula 38 × 168 em pé e 38 × 106 agachado |
| Dummy | 512 × 512, 92 × 319 px | 0,515× | ≈ 47 × 164 | Retângulo 44 × 152 |
| Árvore humanoide | 1264 × 1264, 274 × 944 px | 217/944 ≈ 0,230× em idle | ≈ 63 × 217 | Cápsula 48 × 212 |
| Espinhos | PNG 2172 × 724, região 1130 × 304, silhueta 1121 × 298 px | 0,11× | ≈ 123 × 33 | Sete polígonos convexos |

- Protagonista e dummy usam pivô de pés (256, 448). Os quadros ativos do jogador são PNGs de 512 × 512 px. As folhas de walk, corrida, socos e partes do salto usam células de 443 × 443 px ou 440 × 440 px, conforme a folha. Idle e hurt usam células de 627 × 627 e 543 × 724 px. As regiões legadas de `SpriteFrames` incluem 362 × 724 para ataque, 360 × 720 para agachamento e cerca de 310,29 × 724 para salto e queda.
- A árvore usa recortes derivados de folhas de espaçamento irregular, com canvases entre 704 × 704 e 1576 × 1576 px. A escala muda por folha de acordo com a referência de 217 unidades. Preservar os pivôs e os critérios de recorte do [ANIMATION_SPEC.md](ANIMATION_SPEC.md) e do [STATUS.md](STATUS.md).
- Caminhada e corrida do jogador usam 200 e 400 unidades/s, respectivamente. A caminhada agachada usa 90 u/s. O impulso vertical de −520 u/s e a gravidade padrão de 980 u/s² resultam em 138 u no modelo contínuo e 142,3 u no modelo discreto a 60 Hz do [LEVEL_DESIGN_SPEC.md](LEVEL_DESIGN_SPEC.md). Na cena atual existe uma plataforma sólida centrada 100 u acima do chão. Seu topo físico fica em Y = −110 u e o visual em Y = −112 u.
- A hitbox do jogador chega a 76 unidades do eixo dos pés. A da árvore chega a 109 unidades (centro a 65 u do eixo e meia largura de 44 u), com início de ataque a até 78 u e detecção a 200 u. O valor de 78 u vem do override de `tree_enemy.tscn`. O campo útil de 1280 unidades oferece distância para ler uma aproximação sem ocupar a maior parte da altura com o corpo dos personagens.

### Arte para mapas

Compor plataformas, armadilhas e entradas de combate à escala do mundo, usando as silhuetas e os colisores como referência. Para Elyndor, comparar 16, 32 e 64 px por célula física de 32 u. A recomendação provisória é 32 px com Linear para terreno pictórico, sujeita à comparação visual com Nearest. Fundos usam densidade por plano. [TILESET_SPEC.md](TILESET_SPEC.md) · [ENVIRONMENT_SPEC.md](ENVIRONMENT_SPEC.md) Para arte ilustrada, preservar o alfa e as bordas suavizadas da fonte, trabalhar com resolução suficiente para a maior apresentação esperada e usar Linear. Conferir contornos em movimento antes de aprovar arte. O snapping global poderia introduzir saltos no enquadramento e no posicionamento visual.

## 3. Câmera por cenário

A Camera2D existente foi movida para a raiz de `TestLevel.tscn`, com o mesmo papel de câmera ativa. O cenário liga `target` ao `CharacterBody2D` e `target_health` ao `CombatHealth`. A câmera lê a posição após o passo do jogador. A antecipação por velocidade foi removida na v1.2.

| Controle | Valor efetivo em TestLevel |
|---|---|
| Zoom uniforme | 0,5× |
| Referência de enquadramento | 120 unidades acima dos pés. No centro da zona, em chão plano, os pés ficam perto de Y = 240 na viewport |
| Zona morta | ±240 u em X e ±160 u em Y. Área total de 240 × 160 px lógicos, entre X = 200 e 440 e Y = 100 e 260 para o ponto de referência do jogador. O padrão do script é ±360 u em X, sobrescrito na cena. |
| Resposta de seguimento | Exponencial a 11 s⁻¹ em X e 12 s⁻¹ em Y. Segue a distância excedente à zona morta em cada eixo |
| Limites do cenário atual | Esquerda −900, direita 1500, topo −640, fundo 320 |

O limite considera a extensão visível nos dois eixos. O retângulo de `TestLevel` usa a extensão horizontal do chão e inclui espaço para plataformas, a altura de salto e a área abaixo do terreno. Em mapas novos, configurar `level_bounds` em coordenadas globais e prever pelo menos 1280 × 720 unidades de área apresentável no zoom de referência. Um eixo menor que a vista fica centralizado e requer arte de cobertura ou uma revisão explícita do zoom de composição. Um retângulo vazio deixa a câmera livre.

Passos e mudanças de direção dentro da zona preservam o enquadramento. A margem vertical comporta a subida do salto padrão a partir de um centro recém-posicionado. Subidas e quedas que cruzam a zona deslocam o centro progressivamente. A morte conserva a composição horizontal e acompanha a queda suavemente no eixo vertical, dentro dos limites. O evento existente `CombatHealth.respawned` dispara após o teleporte confirmado e chama `snap_to_target()`, que atualiza imediatamente o centro. O mesmo método pode ser chamado após um teleporte futuro. O seguimento calcula o centro base separadamente do `Camera2D.offset`, que pode receber efeitos de apresentação em uma etapa futura. Qualquer efeito futuro precisa aplicar os limites também ao deslocamento final.

## 4. Arquivos e integração

| Caminho em relação ao projeto Godot | Responsabilidade |
|---|---|
| `project.godot` | Resolução, janela, aspect ratio, qualidade e ação `toggle_fullscreen` |
| `display/display_settings.gd` | Autoload `DisplaySettings`; APIs `set_fullscreen(bool)` e `is_fullscreen()` para uma futura interface. Memoriza o retângulo da janela normal e o modo anterior, inclusive maximizado, e restaura quando o gerenciador de janelas permite |
| `display/follow_camera.gd` | Seguimento, zona morta, limites e reposicionamento |
| `TestLevel.tscn` | Integra câmera, fundo que preenche a área útil e base do HUD ao cenário existente |
| `ui/hud.tscn` | Camada de interface especificada em [UI_SPEC.md](UI_SPEC.md) |
