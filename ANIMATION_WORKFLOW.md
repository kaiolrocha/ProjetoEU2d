# ANIMATION_WORKFLOW — Processo de produção e validação

**Projeto:** ProjetoEU2d  
**Versão:** 1.0  
**Motor:** Godot 4.x  
**Método:** animação quadro a quadro com apoio de geração de imagens por IA

> Este processo é obrigatório para cada nova animação ou revisão. Ler `ANIMATION_SPEC.md` e `ANIMATION_ERRORS.md` antes de iniciar e novamente antes de aprovar o resultado. A documentação é fonte de regras; imagens experimentais não substituem o sprite-mestre aprovado.

## 1. Princípios de trabalho

- Trabalhar em uma família de animações por vez, sem produzir dezenas de quadros antes de validar a base.
- Gerar poses-chave antes de intermediários. Qualidade, consistência e transições têm prioridade sobre o número de frames.
- Manter referência visual original em todas as gerações. Não encadear imagens sem o sprite-mestre, pois a identidade pode se degradar gradualmente.
- Separar produção artística, preparação técnica dos PNGs e implementação na Godot. Uma animação visualmente boa pode estar implementada de forma errada; um problema de recorte não se resolve com código de movimentação.
- Não considerar um PNG ou GIF gerado como automaticamente pronto para uso. A IA pode desrespeitar grade, medidas, anatomia e transparência apesar de instruções precisas.
- Não substituir recursos aprovados por versões experimentais sem preservar a possibilidade de retorno.

## 2. Etapa 0 — Preparação e leitura obrigatória

Antes de cada geração:

- [ ] Ler a versão atual de `ANIMATION_SPEC.md`.
- [ ] Ler `ANIMATION_ERRORS.md` e identificar os erros aplicáveis à animação atual.
- [ ] Verificar o sprite-mestre e as referências aprovadas.
- [ ] Identificar a animação, o quadro ou intervalo de quadros solicitado.
- [ ] Confirmar quais recursos já existem e quais foram aprovados.
- [ ] Identificar a pose de entrada e a pose de saída da sequência, incluindo sua relação com outras animações.

Se o trabalho ocorrer em outra conversa, anexar os três arquivos ou mantê-los disponíveis nas fontes do ProjetoEU2d. Anexar também a arte conceitual e o sprite-mestre, além das poses-chave relevantes. Não depender exclusivamente da descrição de uma conversa anterior.

Se faltar uma referência essencial, não inventar proporções ou declarar uma imagem como aprovada. Produzir apenas um estudo provisório identificado como tal ou solicitar a referência, conforme o contexto.

## 3. Etapa 1 — Aprovação do sprite-mestre (uma vez por versão visual)

1. Selecionar a arte conceitual aprovada como referência de identidade.
2. Criar um sprite inteiro em pose neutra, em perfil para a direita, sem cenário ou efeito externo.
3. Preparar o PNG no canvas final conforme `ANIMATION_SPEC.md`.
4. Posicionar o eixo de referência no pivô previsto; medir altura neutra, largura da silhueta, cabeça, tronco, membros e pontos de apoio.
5. Registrar as medidas reais na seção 2.1 da especificação. Validar se o canvas acomoda também uma pose de ataque de alcance máximo.
6. Aprovar visualmente o sprite-mestre e preservá-lo sem modificações durante a produção das sequências.

A altura nominal e o canvas iniciais são propostas. Se a referência exigir revisão, atualizar a especificação antes de gerar em volume. Não redefinir as dimensões silenciosamente de uma geração para outra.

**Saída:** `player_master.png`, referência técnica medida, arte conceitual preservada e padrão de canvas aprovado.

## 4. Etapa 2 — Planejar a animação

Preencher uma ficha simples antes de gerar:

```markdown
### Plano de animação
- ID da animação:
- Versão:
- Objetivo visual e mecânico:
- Sprite-mestre utilizado:
- Pose de entrada:
- Poses-chave e ordem:
- Pose de saída / retorno ao início:
- Quantidade inicial de quadros:
- Quantidade de quadros por imagem de origem:
- FPS inicial:
- Repetição: sim / não / segurar último
- Evento físico ou de combate associado:
- Animações anteriores e seguintes:
- Erros ANIM-XXX a prevenir:
- Critérios específicos de aceitação:
```

Definir o movimento em termos de poses, e não apenas de quantidade de frames. Exemplo: para walk, alternar contato, absorção, passagem e elevação dos dois lados. Para jump, definir separadamente preparação, subida, queda e aterrissagem; não planejar uma sequência única para repetir durante todo o salto.

### Plano de animação

