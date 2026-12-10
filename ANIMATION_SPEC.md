# ANIMATION_SPEC — Especificações de animação

**Projeto:** ProjetoEU2d  
**Versão** — 1.9 · parâmetros vigentes de locomoção e combate\
**Motor:** Godot 4.x  
**Técnica:** animação 2D quadro a quadro (frame-by-frame)  
**Arquivos complementares:** `ANIMATION_ERRORS.md` e `ANIMATION_WORKFLOW.md`

> Leitura obrigatória antes de gerar, editar, recortar, importar ou substituir qualquer quadro. O sprite-mestre aprovado estabelece as medidas de referência para as próximas animações. Mudanças nessas medidas exigem uma revisão global.

## 1. Objetivo e escopo

Produzir animações detalhadas, naturais, expressivas e consistentes para o personagem principal, mantendo o estilo da arte conceitual aprovada. A prioridade é a qualidade visual e a integração correta com a jogabilidade, não a quantidade de imagens.

O jogo continuará inicialmente com uma ou duas fases. O sistema de animação pode ser mais elaborado, mas não deve exigir novas mecânicas de jogo desnecessárias. Os antigos recursos esqueléticos podem ser preservados como backup, fora da cena ativa.

## 2. Identidade visual e sprite-mestre

- Utilizar a arte conceitual aprovada como referência de identidade e o sprite-mestre aprovado como referência técnica de proporções, escala, cor e enquadramento.
- Criar um sprite-mestre em pose neutra, corpo inteiro, em perfil voltado para a direita, pés apoiados no chão e expressão natural.
- Preservar rosto, cabelo, tom de pele, idade aparente, biotipo, roupa, calçados, acessórios, materiais, contornos e acabamento visual.
- Preservar o lado anatômico de cada braço e perna e a posição de detalhes assimétricos (se existirem). Não trocar partes entre membros.
- Manter câmera, perspectiva, iluminação e estilo de desenho constantes. Não acrescentar sombras externas, cenário, texto, numeração ou efeitos especiais ao sprite do corpo.
- Não alterar a identidade para tornar uma pose mais fácil de gerar. Uma pose incorreta deve ser refeita.
- Usar o sprite-mestre em **toda geração**, acompanhado das poses-chave aprovadas da animação em produção. O quadro anterior sozinho não é referência suficiente, pois erros podem se acumular.
- O desenho deve representar o personagem inteiro. Não voltar ao recorte em peças articuladas como método principal.

### 2.1. Referência técnica a registrar ao aprovar o sprite-mestre

| Medida | Registro |
|---|---|
| Arquivo-mestre | `player_master.png` |
| Arte conceitual de origem | `arte_conceitual.webp`, segunda vista de corpo inteiro (perfil para a direita) |
| Canvas final | 512 × 512 px, PNG RGBA |
| Altura neutra | 320 px (suporte alfa não nulo, Y = 128 a 447) |
| Largura da silhueta neutra | 64 px (X = 228 a 291, alfa > 0); 63 px com alfa ≥ 128 |
| Caixa delimitadora (limites exclusivos à direita e abaixo) | (228, 128, 292, 448) |
| Largura da cabeça e do tronco | 39 px e 55 px, respectivamente; máximos horizontais na vista de perfil, alfa ≥ 128 |
| Comprimento aparente dos braços | Braço superior ≈ 52 px; antebraço ≈ 49 px; mão ≈ 26 px |
| Comprimento aparente das pernas | Coxa ≈ 67 px; perna inferior ≈ 70 px, sem o pé |
| Posição de referência do quadril | ≈ (256, 285) |
| Pontos de referência dos pés | Calcanhar próximo ≈ (232, 445); ponta próxima ≈ (285, 442); limite inferior exclusivo Y = 448 |
| Pivô / eixo de referência | (256, 448); linha do chão Y = 448 |
| Margens transparentes | Esquerda 228 px; direita 220 px; superior 128 px; inferior 64 px |
| Paleta e detalhes assimétricos | Cores amostradas abaixo; três tatuagens no braço direito anatômico do personagem, braço esquerdo sem tatuagens |
| Estado da referência | PNG aprovado visualmente pelo usuário em 09/12/2026. Validação da pose de ataque de alcance máximo pendente. |

