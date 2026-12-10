# TILESET_WORKFLOW — Produção e aprovação de cenários

**Versão** — 1.1 · 10/12/2026\
**Referências** — [TILESET_SPEC.md](TILESET_SPEC.md), [ENVIRONMENT_SPEC.md](ENVIRONMENT_SPEC.md), [LEVEL_DESIGN_SPEC.md](LEVEL_DESIGN_SPEC.md), [TILESET_ERRORS.md](TILESET_ERRORS.md) e [ANIMATION_WORKFLOW.md](ANIMATION_WORKFLOW.md).

O fluxo usa a mesma lógica de referência principal, lotes pequenos, revisão por sobreposição e aprovação após verificação em projeto adotada para as animações. Elyndor concluiu a consolidação técnica. As etapas de blockout, validação de densidade e produção permanecem futuras.

| Etapa | Saída e critério de aceitação |
|---|---|
| 1. Levantamento técnico | Escala, geometria, câmera, movimento, limitações e fontes registrados. Distinguir medidas de arquivo, parâmetros efetivos, cálculo e recomendações. |
| 2. Definição artística | Preencher o briefing de direção e compatibilidade visual. Identificar as escolhas sujeitas à aprovação do usuário. |
| 3. Arte conceitual | Uma composição de referência com terreno, passagem, vegetação, estrutura e profundidade. Representar jogador e árvore na escala da vista. |
| 4. Aprovação conceitual | Identificar a referência principal aprovada, versão, materiais, valores de contraste, paleta e regras de luz. Registrar a aprovação antes de produzir o atlas. |
| 5. Consolidação das especificações | Revisar grade, tipos de solo, máscaras, escala e exportação junto da referência aprovada. Anotar o impacto de mudanças e preservar a versão anterior aprovada. |
| 6. Blockout | Validar passagem, lançamento, pouso, agachamento, rota a pé, visibilidade e combate com geometria provisória. Registrar medidas confirmadas e pendências antes de produzir o lote completo. |
| 7. Produção em lotes | Primeiro lote pequeno com superfície, parede, canto externo, canto interno e preenchimento de referência. Comparar as densidades do TILESET_SPEC em contexto e aprovar densidade, filtro e encaixes antes de completar 47 máscaras do solo e quatro peças de plataforma. Fazer fundos e decorações em lotes próprios. |
| 8. Dimensões | Conferir largura/altura reais, incluindo margens, separação, células reservadas e proporção. Cada recorte corresponde às coordenadas da especificação. |
| 9. Transparência | Validar canal alfa real, cantos, halos, bordas contaminadas e fragmentos em fundo claro e escuro. Células e faixas reservadas têm alfa zero. |
| 10. Alinhamento | Sobrepor peças ao modelo de grade e montar fileiras, colunas e quinas a 1× e em ampliação inteira. Confirmar origem, linha de chão e continuidade da faixa física. |
| 11. Conexões | Montar solo compacto, vazios internos, faixa de uma célula, quinas, degraus, paredes e bloco isolado. Conferir as 47 máscaras e as quatro terminações de plataforma. As emendas devem ficar imperceptíveis. |
| 12. Importação no Godot | Importar a comparação inicial em Lossless e sem mipmaps ou redução de tamanho. Conferir Nearest e Linear nos candidatos, em movimento e repouso, na janela mínima, inicial e em fullscreen inteiro e fracionário. Inspecionar padding e emendas. |
| 13. Terrenos | Configurar o `TileSet`, atlas, peering bits e terreno vazio. Adicionar e apagar células, verificando que o terreno refaz cantos e bordas. Variações da mesma máscara mantêm contato idêntico. |
| 14. Colisões | Comparar contorno e collider em debug. Percorrer chão, parede, teto e emendas. Testar travessia de baixo e pouso de cima em one-way, raios da árvore e isolamento de decoração e espinhos. |
| 15. Montagem dos cenários | Revisar o mapa sob câmera real e HUD. Conferir repetição de fundo, cobertura em quedas, ida e volta, visibilidade de obstáculos e legibilidade durante combate. |
| 16. Registro de problemas | Cada problema observado recebe ID, versão, evidência, impacto, hipótese ou causa confirmada e status. Registrar separadamente pendências sem ocorrência. |
| 17. Correção e aprovação | Retestar o caso corrigido, suas conexões e a cena de destino. Anotar resultado, versão e aprovação no STATUS e no registro de erros. |

## Ficha de entrega

Anexar à ferramenta externa a referência aprovada, as medidas de [ENVIRONMENT_SPEC.md](ENVIRONMENT_SPEC.md) e a grade com identificação das peças de [TILESET_SPEC.md](TILESET_SPEC.md). Se a ferramenta gráfica não obedecer à grade, pedir PNGs individuais na escala contratada e montar a folha por composição sem interpolar. Preservar fontes editáveis e imagens geradas fora da pasta ativa, com identificação de versão.

| Campo | O que registrar |
|---|---|
| Identidade | Bioma, linha de recurso, versão e referência artística. |
| Arquivos e dimensões | PNGs entregues, grade, margens, espaçamento, período de fundo e direção da luz. |
| Índice de peças | Índice ou nome, máscara, função, variante, origem e perfil físico previsto. |
| Revisão | Resultado de dimensões, alfa, alinhamento, continuidade, paleta e leitura à escala. |
| Integração | Versão do motor, parâmetros de importação, cena de destino, resultados observados e IDs de regressão. |
| Estado | Planejado → em produção → arte revisada → importado → verificado → aprovado. |

## Preservação e revisão

- Editar fontes em resolução nativa. Exportar pela grade e manter um original sem reamostragem. Se a integração pedir ampliação, gerar um derivado inteiro por Nearest com dimensões e motivo documentados.
- Manter a referência de cor versionada e conferir valores e alfa após exportar. Prevenir conversão de perfil e ajustes globais involuntários. Rever a leitura ao lado dos sprites existentes.
- Verificar margem transparente, conexão visual e colisor. Conferir a emenda com amostragem real e a forma física com a visualização de colisões.
- Usar um atlas ativo por família de borda e referências compartilhadas entre mapas. Ao trocar uma peça, preservar coordenada, máscara e alinhamento, ou registrar a migração das referências. Usar o histórico do Git para recuperar versões e evitar recursos ativos duplicados.
- Para mudar um recurso aprovado, abrir nova revisão do lote. Manter a versão recuperável e comparar no contexto de jogo antes de consolidar. Atualizar o manifesto e retestar peças vizinhas e mapas consumidores. Referências rejeitadas ficam fora da pasta importada.