- **ID da animação:** `idle`
- **Versão:** 1.0
- **Objetivo visual e mecânico:** representar o personagem parado, respirando naturalmente, sem deslocamento horizontal, troca de apoio ou movimentos exagerados.
- **Sprite-mestre utilizado:** `player_master.png` — aprovado em 09/12/2026.
- **Pose de entrada:** pose neutra idêntica ao sprite-mestre, olhando para a direita, braços relaxados e pés apoiados no chão.
- **Poses-chave e ordem:**
  1. Pose neutra original.
  2. Início da inspiração.
  3. Expansão discreta do tórax.
  4. Ápice da inspiração, com elevação mínima dos ombros.
  5. Expiração gradual.
  6. Aproximação da pose neutra.
- **Pose de saída / retorno ao início:** retorno suave à pose neutra do sprite-mestre, sem salto perceptível entre o último e o primeiro quadro.
- **Quantidade inicial de quadros:** 6.
- **Meta de refinamento:** 12 a 16 quadros.
- **Quantidade de quadros por imagem de origem:** 1, para maximizar a consistência e evitar fragmentos de outros quadros.
- **FPS inicial:** 8, com duração individual dos quadros ajustável.
- **Duração desejada do ciclo:** aproximadamente 3 segundos.
- **Repetição:** sim — loop contínuo.
- **Evento físico ou de combate associado:** nenhum. A animação não deverá alterar a posição, velocidade ou colisão do personagem.
- **Animações anteriores e seguintes:** `walk`, `run`, `jump_start`, `land`, `crouch_enter`, `crouch_exit`, `attack_1` e `attack_2`.
- **Erros ANIM-XXX a prevenir:**
  - ANIM-001 — deslocamento involuntário durante o idle.
  - ANIM-002 — fragmentos de outros quadros.
  - ANIM-003 — inconsistência de escala.
- **Critérios específicos de aceitação:**
  - Pés absolutamente estáveis.
  - Quadril sem deslocamento lateral.
  - Respiração natural e discreta.
  - Identidade visual idêntica ao sprite-mestre.
  - Tatuagens exclusivamente no braço direito.
  - Ausência de deformações anatômicas.
  - Ausência de alterações de escala.
  - Transição imperceptível entre o último e o primeiro quadro.
  - Canvas, transparência e pivô conforme a especificação.
  - Reprodução de pelo menos cinco ciclos consecutivos sem erros visuais.

## 5. Etapa 3 — Gerar e aprovar poses-chave

As poses-chave são os desenhos essenciais que definem a ação. Os intermediários só devem ser criados depois que elas estiverem coerentes.

1. Anexar o sprite-mestre, a arte conceitual se necessária e as poses-chave já aprovadas.
2. Descrever a pose desejada, o lado anatômico dos membros, o ponto de apoio e a relação com o quadro anterior e seguinte.
3. Gerar um quadro individual ou uma folha de até quatro quadros, respeitando a grade e as margens especificadas.
4. Conferir o rosto, roupas, proporções, membros, perspectiva, transparência e alcance do movimento.
5. Comparar cada pose ao sprite-mestre e às poses vizinhas; aprovar, solicitar correção pontual ou refazer.

Se houver fragmentos, membros cortados, troca de roupas ou escala incorreta, rejeitar a pose antes de criar intermediários. Não tentar completar a animação a partir de poses-chave defeituosas.

### Prompt reutilizável para geração de imagens

Copiar o bloco abaixo e substituir os campos entre colchetes em cada pedido. As referências devem acompanhar o prompt.

```text
ProjetoEU2d — produção de animação quadro a quadro.

Antes de gerar qualquer imagem, consulte ANIMATION_SPEC.md,
ANIMATION_ERRORS.md e ANIMATION_WORKFLOW.md. Respeite o padrão
vigente e os erros já documentados.

Referência principal: sprite-mestre aprovado anexado.
Referências complementares: arte conceitual e poses aprovadas anexadas.
Animação: [ID].
Quadros solicitados: [intervalo e quantidade].
Pose/ação de cada quadro, em ordem: [descrever individualmente].
Pose anterior e seguinte: [descrever ou indicar anexos].
Erros específicos a prevenir: [IDs e cuidados].

Mantenha rigorosamente a identidade do personagem: rosto, cabelo,
roupas, calçados, detalhes, estilo, iluminação, perspectiva e escala
anatômica. Perfil voltado para a direita, personagem inteiro.
O movimento é in-place: não desenhe a trajetória física pelo canvas.
Use o eixo de referência e o alinhamento do sprite-mestre.
Permita variações de silhueta apenas quando decorrentes da pose.

Formato: [quadro individual ou grade 2 x 2 com quatro quadros].
Em grade, use células iguais e ordem esquerda-direita, cima-baixo.
Cada personagem deve caber completamente em sua própria célula,
com margem transparente; nenhum fragmento pode invadir outra célula.
Respeite a escala e as dimensões de referência descritas na SPEC.
Fundo realmente transparente, sem cenário, sombras externas, texto,
numeração, linhas de grade ou marcas desenhadas.

Gere somente os quadros solicitados. Não invente outros movimentos,
atributos ou efeitos. Não altere a pose de entrada/saída aprovada.
O resultado será revisado e recortado antes de ser aceito no jogo.
```