**Registro de preparação — 09/12/2026**

- Método: extração direta da vista lateral da arte conceitual, remoção do fundo cinza e da sombra de contato, tratamento das bordas e uma redução proporcional para a altura de 320 px. Não houve nova geração artística.
- O eixo foi escolhido a partir do centro aparente do quadril na vista de perfil, não do centro da caixa delimitadora.
- As medidas de articulações são estimativas visuais 2D do desenho, não medidas anatômicas reais nem coordenadas de rig. Referências aproximadas: ombro (246, 190), cotovelo (251, 242), punho (265, 289), quadril (256, 285), joelho (254, 352), tornozelo (249, 422).
- Identidade visual: cabelo preto cacheado, olhos castanho-escuros, camiseta preta, calça cargo preta, tênis escuro e corrente prateada. Preservar a ampulheta parcialmente coberta pela manga, o frasco de veneno próximo ao cotovelo e a rosa dos ventos no antebraço direito.
- A arte conceitual é a fonte de identidade; `player_master_source.png` é o recorte de origem em resolução maior, útil como apoio visual, mas não deve ser importado como frame final.
- Verificação do alcance: braço superior + antebraço + mão ≈ 127 px. Com o ombro neutro em X ≈ 246, uma extensão horizontal teórica chega a X ≈ 373; considerando o limite útil X = 504, há cerca de 131 px de folga nessa estimativa. Isso não substitui a validação de uma pose real de alcance máximo, com rotação de tronco e deslocamento postural.
- O espelhamento simples por `flip_h` pode trocar a aparência dos lados anatômicos. Se for exigida fidelidade das tatuagens em ambas as direções, usar arte própria para o perfil oposto; a decisão permanece pendente.
- Preservar a escala anatômica de referência nos próximos quadros. A adequação do canvas à pose de ataque de alcance máximo segue pendente.

**Amostras aproximadas de cor** (medianas de regiões da arte conceitual; o sombreado varia): Cabelo `#1F1A1A`; Pele `#CF9275`; Camiseta `#262326`; Calça `#232124`; Tênis `#282626`; Sola `#A79E9F`.

A largura da silhueta, a altura aparente e a posição dos membros **podem variar naturalmente com a pose**. O que deve permanecer fixo é a escala anatômica do personagem. Não esticar um personagem agachado para que ele tenha a altura de um personagem em pé; não comprimir um soco para que ele tenha a largura da pose neutra.

## 3. Padrão técnico das imagens

### 3.1. Dimensões e posicionamento

Os valores abaixo são o padrão dos arquivos finais. Coordenadas em pixels, origem no canto superior esquerdo, X para a direita e Y para baixo.

| Parâmetro | Padrão |
|---|---|
| Canvas final por quadro | 512 × 512 px |
| Altura de referência em pé | 320 px |
| Origem/pivô de referência no canvas | X = 256, Y = 448 |
| Linha do chão | Y = 448 (sola encostada nessa linha) |
| Topo aproximado da cabeça em pose neutra | Y = 128 |
| Margem inferior nominal | 64 px |
| Margem de segurança das bordas | Mínimo de 8 px transparentes, salvo revisão formal do canvas |
| Direção original | Direita |
| Formato final | PNG RGBA, transparência real, sem fundo desenhado |
| Escala visual na Godot | Única para todas as animações; definida no personagem após teste |

A origem X = 256 representa o eixo de referência do personagem, não o centro da caixa delimitadora da silhueta. O corpo pode projetar-se à frente ou atrás desse eixo em uma passada ou golpe. Em idle os pés apoiados devem permanecer fixos; na caminhada o contato alterna de acordo com a passada.

Não centralizar cada quadro pela caixa delimitadora, cortar a imagem rente ao personagem ou redimensionar cada quadro de acordo com sua altura aparente. Essas operações causam tremedeira, mudança de tamanho e perda de referência. Usar translação, quando necessária, sem alterar a escala anatômica. Corrigir deformações na arte, não escondê-las com redimensionamento automático.

