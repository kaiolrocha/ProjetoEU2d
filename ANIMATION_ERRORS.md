# ANIMATION_ERRORS — Registro de erros e regressões

**Projeto:** ProjetoEU2d  
**Versão:** 1.0 — registro inicial dos testes  
**Complementos:** `ANIMATION_SPEC.md` e `ANIMATION_WORKFLOW.md`

> Consultar antes de gerar qualquer imagem ou modificar uma animação. Os relatos iniciais abaixo foram informados pelo usuário durante testes; os spritesheets e scripts correspondentes não foram inspecionados nesta revisão. Causas são hipóteses até serem confirmadas. Nenhum erro está marcado como corrigido sem teste.

## 1. Registro inicial

| ID | Animação | Problema observado | Prioridade | Estado |
|---|---|---|---|---|
| ANIM-001 | idle | Personagem se move continuamente mesmo parado | Alta | Aberto |
| ANIM-002 | walk | Partes de outros quadros aparecem nos cantos | Alta | Aberto |
| ANIM-003 | walk e outras | Personagem diminui de tamanho ao mudar de animação | Alta | Aberto |
| ANIM-004 | jump | Personagem pula e depois faz a animação de pulo no ar | Alta | Aberto |
| ANIM-005 | crouch | Ao soltar o botão, aparece em pé instantaneamente | Alta | Aberto |
| ANIM-006 | crouch | Falta locomoção agachada | Alta | Aberto |
| ANIM-007 | attack | Fragmentos de outros quadros durante o soco | Alta | Aberto |
| ANIM-008 | attack | Soco utiliza apenas um braço; falta alternância | Média | Melhoria pendente |

## 2. ANIM-001 — Idle com deslocamento involuntário

**Observado:** o personagem não parece apenas respirar; movimenta-se continuamente mesmo parado. O usuário suspeita de quadros desalinhados.

**Possíveis causas:** canvas inconsistente, centralização independente por silhueta, eixo corporal deslocado, pés em posições diferentes, poses com movimento excessivo ou loop com salto perceptível. Também é necessário descartar movimento físico residual do personagem.

**Prevenção na geração:** usar o sprite-mestre como base de todos os quadros; pés apoiados e eixo corporal estáveis; movimento limitado a respiração e pequenas alterações posturais. Não alternar apoio ou posição de caminhada. Planejar começo e fim do ciclo.

**Correção técnica:** comparar quadros por sobreposição; medir posição dos pés e pivô; alinhar por translação quando apropriado; refazer quadros com anatomia ou movimento inadequados. Verificar que a velocidade horizontal é zero quando parado.

**Teste de aceitação:** deixar o personagem em idle durante pelo menos 5 ciclos; conferir em câmera fixa, em velocidade normal e quadro a quadro. Pés não deslizam, personagem não balança lateralmente como um pêndulo e a respiração é sutil. Não deve existir salto de posição ao reiniciar o loop.

## 3. ANIM-002 — Fragmentos de outros quadros na caminhada

**Observado:** enquanto anda, alguns frames exibem partes de outros nos cantos.

**Possíveis causas:** personagens invadindo células vizinhas no spritesheet, grade irregular, recorte incorreto, fundo residual ou região de textura incorreta. Se os PNGs individuais estiverem limpos, investigar importação e amostragem de atlas em vez de culpar a geração.

**Prevenção na geração:** no máximo quatro quadros por folha de origem como preferência; células iguais, margens transparentes, nenhum membro ultrapassando os limites. Se o gerador não respeitar a grade, usar imagens individuais.

**Correção técnica:** medir a resolução real, revisar coordenadas de corte e inspecionar cada célula em fundo contrastante. Verificar canal alfa e bordas. Se a contaminação estiver dentro do desenho principal, refazer o quadro; não apagar uma parte legítima do personagem. Para o protótipo, preferir PNGs separados.

**Teste de aceitação:** inspecionar todos os PNGs finais a 100% e em ampliação; reproduzir o walk por pelo menos 5 ciclos nos dois sentidos. Nenhum fragmento aparece nas bordas ou próximo do personagem.

## 4. ANIM-003 — Escala inconsistente entre quadros e animações

**Observado:** ao começar a andar, o personagem diminui um pouco; o problema também ocorre em outras animações. Existem diferenças no tamanho dos quadros.