O prompt não garante precisão em pixels. Medidas exatas devem ser conferidas e, quando possível, normalizadas na etapa técnica.

## 6. Etapa 4 — Produzir quadros intermediários

- Usar o sprite-mestre e as duas poses-chave entre as quais o movimento acontece.
- Descrever a posição intermediária dos membros, evitando simplesmente pedir uma variação aleatória.
- Trabalhar em lotes pequenos, preferencialmente até quatro quadros por imagem ou individualmente quando a ação tiver grandes extensões.
- Conferir se há progressão temporal coerente, aceleração e desaceleração, sem saltos de posição.
- Não adicionar novos quadros apenas para aumentar a contagem. Um impacto pode precisar de movimento rápido e uma pose sustentada pode precisar de duração maior.
- Evitar duplicar a primeira pose no último quadro de um ciclo, salvo quando a duração dessa pausa for intencional.

**Saída:** sequência de imagens de origem com poses-chave e intermediários aprovados visualmente, ainda não necessariamente prontos para importação.

## 7. Etapa 5 — Recorte, limpeza e normalização

### 7.1. Preparar os PNGs

1. Preservar a imagem original em `source/` ou pasta equivalente.
2. Medir a resolução real, conferir transparência e identificar a grade.
3. Recortar células usando coordenadas inteiras, sem sobreposição. Em uma grade 2 × 2, dividir largura e altura por dois somente se ambas permitirem células iguais.
4. Inspecionar cada PNG isolado em fundo claro e escuro; verificar cantos, bordas, alfa, restos de outras células e partes cortadas.
5. Aplicar o padrão de canvas final e a escala uniforme de referência do sprite-mestre. Usar reamostragem de boa qualidade se houver redução.
6. Alinhar o pivô com translação quando necessário; não centralizar automaticamente pela caixa da silhueta. Em idle, verificar os pontos de apoio dos pés; em movimento, respeitar as poses planejadas.
7. Salvar PNG RGBA com nome sequencial. Manter o original e a versão final separados.

Se um fragmento estiver fundido ao personagem ou a anatomia estiver errada, refazer o quadro. Não apagar regiões da imagem sem verificar se pertencem legitimamente ao corpo.

### 7.2. Verificação técnica automatizável

O Codex pode criar um pequeno utilitário de inspeção/recorte, se útil, sem dependências desnecessárias. Ele deve:

- listar dimensões e modo de cor de cada PNG;
- validar quantidade e sequência dos nomes;
- detectar alfa nas margens e sugerir inspeção de componentes desconectados suspeitos;
- avisar sobre arquivos vazios, fundo opaco, dimensões inesperadas e células que não cabem na grade;
- produzir um relatório sem alterar automaticamente arquivos aprovados;
- não redimensionar cada desenho para igualar a altura de sua caixa delimitadora.

A detecção de componentes desconectados é apenas um alerta: partes legítimas de um desenho podem não estar conectadas no canal alfa. A verificação visual continua obrigatória.

## 8. Etapa 6 — Prévia artística

Usar um editor com onion skin (sobreposição de quadros) ou uma prévia animada para revisar:

- posição do pivô e estabilidade dos apoios;
- continuidade do rosto, cabeça, tronco, roupa e membros;
- escala anatômica em comparação com o sprite-mestre;
- ritmo e naturalidade, em velocidade normal e lenta;
- continuidade do loop ou compatibilidade da última pose com a animação seguinte.

Uma prévia GIF ou vídeo é somente ferramenta de inspeção. Os arquivos finais de produção são os PNGs individuais; não extrair frames de uma prévia comprimida para substituir os originais.

Se a prévia falhar, voltar à etapa correspondente: pose incorreta → geração; fragmento → recorte; tremor → alinhamento/pose; ritmo → revisão de quadros e duração. Não aprovar por quantidade de frames.

## 9. Etapa 7 — Implementação na Godot

1. Adicionar apenas os PNGs aprovados visualmente à pasta da sequência ativa.
2. Configurar `AnimatedSprite2D` e `SpriteFrames`, com nomes, ordem, FPS e loop definidos na especificação.
3. Manter o mesmo pivô, offset e escala global. Conferir a origem real do `CharacterBody2D` antes de alterar o offset.
4. Ajustar estados e transições sem reiniciar continuamente as animações.
5. Sincronizar salto com velocidade vertical e contato físico; agachamento com estado do comando; ataque com eventos de impacto e término quando aplicáveis.
6. Preservar controles, gravidade, colisões, câmera e outras funcionalidades já existentes. Não ampliar o escopo para compensar animações faltantes.
7. Testar `flip_h` para garantir que o personagem não se desloque ao inverter a direção.