Se o golpe mais largo não couber no canvas, revisar o padrão global antes de produzir em volume. Não criar um canvas especial para uma animação sem configurar e validar pivôs equivalentes.

### 3.2. Spritesheets e arquivos de origem

- Preferência: até quatro quadros por imagem de origem, em grade 2 × 2, com ordem da esquerda para a direita e de cima para baixo.
- Resolução desejada de origem: 2048 × 2048 px (1024 × 1024 por célula), se o gerador entregar essas dimensões de fato. Resolução de geração não é garantia de detalhe ou de consistência.
- Cada célula deve ter dimensões iguais, fundo transparente, margem suficiente e um único personagem completo. Nunca permitir que um membro invada a célula vizinha.
- Caso a IA não respeite grade, margens ou anatomia, gerar quadros individuais em vez de insistir em spritesheets.
- Verificar a dimensão real antes de recortar. Não presumir que a imagem entregue possui a resolução solicitada. A divisão deve produzir células iguais; se não for possível, corrigir a imagem ou refazer a geração.
- Em uma imagem 2048 × 2048 com grade 2 × 2, as origens de recorte são (0,0), (1024,0), (0,1024), (1024,1024). A última coordenada de cada área é exclusiva.
- Recortar cada célula sem incorporar bordas da célula vizinha. Inspecionar o canal alfa e os quatro cantos do resultado.
- Normalizar o canvas e aplicar a redução uniforme de escala definida a partir do sprite-mestre. Não usar ajuste automático ao conteúdo em cada quadro.
- Preservar as imagens de origem separadamente dos PNGs finais. Usar PNG individual por quadro na primeira implementação para facilitar revisão e troca.

### 3.3. Transparência e acabamento

- Fundo realmente transparente, não um padrão quadriculado desenhado pela IA.
- Não deixar fragmentos de outros quadros, halos de remoção de fundo, manchas, duplicações, pixel isolado ou partes de membros indevidas.
- Verificar em fundos claro e escuro. Uma imagem aparentemente limpa em fundo branco pode revelar contornos indesejados em fundo escuro.
- Manter o antialiasing do estilo ilustrado; não converter o personagem em pixel art. Evitar reamostragem sucessiva.

## 4. Catálogo inicial de animações

Quantidades e FPS são metas de produção, não exigências absolutas. Primeiro aprovar as poses-chave e um ciclo mínimo funcional; expandir somente se houver ganho perceptível de qualidade. FPS de animação é independente da taxa de quadros do jogo. Duração aproximada = quantidade de quadros / FPS, quando a duração de todos os quadros é igual.

| ID | Quadros iniciais → meta | FPS inicial | Repetição | Função |
|---|---:|---:|---|---|
| `idle` | 4 únicos, 6 na sequência atual | 2 | Sim | Respiração sutil em pé |
| `walk` | 8 únicos, 8 na sequência atual | 12 | Sim | Ciclo completo de caminhada |
| `run` | 8 → 12–16 | 16–20 | Sim | Corrida, se implementada |
| `run_start` | 4 | 16 | Não | Partida da corrida |
| `run_stop` | 4 | 8 | Não | Frenagem da corrida |
| `jump_start` | 4 | 24 | Não | Preparação e impulso |
| `jump_rise` | 2 | 12 | Não; segurar último | Subida no ar |
| `jump_apex` | 2 | 10 | Não; segurar último | Transição perto de velocidade vertical zero |
| `jump_fall` | 4 | 12 | Não; segurar último | Queda sem novo impulso |
| `land` | 4 | 20 | Não | Absorção do impacto |
| `crouch_enter` | 4 | 20 | Não | Abaixar |
| `crouch_idle` | 4 | 4 | Sim | Permanecer agachado |
| `crouch_walk` | 8 | 10 | Sim | Andar agachado |
| `crouch_exit` | 4 | 20 | Não | Levantar |
| `attack_1` | 8 | 20 | Não | Jab com o braço dianteiro |
| `attack_2` | 8 | 16 | Não | Cross com o braço traseiro |
| `hurt` | 4 | 12 | Não | Reação genérica a dano não fatal |
| `death` | 8 | 12 | Não; segurar último | Queda para trás por impacto frontal ou sem direção |
| `death_2` | 8 | 12 | Não; segurar último | Queda para frente por impacto traseiro |