**Possíveis causas:** escalas diferentes nas imagens geradas, recortes de tamanhos distintos, ajuste automático por caixa delimitadora, redimensionamento independente, offset ou escala variável na Godot. A origem exata precisa ser verificada.

**Prevenção na geração:** usar as dimensões globais de `ANIMATION_SPEC.md`: canvas final 512 × 512, altura neutra nominal 320 px e pivô (256,448), enquanto esse padrão estiver vigente. Preservar as medidas do sprite-mestre e o mesmo enquadramento.

**Correção técnica:** conferir dimensões reais e comparar cabeça, tronco e membros em poses equivalentes com a referência. Não forçar a silhueta de todas as poses a ter a mesma altura ou largura: agachar, flexionar e estender um braço alteram a caixa delimitadora naturalmente. Uniformizar a escala com base na anatomia, não nos limites externos do sprite. Verificar escala/offset na cena e no código.

**Teste de aceitação:** alternar rapidamente idle/walk e, depois, walk/jump/land e idle/crouch/exit. Não há alteração global de tamanho, teletransporte ou tremor causado pela troca. A redução de altura durante o crouch ocorre progressivamente e é anatômica.

## 5. ANIM-004 — Salto executado visualmente depois da decolagem

**Observado:** o personagem já está no ar quando executa a animação de pular, parecendo realizar outro impulso no ar.

**Possíveis causas:** animação única contendo preparação e subida, iniciada após aplicação da velocidade vertical; repetição indevida de uma animação não cíclica; deslocamento vertical desenhado nos quadros somado ao deslocamento físico. O código ainda precisa ser inspecionado.

**Prevenção na geração:** produzir sequências separadas de preparação/impulso, subida, queda e aterrissagem. A fase aérea não contém flexão seguida de novo impulso. Manter origem constante nos quadros aéreos; o motor controla a trajetória.

**Correção técnica:** sincronizar impulso físico com o evento de decolagem, ou usar uma pose de impulso imediata se o controle não tiver antecipação. Selecionar subida/queda conforme estado físico e aterrissagem somente após contato real. Desativar loop de preparação e land. Não criar pulo duplo como correção.

**Teste de aceitação:** testar salto parado, salto andando, salto próximo de uma borda, queda sem salto e aterrissagem. Existe um único impulso visual por salto; a pose acompanha a subida e a queda; a aterrissagem ocorre ao tocar o chão.

## 6. ANIM-005 — Agachamento sem transição de saída

**Observado:** há movimento para abaixar, mas ao soltar o botão o personagem aparece em pé imediatamente.

**Possíveis causas:** falta de `crouch_exit` ou troca direta para idle pelo código antes do término da transição.

**Prevenção na geração:** produzir entrada e saída com poses inicial/final compatíveis, além de idle agachado. Se reutilizar a sequência de entrada invertida, conferir se levantar continua natural.

**Correção técnica:** configurar `crouch_enter` e `crouch_exit` sem loop e coordenar a saída com o término da animação. Definir comportamento quando o comando é pressionado novamente durante a transição; evitar travamento ou reinício contínuo. Caso haja colisão de postura baixa, não levantar sob teto sem espaço.

**Teste de aceitação:** segurar e soltar o comando várias vezes, inclusive rapidamente. O personagem abaixa, permanece agachado e levanta de forma contínua. Não aparece instantaneamente em pé nem fica preso em uma transição.

## 7. ANIM-006 — Ausência de caminhada agachada

**Observado:** não há animação específica para andar enquanto agachado.

**Natureza:** funcionalidade visual faltante, não necessariamente defeito do sprite de agachamento existente.

**Prevenção na geração:** criar `crouch_walk` como ciclo próprio, com alternância dos membros, apoio no chão e altura baixa constante em termos de postura. Não apenas reduzir a escala do walk normal.

**Correção técnica:** quando agachado e recebendo comando horizontal, usar `crouch_walk`; ao parar, voltar para `crouch_idle`. Ao liberar agachamento, executar `crouch_exit` antes de retomar locomoção em pé. Ajustar velocidade de locomoção conforme decisão de jogabilidade.