### Prompt reutilizável para o Codex

```text
Analise a cena, os scripts e os recursos atuais do ProjetoEU2d.
Leia ANIMATION_SPEC.md, ANIMATION_ERRORS.md e ANIMATION_WORKFLOW.md
antes de editar qualquer arquivo. Implemente somente a animação
[família / ID] usando os PNGs já disponíveis e aprovados.

Verifique as dimensões reais, a ordem dos quadros, o pivô, o alfa,
as margens e a compatibilidade com o sprite-mestre. Reporte desvios
em vez de mascará-los com escala individual por animação.

Configure AnimatedSprite2D/SpriteFrames e adapte os estados e as
transições necessários, preservando a movimentação e física existentes.
Não gere arte nova, não apague backups e não adicione funcionalidades
fora do escopo. Teste os casos relevantes de ANIMATION_ERRORS.md.

Informe os arquivos alterados, parâmetros de animação, testes
executados, problemas pendentes e recursos ausentes. Atualize STATUS.md
com o progresso efetivamente verificado e registre novos erros no
ANIMATION_ERRORS.md. Não declare aprovado o que não foi testado.
```

## 10. Etapa 8 — Testes de jogabilidade e regressão

| Grupo | Cenários mínimos |
|---|---|
| Idle | 5 ciclos sem comando; comparação com sprite-mestre |
| Walk | 5 ciclos por direção; partir, parar e inverter rapidamente |
| Escala | Alternar idle/walk e outras animações em poses equivalentes |
| Jump | Salto parado e em movimento; queda de plataforma; aterrissagem |
| Crouch | Entrar, manter, andar, parar, inverter e sair; comandos rápidos |
| Attack | Soco 1, soco 2 em combo, recuperação e ambas as direções |
| Transições | Verificar início e fim de cada sequência com estados vizinhos |
| Integridade | Conferir ausência de fragmentos, cortes, halos e quadros ausentes |

Registrar resultado observado, não apenas o resultado esperado. Testar com o cenário já existente; não criar uma fase completa apenas para verificar animações.

## 11. Etapa 9 — Aprovação e manutenção

Uma animação só é considerada aprovada depois de:

- [ ] Poses-chave e intermediários revisados.
- [ ] PNGs normalizados, limpos, numerados e inspecionados.
- [ ] Prévia artística validada.
- [ ] Importação e configuração na Godot verificadas.
- [ ] Testes específicos da animação realizados.
- [ ] Regressões aplicáveis do arquivo de erros verificadas.
- [ ] `STATUS.md` atualizado com o resultado real.

Usar estados distintos: planejada → em produção → arte revisada → importada → testada → aprovada. Um problema identificado após aprovação reabre a animação para revisão. Manter o backup da última sequência estável, de preferência no controle de versão ou em uma pasta de trabalho fora dos recursos ativos.

### Ficha de validação

```markdown
### Validação de [ID] — [versão]
- Data:
- Sprite-mestre / versão:
- Arquivos finais:
- Quadros / canvas / FPS / loop:
- Pivô e escala verificados:
- Prévia artística:
- Testes na Godot realizados:
- Erros ANIM-XXX verificados:
- Resultado observado:
- Pendências:
- Estado:
```

## 12. Ordem inicial de produção

| Ordem | Família | Entrega esperada |
|---:|---|---|
| 0 | Sprite-mestre | Identidade e padrão técnico aprovados |
| 1 | Idle | Primeiro ciclo estável, sem deslocamento |
| 2 | Walk | Ciclo completo, limpo e com mesma escala do idle |
| 3 | Jump | Preparação, subida, queda e aterrissagem sincronizadas |
| 4 | Crouch | Entrada, permanência, caminhada e saída |
| 5 | Attack | Dois socos alternados, transições e recuperação |
| 6 | Refinamento | Mais quadros, corrida ou apex separado se necessário |

Não produzir todas as animações definitivas antes de aprovar idle e walk na Godot. Eles validam o padrão de escala, recorte, alinhamento e transição que será reutilizado no restante do projeto.

## 13. Abertura de uma nova conversa

```text
Vamos produzir as animações quadro a quadro do ProjetoEU2d.
Antes de gerar qualquer imagem, leia ANIMATION_SPEC.md,
ANIMATION_ERRORS.md e ANIMATION_WORKFLOW.md e consulte a arte
conceitual e o sprite-mestre anexados. Trabalhe uma animação por vez,
começando pela etapa atualmente pendente. Use as referências aprovadas,
não repita os erros documentados e não considere os sprites prontos
sem revisão visual e validação técnica.
```