**Animações integradas ao controlador:** 19. Chute e esquiva permanecem fora do escopo atual.

## 5. Direção de movimento por animação

### 5.1. Idle — parado

- O personagem permanece no mesmo lugar. Não é uma caminhada em velocidade reduzida.
- Movimento principal: expansão e retração discretas do tórax e pequenas variações de ombros; cabeça e cabelo podem reagir sutilmente se coerentes com o estilo.
- Pés plantados, sem trocar apoio, deslizar ou mudar de posição involuntariamente. Quadril estável, sem translação lateral periódica.
- Poses-chave: neutra → inspiração → ápice da inspiração → expiração → retorno à neutra.
- A passagem do último para o primeiro quadro deve ser suave. Não duplicar desnecessariamente o quadro inicial no fim do ciclo.
- O quadro `idle_001.png` é uma cópia exata do sprite-mestre aprovado. Os quadros `idle_002.png` a `idle_004.png` vêm, nessa ordem, das células superior direita, inferior esquerda e inferior direita de `novos-movimentos/idle.png`. A preparação usa a mesma redução proporcional e o mesmo alinhamento de apoio nos três recortes.
- Sequência em `SpriteFrames`: `idle_001.png` → `idle_002.png` → `idle_003.png` → `idle_004.png` → `idle_003.png` → `idle_002.png`. A expiração referencia os mesmos PNGs da inspiração em ordem inversa.
- Quatro PNGs RGBA de 512 × 512 px, perfil para a direita, fundo transparente, altura neutra de referência de 320 px e pivô (256, 448) sobre a linha do chão Y = 448.
- Loop a 2 FPS, com seis posições de 0,5 s cada e ciclo de 3 s. A reprodução começa ao entrar no estado parado no chão, depois da verificação das ações prioritárias.
- No `AnimatedSprite2D` centralizado, o idle usa posição local (0, 0), escala uniforme 0,515 e offset (0, −192). A escala aproxima a altura visual do idle experimental. As sequências experimentais usam a transformação da cena.
- Implementado em 09/12/2026 e aguardando avaliação visual pelo usuário.

### 5.2. Walk e run — locomoção

- Produzir um ciclo completo com passada de ambos os lados, alternando braços e pernas de maneira natural.
- Poses-chave da caminhada: contato A → absorção → passagem → elevação → contato B → absorção → passagem → elevação.
- Manter o mesmo tamanho anatômico do idle. Oscilação vertical natural é permitida; encolhimento global não é.
- O pé de apoio deve parecer fixo no mundo durante o contato. A animação é criada no lugar (in-place); a Godot desloca o personagem.
- Ajustar FPS da caminhada e velocidade horizontal em conjunto para reduzir deslizamento dos pés no cenário.
- A corrida, caso implementada, pode possuir inclinação maior, passos mais longos e breve fase aérea; não é apenas uma caminhada acelerada.

**Implementação de walk v2.0**