**Teste de aceitação:** manter agachamento, caminhar nos dois sentidos, parar, inverter direção e levantar em movimento. Não há troca indevida para walk em pé enquanto o comando de agachamento está ativo.

## 8. ANIM-007 — Fragmentos durante o ataque

**Observado:** o soco tem movimento satisfatório, mas partes de outros quadros aparecem na animação.

**Possíveis causas:** iguais às de ANIM-002; adicionalmente, a extensão do braço pode exceder o espaço disponível na célula.

**Prevenção na geração:** planejar a pose de maior alcance antes da produção. Reservar margens suficientes para o punho estendido sem reduzir a escala do personagem ou invadir célula vizinha.

**Correção técnica:** conferir recorte, margens, canal alfa e alcance máximo. Se o canvas for insuficiente, revisar o padrão global ou utilizar uma solução de pivô formalmente validada, em vez de achatar ou diminuir o corpo.

**Teste de aceitação:** reproduzir os dois socos isoladamente e em sequência, em ambas as direções. Nenhum membro está cortado e nenhum elemento de outro quadro aparece.

## 9. ANIM-008 — Ataques limitados a um único braço

**Observado:** o soco atual usa um braço; o usuário quer uma variação com um braço seguido do outro.

**Natureza:** melhoria de repertório, não defeito técnico do primeiro golpe.

**Prevenção na geração:** desenhar poses-chave distintas para `attack_1` e `attack_2`, mantendo a identidade anatômica de ambos os braços. A recuperação do primeiro deve permitir o início natural do segundo.

**Correção técnica:** criar duas sequências e testar uma janela simples de combo, caso aprovada. Não apenas espelhar horizontalmente o primeiro golpe, pois isso também mudaria a direção em que o personagem olha.

**Teste de aceitação:** executar o primeiro golpe isolado e depois o combo. É perceptível a alternância dos braços, sem duplicações, troca de identidade, mudança de direção involuntária ou salto de escala.

## 10. Riscos adicionais a prevenir (ainda não confirmados nos testes)

| Risco | Prevenção / teste |
|---|---|
| Rosto, cabelo ou roupa mudando | Comparar cada quadro com o sprite-mestre e as poses-chave |
| Membros deformados, mãos extras ou lado anatômico trocado | Revisão visual individual e em sequência |
| Fundo quadriculado falso ou halo | Inspecionar alfa e testar em fundo claro/escuro |
| Pés deslizando no cenário | Coordenar passada, FPS visual e velocidade física |
| Quadro inicial repetido no fim do loop | Conferir continuidade e duração real do ciclo |
| Animação reiniciada continuamente | Testar mudança de estado e execução de `play()` |
| Inversão de direção deslocando o corpo | Conferir pivô com `flip_h` nos dois sentidos |
| Golpe causando dano fora do contato | Sincronizar hitbox com evento de impacto, se implementada |
| Pulo visual mais alto que a física | Não desenhar trajetória global dentro dos frames |

## 11. Checklist de regressão antes de aprovar

- [ ] Comparou todos os frames com o sprite-mestre?
- [ ] PNGs têm as mesmas dimensões e pivô de referência?
- [ ] Escala anatômica permanece consistente entre animações?
- [ ] Bordas, cantos e canal alfa estão limpos?
- [ ] Idle não apresenta deslocamento involuntário?
- [ ] Walk tem ciclo completo, sem fragmentos ou mudança global de escala?
- [ ] Salto não executa novo impulso visual durante a fase aérea?
- [ ] Crouch possui entrada, permanência, caminhada e saída?
- [ ] Socos são distintos, alternam braços e não contêm fragmentos?
- [ ] As transições relevantes funcionam nos dois sentidos na Godot?
- [ ] Os erros anteriormente corrigidos continuam resolvidos?

Marcar apenas itens efetivamente testados. Itens ainda fora do escopo devem ficar como pendentes ou não aplicáveis, com justificativa.

## 12. Modelo para novos registros

```markdown
### ANIM-XXX — Título curto
- Data:
- Animação / versão:
- Arquivos ou quadros afetados:
- Ambiente de teste:
- Observado:
- Como reproduzir:
- Causa suspeita:
- Causa confirmada (se houver):
- Prevenção:
- Correção aplicada:
- Teste de aceitação:
- Resultado do teste:
- Evidência (imagem, vídeo ou caminho):
- Prioridade: crítica / alta / média / baixa
- Estado: aberto / em correção / corrigido em teste / reaberto
```

