# Aranha de Musgo v1.0 · 14/12/2026

Predador terrestre territorial da Floresta de Elyndor, com abdômen coberto por musgo e raízes, oito patas locomotoras e mordida frontal. **Versão experimental, aguardando aprovação visual e de dificuldade.** A [cena reutilizável](projeto-eu2d/enemies/moss_spider.tscn) aparece apenas no laboratório. A distribuição em Elyndor e o início sem inimigos de O Despertar continuam preservados.

## Executar e inspecionar

Abra `projeto-eu2d/project.godot` na Godot 4.7.2 e execute [moss_spider_lab.tscn](projeto-eu2d/tests/moss_spider_lab.tscn) com F6. O jogador começa fora da percepção. Aguarde a patrulha ou avance. Recue durante a preparação ou pule a mordida. Use o chute na recuperação. Para observar a perda do alvo, erga o muro antes da aproximação. Para testar a borda, leve a Aranha até o vão à direita. A queda do jogador reinicia o laboratório.

| Teclas | Ação |
|---|---|
| Tab, R, B, G | Alternar combate e arte, reiniciar, trocar fundo verde/claro/escuro, ocultar ou mostrar guias |
| A/D, Espaço, S, X/C | Mover, pular, agachar, socar ou chutar |
| M, H, K | Alternar muro se o espaço estiver livre, aplicar 10 ou 999 de dano via hurtbox, respeitando invulnerabilidade |
| PgUp/PgDn, P, vírgula/ponto | Selecionar clipe, pausar/retomar, recuar/avançar um quadro |
| Setas verticais, F | Velocidade de 0,25× a 3× e espelhamento na inspeção |

O modo de arte suspende a arena e compara uma cópia normalizada do mestre à esquerda com a animação à direita. Amarelo marca solo, pivô e sonda. Ciano marca corpo, verde as zonas vulneráveis, azul a aquisição e a linha de visão, vermelho a mordida ativa. O painel mostra estado, quadro humano, direção, velocidade horizontal, vida, distância real para diagnóstico, percepção, tempos em segundos, FPS e memória estática global do motor.

## Inventário e tratamento

Em `arte-conceitual/bestiario elyndor/moss_spider/` há 17 PNGs RGBA íntegros. O [manifesto](projeto-eu2d/sprites/moss_spider/manifest.json) associa cada quadro a arquivo, SHA-256, dimensões, caixa de extração, limites do núcleo, âncora, escala da folha, offset, página, região e posição de reprodução. As origens e o ferramental local de otimização continuam no workspace. A execução da cena usa somente os recursos versionados.

| Clipe | PNG de origem | Dimensões | Grade | Quadros | FPS | Loop |
|---|---|---|---|---:|---:|---|
| Mestre | Aranha de Musgo e Madeira.png | 1448×1086 | 1×1 | 1 | — | — |
| idle | moss_spider_idle.png | 1774×887 | 4×2 | 8 | 8 | sim |
| walk_start | moss_spider_walk_start.png | 1536×1024 | 3×2 | 6 | 12 | não |
| walk | moss_spider_walk.png | 1760×880 | 4×4 | 16 | 16 | sim |
| walk_stop | moss_spider_walk_stop_v2.png | 1536×1024 | 3×2 | 6 | 12 | não |
| run_start | moss_spider_run_start.png | 1408×1056 | 3×2 | 6 | 16 | não |
| run | moss_spider_run.png | 1672×941 | 4×4 | 16 | 24 | sim |
| run_stop | moss_spider_run_stop.png | 1536×1024 | 3×2 | 6 | 16 | não |
| turn | moss_spider_turn.png | 1254×1254 | 4×4 | 16 | 24 | não |
| alert | moss_spider_alert.png | 1536×1024 | 3×2 | 6 | 12 | não |
| alert_idle | moss_spider_alert_idle.png | 1774×887 | 4×2 | 8 | 8 | sim |
| attack_prepare | moss_spider_attack_prepare.png | 1774×887 | 4×2 | 8 | 16 | não |
| attack_bite | moss_spider_bite.png | 1448×1086 | 4×3 | 12 | 24 | não |
| attack_recovery | moss_spider_attack_recovery.png | 1760×880 | 4×2 | 8 | 16 | não |
| hurt | moss_spider_hurt.png | 1760×880 | 3×2 | 6 | 16 | não |
| death | Aranha Musgosa em Colapso.png | 1448×1086 | 4×4 | 16 | 16 | não |
| dead_idle | moss_spider_dead_idle.png | 362×272 | 1×1 | 1 | estático | não |