- Folha RGBA `novos-movimentos/walk.png`, também presente em `sprites/player/walk/walk.png` no projeto Godot. A imagem mede 1774 × 887 px. A grade útil de 1772 × 886 px contém oito células de 443 × 443 px, em quatro colunas e duas linhas. Dois pixels excedentes à direita e um embaixo ficam fora do recorte.
- Redução proporcional única de 443 para 345 px por célula (fator aproximado de 0,779), estimada pela comparação com `player_master.png`. As células reduzidas usam a mesma translação (82, 115) em canvas de 512 × 512 px, com eixo X = 256 e referência do chão em Y = 448. A altura visível varia de 312 a 320 px conforme a pose.
- `SpriteFrames` usa somente os oito PNGs RGBA individuais de `sprites/player/walk/`, na ordem `walk_001.png` a `walk_008.png`, da esquerda para a direita e de cima para baixo. A direção original é a direita.
- Loop a 12 FPS e velocidade de reprodução 1,0, com ciclo de aproximadamente 0,67 s. `idle` e `walk` compartilham posição local (0, 0), escala 0,515 e offset (0, −192) no `AnimatedSprite2D` centralizado. A direção usa `flip_h` e a velocidade vigente é de 200 u/s em `player.gd`, sem override da cena.
- Avaliação visual na Godot pendente, incluindo a assimetria das poses de balanço registrada em ANIM-009.

### 5.3. Jump — salto e aterrissagem

- Separar preparação, impulso, subida, ápice, queda e aterrissagem. Não reproduzir um spritesheet de salto completo em loop no ar.
- `jump_start`: flexão e impulso. A flexão ocorre antes da decolagem. Se houver antecipação real, a lógica deve disparar o impulso físico no quadro/evento de decolagem; se o salto for instantâneo, não manter uma flexão de preparação depois de sair do chão.
- `jump_rise`: pose de subida coerente, sem simular novo impulso. Segurar último quadro se a subida durar mais que a animação.
- `jump_apex`: transição perto de velocidade vertical zero, dentro da margem configurável `jump_apex_speed_margin` (80 px/s inicialmente). A física pode encerrar a fase antes do fim da sequência.
- `jump_fall`: pose aérea de queda. Ao perder o contato com uma plataforma durante a locomoção ou a preparação, entrar diretamente em queda.
- `land`: iniciar no contato real com o chão, detectado após `move_and_slide()`. A locomoção continua durante a recuperação, e os comandos e a velocidade definem a animação terrestre seguinte. Um novo salto pode interromper a recuperação.
- No ar, não desenhar a trajetória do salto inteira dentro do canvas. O deslocamento vertical é responsabilidade da física; o sprite muda de pose em torno do pivô. A linha Y = 448 é uma referência técnica de origem, não obrigação de que todos os pés a toquem no ar.
- Não implementar pulo duplo ou outras mecânicas não solicitadas apenas para resolver a animação.

### 5.4. Crouch — agachamento

- `crouch_enter`: flexão progressiva de joelhos/quadril, pés mantendo apoio; redução natural da altura aparente.
- `crouch_idle`: pose agachada estável, respiração discreta, sem levantar ou abaixar continuamente.
- `crouch_walk`: ciclo completo em postura baixa, alternando os pés, mantendo a altura agachada coerente; a velocidade física pode ser menor.
- `crouch_exit`: extensão gradual até a mesma pose de referência em pé. Pode-se experimentar a inversão dos quadros de entrada somente se o resultado parecer natural; ainda deve existir um estado de saída.
- Ao soltar o botão, executar a saída; não trocar instantaneamente o sprite para a pose em pé.
- Ao manter o botão e pressionar direção, transitar para caminhada agachada; ao parar, voltar ao idle agachado.
- Se houver colisores próprios para a postura baixa, a expansão do colisor deve depender de espaço livre acima do personagem. Não presumir que a altura visual do PNG define a colisão automaticamente.
- A entrada reduz a cápsula com base fixa. Antes de iniciar a saída ou inverter a entrada para levantar, o controlador consulta a região adicional da cápsula em pé com a máscara do personagem. A cápsula em pé é restaurada antes de começar a erguer a pose. Um obstáculo adia a saída até haver espaço livre.
- O comando `crouch` é mantido durante o agachamento. Uma mudança de comando durante a entrada ou saída inverte a sequência em exibição no mesmo quadro. Na postura baixa a caminhada usa 45% de `speed`. O salto pode ser iniciado depois que a recuperação terminar. Se o personagem perder o chão com a cápsula reduzida, mantém a cápsula durante a queda e a sequência de aterrissagem.

### 5.5. Attack — socos alternados

