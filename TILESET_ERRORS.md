# TILESET_ERRORS — Registro de problemas de cenários

**Versão** — 1.0 · iniciado em 10/12/2026\
**Referências** — [TILESET_SPEC.md](TILESET_SPEC.md), [TILESET_WORKFLOW.md](TILESET_WORKFLOW.md) e [LEVEL_DESIGN_SPEC.md](LEVEL_DESIGN_SPEC.md).

## Ocorrências de produção

O levantamento antecede o primeiro lote de cenário. **Nenhuma ocorrência de produção de tilesets, fundos ou parallax foi registrada.** Usar IDs `TILE-001`, `TILE-002` e seguintes. Manter o histórico após fechar um item e associar a regressão verificada.

| Categoria | Evidência a coletar |
|---|---|
| Escala | Relação texel/u, posição na viewport e referência de personagem. |
| Dimensões | Tamanho do PNG, índices afetados, região de recorte e medidas esperadas. |
| Transparência | Valores do alfa, visualização em fundos claro/escuro e bordas afetadas. |
| Alinhamento | Origem, pivô, linha de chão e sobreposição na grade. |
| Conexão | Máscara esperada e obtida, disposição dos vizinhos e coordenadas das peças. |
| Colisão | Cena, forma, camada/máscara, posição e ação que revela o desvio. |
| Paleta | Referência aprovada, versão, amostras e perfil de cor. |
| Filtragem | Filtro, escala da janela, zoom, padding e condição de movimento da câmera. |
| Repetição | Captura da junção, eixo, período e posição da câmera. |
| Parallax | Camada, escala de scroll, ponto de origem e limites do percurso. |
| Importação | Versão do Godot, parâmetros de textura e mensagens observadas. |
| Organização | Caminhos, duplicação, dependências e consumidores do recurso. |

### Ficha de registro

| Campo | Preenchimento |
|---|---|
| Identificador, data e categoria | `TILE-NNN`, data da observação e categoria. |
| Recurso afetado e versão | Caminho ou ID do lote, versão do recurso e revisão do projeto. |
| Descrição e evidência | Estado observado, expectativa, local, reprodução e evidência disponível. |
| Causa identificada | Resultado da investigação ou hipótese identificada como tal. |
| Impacto | Mapas, peças, transições ou elementos jogáveis afetados. |
| Solução | Alteração executada ou proposta, com referência à versão. |
| Medida preventiva | Regra de produção e verificação de regressão. |
| Status | Aberto, em correção, em verificação, fechado ou reaberto. |

## Achados preexistentes relevantes ao cenário

| ID | Evidência no levantamento de 10/12/2026 | Impacto e causa | Ação posterior, prevenção e status |
|---|---|---|---|
| LEV-01 · dimensões e alinhamento | `TestLevel.tscn` tem uma plataforma em (300, −100), colisor 192 × 20 em (1, 0) local e polígono 200 × 24. Topo físico em −110 e visual em −112. | A arte visível ultrapassa o apoio. A documentação de exibição v1.3 citava dois patamares. A v1.4 registra a plataforma única. | Usar as medidas da cena neste levantamento. No blockout, alocar apoio conforme a face desenhada e conferir com debug. Aberto. |
| LEV-02 · documentação divergente | `DISPLAY_SPEC.md` v1.3 registrava zona morta horizontal de ±360 u e soco da árvore até 101 u com início a 68. `TestLevel.tscn` sobrescreve a zona para ±240 u. A cena da árvore usa início a 78 u e o retângulo de 88 u em X = ±65 produz alcance de 109 u. Registros históricos citam caminhada de 250 u/s, enquanto `player.gd` usa 200 sem override. | As leituras antigas subestimam o soco e alteram o orçamento de enquadramento e preparação. Scripts e cenas evoluíram em relação aos registros. | Usar os valores efetivos das novas especificações. Conferir overrides da cena, fontes e data a cada revisão. Exibição e especificação de animação atualizadas. Registros históricos permanecem datados. |
| LEV-03 · ciclo de queda | Em `player.gd`, `fall_respawn_distance = 1000` é consultado em `_step_death()`, chamado quando `death_animation` está ativa. A cena carece de área de recuperação para personagem vivo. | Um fosso sem fundo pode deixar o jogador vivo fora da vista em queda. O limiar só cobre recuperação durante a morte. | Usar fundo recuperável ou bloqueio de acesso no primeiro blockout. Integrar e validar uma zona de morte somente em etapa futura. Pendente. |
| LEV-04 · revisão de salto | `STATUS.md` registra avaliação insatisfatória do salto pelo usuário. O cálculo atual usa o impulso e tempo do código vigente. | O envelope e o tempo de preparação podem mudar após a revisão. | Confirmar as métricas em jogo antes de congelar o blockout. Recalcular o envelope se a física mudar. Pendente de revisão. |

No levantamento v1.0 também foi observado um ajuste local em `TestLevel.tscn` com `SpikeTrap.visible = false`, ausente na revisão versionada de referência. A visibilidade afeta o desenho. A área de dano e o processamento ainda existem no script da armadilha. A documentação de posicionamento usa a cena versionada e as dimensões do recurso reutilizável.