São 80 referências de repouso e movimento e 65 de percepção, combate e reação. Os 144 recortes animados têm hashes distintos. O PNG estático é idêntico em RGBA à região (1086,814)–(1448,1086) de `death`. Por isso `dead_idle` usa o mesmo AtlasTexture de F016 e permanece parado. O mestre fica fora dos 16 clipes.

Na raiz, `py tools/build_moss_spider.py` usa OpenCV 5.1.0, NumPy 2.4.6, Pillow 12.2.0 e os módulos locais `sprite_pipeline.py` e `generate_walk_poc.py` em `projeto-eu2d/tests/asset_optimization/`. A reconstrução a partir das fontes requer esse material local. O [gerador](tools/build_moss_spider.py) identifica componentes no plano inteiro antes de ordenar por linha e coluna. Alfa acima de 16 identifica os núcleos grandes. A vizinhança de até cinco pixels segue o corpo mais próximo, mantendo os valores de alfa originais inclusive abaixo de 16. Isso separa pontes tênues entre células. Fibras isoladas mais distantes podem ficar de fora.

Uma escala uniforme por folha, calibrada pela pose lateral e proporção corporal, mantém a expansão das pernas. Usa-se o centro horizontal da silhueta ou a referência traseira na ofensiva e morte. O apoio inferior do núcleo com alfa acima de 128 vai ao pivô (144,200) no canvas 288×224. A transformação bicúbica preserva a mudança de altura relativa aos pés. A física conduz o deslocamento no mundo. Os recortes incluem todo alfa resultante, halo de 2 px e extrusão de 1 px. O empacotamento adaptativo verifica o alfa reconstruído e os pixels visíveis após codificar o PNG. Essa igualdade vale em relação ao quadro normalizado, já reamostrado.

### Custos

| Conjunto | Bytes PNG | RGBA8 estimado |
|---|---:|---:|
| 17 originais incluindo mestre | 34.865.508 | 100.428.936 |
| Atlas 01 · 1440×1472 | 3.680.625 | 8.478.720 |
| Atlas 02 · 1472×1472 | 3.764.201 | 8.667.136 |
| Atlas 03 · 1472×640 | 1.548.180 | 3.768.320 |
| Três atlas em jogo | 8.993.006 | 20.914.176 |
| Referência extra do laboratório | 55.770 | 258.048 |

Comparando as 17 fontes com os três atlas em jogo, a redução é de 74,21% em PNG e 79,18% em RGBA8. Inclui normalização de escala, recorte, compartilhamento da pose final e exclusão do mestre do jogo. Os três CTEX locais somam 7.229.156 bytes. Importação Lossless, sem mipmaps, sem limite de tamanho, correção de borda alfa, filtro linear no sprite e `filter_clip` em cada região. `SpriteFrames` recompõe o pivô via margens. Em uma execução headless da cópia limpa, carregar a cena levou 198,8 ms e acrescentou 21.094.204 bytes ao contador estático do motor. A medição não isola VRAM nem garante tempo de primeira leitura em outro equipamento.

## Controle e parâmetros experimentais

O [controlador](projeto-eu2d/enemies/moss_spider.gd) segue o padrão de um controlador por espécie do Corteceiro e da Lacraia. Usa CharacterBody2D com origem nos pés, AnimatedSprite2D, CombatHealth, CombatHurtbox, DamageHit, áreas de detecção e ataque na máscara 2, sonda de apoio e teste de deslocamento contra sólidos. As formas redimensionadas são próprias de cada instância. A silhueta lateral de referência mede 224 u, cerca de 1,33 vez a altura física do jogador (168 u). Corpo estável 108×88 entre os corpos de 66×38 do Corteceiro e 272×58 da Lacraia. Escalas física e artística independentes começam em 1. A hurtbox cobre tronco 136×74 e cabeça de raio 25. As patas externas não causam dano por contato. Ao mudar a escala, revisar também os alcances.