Não excluir erros antigos ao corrigir. Registrar a solução e o teste de regressão, preservando a experiência acumulada para a próxima geração.

## 13. ANIM-009 — Assimetria entre as passadas de walk v2.0

- **Data** — 09/12/2026.
- **Quadros afetados** — `walk_003.png` e `walk_007.png` na passagem da perna, `walk_004.png` e `walk_008.png` na preparação para o contato.
- **Observado na folha** — O pé em balanço aparece mais exposto e mais inclinado em `walk_007` do que em `walk_003`. Na pose de preparação para o contato, o pé dianteiro avança menos em `walk_008` do que em `walk_004`. A diferença entre os lados pode aparecer como uma passada desigual durante o ciclo.
- **Tratamento** — As poses e a ordem da folha foram preservadas. Todos os quadros receberam a mesma escala e translação.
- **Avaliação pendente** — Observar na Godot se a assimetria é perceptível e se altera o ritmo das passadas. Estado aberto.

## 14. ANIM-010 — Alternância dos braços nas poses aéreas de run v1.0

- **Data** — 09/12/2026.
- **Quadros afetados** — `run_004.png` e `run_008.png`, em `projeto-eu2d/sprites/player/run/`.
- **Observado na folha** — Nas duas poses aéreas, o braço tatuado aparece atrás do tronco e o outro braço à frente. A repetição da posição dos braços entre as duas meias passadas pode deixar a cadência visual desigual.
- **Tratamento** — A ordem e a anatomia da folha foram preservadas. Os quadros aéreos receberam a mesma escala e translação que os de apoio.
- **Avaliação pendente** — Observar a alternância dos braços ao longo do ciclo completo na Godot. Estado aberto.

## 15. ANIM-011 — Diferença de altura aparente entre idle e as transições de corrida

- **Data** — 09/12/2026.
- **Quadros afetados** — `run_start_001.png` e `run_stop_004.png`.
- **Observado nos PNGs** — Com alfa ≥ 128, as silhuetas medem aproximadamente 278 e 279 px de altura, respectivamente, frente a 320 px no sprite-mestre. As cabeças têm larguras próximas e os apoios ficam na mesma referência de chão. A mudança de postura e enquadramento da arte pode aparecer como um salto de altura na entrada ou saída de `idle`.
- **Tratamento** — Todas as células receberam a mesma escala e translação de `run`, preservando as proporções e poses desenhadas.
- **Avaliação pendente** — Observar as trocas entre `idle` e as duas transições na Godot. Estado aberto.

## 16. ANIM-012 — Flexão na passagem de queda para aterrissagem

- **Data** — 09/12/2026.
- **Quadros afetados** — `jump_fall_004.png` e `land_001.png`.
- **Observado na prévia dos PNGs** — Os joelhos aparecem mais flexionados no último quadro da queda que no primeiro da aterrissagem. Quando o personagem chega ao chão depois de exibir o quarto quadro da queda, pode parecer que ele se ergue antes de absorver o impacto em `land_002`.
- **Tratamento** — A ordem e a arte das folhas foram preservadas. A troca de animação acontece no contato físico.
- **Avaliação pendente** — Observar a transição em saltos completos e quedas de diferentes alturas no cenário existente. Estado aberto.

## 17. ANIM-013 — Diferença de postura entre as folhas de agachamento

- **Data** — 09/12/2026.
- **Quadros afetados** — `crouch_enter_004.png`, `crouch_exit_001.png` e as poses baixas de `crouch_idle` e `crouch_walk`.
- **Observado nos PNGs** — Com alfa ≥ 128, as poses baixas de entrada e saída medem 237 e 235 px de altura. As silhuetas de `crouch_idle` medem de 188 a 198 px, e as de `crouch_walk` medem de 179 a 202 px. As transições têm o tronco mais erguido, o que pode deixar visível o degrau entre a transição e o ciclo.
- **Tratamento** — Foi mantida uma redução proporcional por folha e uma linha de chão comum. As poses e a ordem dos quadros foram preservadas.
- **Avaliação pendente** — Verificar a troca de poses nas entradas e saídas a partir da postura parada e da caminhada agachada. Estado aberto.