- Criar dois ataques distintos: `attack_1` com um braço e `attack_2` com o outro. Definir qual braço é o primeiro no desenho das poses-chave e manter a coerência anatômica.
- Cada soco possui antecipação, aceleração, extensão/contato e recuperação. O tronco e o quadril podem girar moderadamente; o outro braço permanece coerente com a guarda.
- O segundo soco deve começar a partir de uma pose compatível com a recuperação do primeiro quando usado em sequência.
- Não duplicar mãos ou braços, trocar o lado anatômico, introduzir fragmentos de outro quadro ou alongar membros para aumentar alcance.
- A ação `attack` está vinculada à tecla física X em `project.godot`. Um pressionamento inicia `attack_1` no chão, fora do salto, da aterrissagem e do agachamento. Um novo pressionamento nos quadros 004–008 (índices 3–7) armazena um único `attack_2`, que começa no fim do primeiro golpe. A perda de contato com o chão cancela o golpe e limpa o comando armazenado.
- A área de impacto compartilhada é um retângulo de 54 × 26 px centrado em (49, −124) à direita ou (−49, −124) à esquerda, a partir dos pés. Ela observa áreas receptoras na camada 2 (`Hurtbox`) nos quadros 004–005 (índices 3–4). Cada área receptora deve ser filha direta do alvo. A cada golpe, `attack_hit(target, damage, attack)` é emitido no máximo uma vez por alvo, com dano de 10 ou 15 entregue via `DamageHit` ao sistema de combate vigente.
- Não desenhar movimento global do personagem no sprite; eventual avanço do golpe é decisão de jogabilidade, separado da arte.

As folhas `novos-movimentos/attack_1.png` e `novos-movimentos/attack_2.png` medem 1774 × 887 px. O recorte lê as células de 443 × 443 px por linhas e descarta dois pixels excedentes à direita e um embaixo. Todos os quadros usam a mesma redução proporcional para 335 × 335 px. No canvas RGBA de 512 × 512 px, a translação é (96, 118) para o jab e (96, 124) para o cross, conforme a altura do chão nas folhas. As duas sequências compartilham pivô (256, 448), escala 0,515 e offset (0, −192) no personagem.

### 5.6. Hurt e mortes direcionais

- Usar `hurt.png` (2172 × 724 px, quatro poses em uma linha), `death_1.png` e `death_2.png` (1774 × 887 px, quatro poses por linha em duas linhas) de `novos-movimentos/`.
- As divisões de recorte foram escolhidas nos espaços entre as silhuetas. Nas folhas de morte, a grade nominal atravessa partes do corpo. As poses foram isoladas do resíduo de fundo e preparadas em PNGs RGBA de 512 × 512 px, com redução uniforme por folha de aproximadamente 0,467×, 0,742× e 0,664×, respectivamente.
- A linha de chão é Y = 448, com referência comum por linha da folha. O pivô é (256, 448) e a translação horizontal acompanha a referência de apoio e o giro do corpo. As poses horizontais cabem no canvas padrão com a transformação usada pela locomoção e permitem usar `flip_h`.
- `hurt` conserva a orientação durante a reação. A direção do knockback segue o impacto, com a posição da origem como alternativa. A orientação no momento do impacto define a morte e é preservada na queda. Os FPS são configurados no recurso `SpriteFrames`.

## 6. Integração com Godot 4

Estrutura esperada, adaptada à cena existente:

```text
Player (CharacterBody2D)
├── CollisionShape2D
├── AnimatedSprite2D  [SpriteFrames]
├── Camera2D          [se já utilizada]
└── recursos de combate/controle existentes [se houver]
```