- IDLE espera 1,4 s. WALK_START, PATROL e WALK_STOP usam 46 u/s, limite de patrulha 155 u (245 no laboratório) e território 440 u. TURN usa o desenho direita→esquerda ou seu espelho, com sentido lógico invertido em F010, após a pose frontal. A imagem mantém o espelhamento de entrada até concluir os 16 quadros.
- ALERT e ALERT_IDLE avaliam por 0,42 s após o alerta. Aquisição a 340 u, perda a 420 u, memória da última posição por 0,65 s e busca por 1,1 s. RUN_START, CHASE e RUN_STOP usam 142 u/s, aceleração 480 e frenagem 760 u/s². A aproximação mira 8 u dentro do alcance para evitar oscilar ao frear. Sem visão não inicia a mordida. Depois da perda, orienta a patrulha para o território de origem.
- ATTACK_PREPARE, ATTACK_BITE e ATTACK_RECOVERY duram 0,5 s cada. Alcance inicial 125 u, tolerância vertical 36 u, avanço de até 24 u antes da janela ativa. A rotina adaptada da Lacraia amostra os intervalos físicos de F006–008, índices 5–7. Centros (83,−37), (84,−34) e (81,−32) com caixa 36×34, espelhada segundo o lado. F007 corresponde ao fechamento central. O primeiro contato válido causa 14 de dano com impulso horizontal 165 u/s. Cada receptor só é consultado para dano uma vez por mordida, com linha livre e invulnerabilidade do protagonista. Recarga de 0,75 s e nova avaliação.
- Vida 50, invulnerabilidade 0,40 s, HURT de 0,375 s, recuo limitado a 125 u/s. Dano interrompe a ofensiva. DEATH interrompe a física e desliga sensores e colisões. DEAD mantém o cadáver imóvel, sem remoção. O retorno de sinais tardios não libera a IA.

## Auditoria e validação

**Aprovado tecnicamente.** As 17 fontes mantiveram os SHA-256 após o processamento. Grades e contagens confirmadas. Nenhum núcleo visível acima de 128 tocou a borda externa. A importação limpa na Godot 4.7.2 passou sem erros. Execute `godot --headless --path projeto-eu2d --fixed-fps 60 --script res://tests/moss_spider_test.gd` após importar. O [teste](projeto-eu2d/tests/moss_spider_test.gd) passou em 276 verificações, incluindo atlas, ciclos completos, transições, giro e perseguição nos dois sentidos, frenagem, território, borda, parede, perda, esquiva por afastamento, janela ativa, passo de física a 8 Hz, invulnerabilidade, interrupção, derrota por chutes, dano fatal nos 14 estados vivos, sinais tardios, cadáver e alternância do laboratório. Na mesma cópia limpa, combate do jogador e Corteceiro tiveram zero falhas e combate da Lacraia passou em 107 verificações.

**Aprovado com ressalvas.** A amostra de 15 aranhas por 120 passos consumiu 155 ms de relógio em simulação headless com passo fixo e jogador. Capturas Direct3D 12 em Intel UHD confirmaram escala relativa, mestre, guias e impacto em F008. As inspeções de contato em três fundos não mostraram o halo nebuloso amplo em `walk_stop_v2` nem cortes evidentes de membros. As pernas se sobrepõem em perspectiva. Não é possível certificar individualmente as oito em todas as poses. O ponto mais baixo de apoio pode variar de uma pata para outra.

**Pendente de avaliação visual · ANIM-026.** Na sequência de repouso, partidas, ciclos e paradas, `walk` mantém tom próximo ao mestre, com pernas mais abertas e corpo mais baixo. A corrida e o giro clareiam. A média RGB com alfa acima de 160 passa de (87,76,38) no mestre para (92,79,42) em `walk`, (103,90,54) em `run`, (102,88,49) em `turn` e (111,95,47) em `alert`. Revisar o salto de brilho ao entrar e sair de alerta, arco do dorso no giro, apoio no fechamento dos ciclos e mudanças de desenho das patas e do musgo. Conferir a elevação entre `alert_idle` e preparação, a descida até a mordida, a retomada na recuperação e o abaixamento em `hurt` F003–004. Morte e cadáver têm continuidade exata. Sem recoloração ou redesenho. Avaliar deslizamento em velocidade real, proporções, dificuldade e janela de impacto antes de aprovar.

**Reprovado na primeira rodada, corrigido e retestado.** A parada da perseguição ficava fora do alcance. O teste do chute enviava a entrada durante a aterrissagem. A margem de frenagem e a espera pela pose de repouso resolveram as 11 falhas da rodada inicial. Nenhuma falha restante nas suítes executadas.

**Não executado.** Medição isolada de VRAM, ensaio prolongado em outras GPUs, avaliação humana quadro a quadro e distribuição no mapa. Após a revisão do responsável, ajustar somente os parâmetros ou folhas indicados antes de avaliar locais de encontro.