## 18. ANIM-014 — Tatuagem no braço dianteiro durante o jab

- **Data** — 09/12/2026.
- **Observado na folha** — Em `attack_1_005.png`, o braço dianteiro estendido tem marcas semelhantes às tatuagens, enquanto o braço próximo continua tatuado na guarda. O sprite-mestre reserva as tatuagens ao braço direito anatômico.
- **Tratamento** — A arte fornecida foi preservada. O desvio está no desenho de origem.
- **Avaliação pendente** — Conferir a visibilidade do detalhe durante a reprodução. Estado aberto.

## 19. ANIM-015 — Mudança de guarda na passagem do jab para o cross

- **Data** — 09/12/2026.
- **Observado nas prévias** — `attack_1_008.png` termina com as mãos baixas. `attack_2_001.png` começa com as mãos na guarda e a base mais aberta, o que pode produzir um salto de pose no encadeamento.
- **Tratamento** — As duas poses e a ordem dos oito quadros por golpe foram preservadas.
- **Avaliação pendente** — Conferir a passagem em jogo, à velocidade configurada. Estado aberto.

## 20. ANIM-016 — Grade nominal corta silhuetas nas folhas de morte

- **Data** — 09/12/2026.
- **Observado nas folhas** — O fundo contém resíduos desconectados com alfa baixo. Cortes verticais e horizontais da grade nominal atravessam algumas poses. A separação entre as duas últimas poses de `death_2` é perceptível em um limiar de alfa, mas os resíduos muito tênues se conectam no original.
- **Tratamento** — Os cortes seguem os espaços entre as silhuetas e preservam a ordem das duas linhas. A preparação separa os resíduos do corpo, aplica uma única escala proporcional por folha e compensa os apoios no pivô comum.
- **Verificação** — Os 20 PNGs foram conferidos em fundos claro e escuro. A continuidade das quedas em jogo segue pendente.

## 21. ANIM-017 — Resíduos de alfa e diferença de acabamento nas artes do dummy

- **Data** — 09/12/2026.
- **Observado nos originais** — `dummy-hurt.png` mede 2172 × 724 px e contém resíduos de alfa baixo junto às bordas da grade. A base da reação é ligeiramente mais larga e tem uma plaqueta clara que não aparece em `dummy-idle.png`.
- **Tratamento** — Os quatro quadros de reação foram extraídos em células de 543 × 724 px, com limpeza de alfa fora da silhueta, redução proporcional única para a folha e alinhamento pelo eixo da base. Os cinco PNGs finais compartilham o pivô (256, 448) e a linha de contato Y = 448. O acabamento de cada arte foi preservado.
- **Verificação** — Os recortes foram conferidos em fundos claro e escuro. A diferença de acabamento permanece visível nos quadros individuais. A avaliação da transição à velocidade de jogo segue pendente.

## 22. ANIM-018 — Quadros adjacentes na arte da árvore humanoide

- **Data** — 09/12/2026.
- **Observado nas folhas** — Os oito quadros de cada ataque e da morte ocupam uma linha com espaçamento irregular. Divisões retas e equidistantes atravessam folhas, braços estendidos ou partes das poses caídas. No walk, as raízes de quadros adjacentes encostam nos pares 001/002, 002/003, 005/006 e 006/007. A primeira pose também chega à borda esquerda do original. As folhas têm resoluções e linhas de chão distintas.
- **Tratamento** — Os 40 recortes mantêm a ordem e os pixels das silhuetas em seus arquivos derivados. Os recortes seguem os espaços entre poses e as junções estreitas das raízes. Marcas tênues fora das poses, na margem esquerda de `attack_2` e na última linha de `walk`, ficaram fora dos recortes. As folhas originais foram preservadas. O pivô proporcional e a escala de apresentação compensam a resolução de cada folha.
- **Limitação** — Onde raízes vizinhas se fundem, a folha não contém a borda individual de cada pose. O recorte conserva a junção disponível, sem reconstrução artística. As duas poses de impacto das fontes são muito parecidas, embora as sequências de preparação e retorno sejam distintas.
- **Verificação** — Os recortes foram inspecionados em fundos claro e escuro. A aprovação visual dos ciclos e da distinção dos braços durante o impacto segue pendente.