- Utilizar `AnimatedSprite2D` com um recurso `SpriteFrames` para organizar a sequência, FPS e repetição de cada animação.
- Manter escala e offset constantes para todas as sequências. Se a origem local do sprite representar o chão, uma configuração possível é `centered = false` e `offset = Vector2(-256, -448)` para os PNGs finais de 512 × 512. Adaptar à origem real da cena, sem mover colisores ou câmera indiscriminadamente.
- Utilizar `flip_h` para o lado esquerdo. Validar o pivô e eventuais detalhes assimétricos após espelhar. Não deslocar o corpo ao inverter a direção.
- Evitar reiniciar `play()` a cada ciclo de processamento; trocar animação apenas quando o estado ou sequência realmente mudar.
- Preservar gravidade, movimento, colisões e câmera existentes. O controle físico não deve ser substituído pela animação visual.
- Usar estados lógicos e eventos de término de animações não cíclicas, quando necessário, para coordenar transições. A física deve comandar subida, queda e contato com o chão.
- O tamanho visual no jogo é um parâmetro global de apresentação. Não aplicar escalas específicas a cada animação para mascarar erros de geração.
- Não utilizar `Skeleton2D` e `Bone2D` para movimentar a versão principal quadro a quadro.

### 6.1. Transições mínimas de estado

```text
idle <-> walk [<-> run, opcional]
idle/walk/run -> jump_start -> jump_rise -> jump_apex -> jump_fall -> land -> locomoção
idle/walk/run -> jump_fall -> land (ao sair de uma borda)
idle/walk/run -> crouch_enter -> crouch_idle <-> crouch_walk
crouch_idle/crouch_walk -> crouch_exit -> idle/walk/run_start/run
idle/walk/run -> attack_1 -> [attack_2, se combo armazenado] -> estado terrestre conforme o comando
attack_1/attack_2 -> queda ao perder contato com o chão
ação em curso -> hurt -> estado físico conforme contato, velocidade vertical e comandos
dano fatal -> morte no chão, ou pose aérea -> morte ao tocar o chão -> respawn -> idle
```

As setas representam transições desejadas, não um contrato rígido para todos os casos. Definir interrupções (ex.: pulo interrompendo caminhada), ataques aéreos e outras combinações somente conforme a mecânica for aprovada. Animações ausentes não devem impedir o funcionamento básico do protótipo.

## 7. Convenções de arquivos

```text
sprites/player/
  master/player_master.png
  source/                     # originais e spritesheets de referência
  idle/idle_001.png
  walk/walk_001.png
  jump_start/jump_start_001.png
  jump_rise/jump_rise_001.png
  jump_apex/jump_apex_001.png
  jump_fall/jump_fall_001.png
  land/land_001.png
  crouch_enter/crouch_enter_001.png
  crouch_idle/crouch_idle_001.png
  crouch_walk/crouch_walk_001.png
  crouch_exit/crouch_exit_001.png
  attack_1/attack_1_001.png
  attack_2/attack_2_001.png
  hurt/hurt_001.png
  death/death_001.png
  death_2/death_2_001.png
```

Adaptar caminhos à estrutura atual do projeto em vez de duplicar diretórios existentes. Numeração sequencial de três dígitos, sem lacunas. Manter nomes dos recursos e animações em minúsculas e `snake_case`. Não importar versões rejeitadas para a sequência ativa.

## 8. Critérios de aprovação

- Cada PNG respeita dimensões, transparência, margem, escala de referência e ordem de quadros.
- O personagem preserva identidade visual e proporções do sprite-mestre.
- Nenhum quadro contém partes de outro quadro ou artefatos de recorte.
- As animações cíclicas possuem retorno suave; as não cíclicas não reiniciam indevidamente.
- Não existe salto de escala entre idle, walk, jump, crouch e attack; mudanças reais de postura são preservadas.
- A ação visual corresponde à física e aos comandos do jogador.
- As transições são testadas na Godot com as animações vizinhas, não somente em um GIF isolado.
- Os problemas registrados em `ANIMATION_ERRORS.md` foram conferidos. O processo de `ANIMATION_WORKFLOW.md` foi seguido.

## 9. Controle de mudanças

Quando uma regra técnica mudar, atualizar este documento, registrar o motivo e verificar o impacto em todos os sprites existentes. Não modificar dimensões, pivôs ou escala apenas para uma nova geração. Novos erros observados devem ser registrados no arquivo de erros; a solução deve ser incorporada aqui quando se tornar regra permanente.
