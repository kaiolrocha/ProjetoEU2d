# BLOCKOUT_SPEC — Floresta de Elyndor: Raízes Esquecidas

**Versão** — 1.0 · 10/12/2026\
**Estado** — Implementado e revisado estaticamente. Aguardando validação jogável e aprovação do usuário.\
**Cena** — [elyndor_blockout_v01.tscn](projeto-eu2d/maps/elyndor/elyndor_blockout_v01.tscn) · `res://maps/elyndor/elyndor_blockout_v01.tscn`\
**Base** — Commit `a823139`, especificações consolidadas, cenas e controladores em uso.

## Execução na Godot

1. No editor Godot 4.7.2, abra o projeto pelo arquivo `projeto-eu2d/project.godot`.
2. Em **Sistema de arquivos**, abra `res://maps/elyndor/elyndor_blockout_v01.tscn` e use **F6** para executar a cena atual. A cena principal do projeto continua sendo `TestLevel.tscn`.
3. Use **A/D** ou **←/→** para andar, **Shift** para correr, **Espaço** para saltar, **S/↓** para agachar e **X** para atacar. **F11** alterna a tela cheia.

## Coordenadas, escala e câmera

| Parâmetro | Implementação |
|---|---|
| Origem | X = 0 na borda esquerda da cobertura. Y = 0 no piso da chegada, com Y positivo para baixo. As posições de personagens usam o eixo dos pés. |
| Cobertura | 5248 × 960 u, de X = 0 a 5248 e Y = −640 a 320. Grade de 32 × 32 u, 164 × 30 células. Faixas finas de cor são acabamento geométrico provisório. |
| Limites físicos | Paredes sólidas em X = 0–32 e 5216–5248, de Y = −640 a 320. Terreno contínuo até Y = 320, sem abertura para fora do mapa. |
| Câmera | `follow_camera.gd`, `Rect2(0, -640, 5248, 960)`. Centro possível em X = 640–4608 e Y = −280 a −40. Zoom 0,5×, 640 × 360 px lógicos em 16:9, vista de 1280 × 720 u. |
| Seguimento | Offset (0, −120) u, zona morta de ±240 u em X e ±160 u em Y. A câmera liga o reposicionamento ao sinal de respawn do jogador. |
| Enquadramentos | O snap no nascimento (320, 0) leva o centro a (640, −120). A vista inicial cobre X = 0–1280 e Y = −480–240. No limite direito, cobre X = 3968–5248. A base opaca cobre o retângulo inteiro. |

A cena reutiliza `Player.tscn`, suas animações, locomoção, combate, vida e stamina, `ui/hud.tscn`, `display/follow_camera.gd`, `tree_enemy.tscn` e `spike_trap.tscn`. HUD e câmera referenciam os componentes da própria instância de jogador.

## Progressão espacial

```text
Portal destruído → Clareira → Floresta → Ruínas → Passagem sob a varanda → Arena da árvore
                                ↳ raízes one-way ↴     ↳ varanda com espinhos ↴
→ Raízes do refúgio → Descanso → Santuário → Mirante
     ↳ galeria agachada → vestígio → retorno ao caminho ↴
```

As faixas abaixo usam a coordenada do piso principal nos seus extremos. Alguns volumes atravessam as divisões indicadas. Os nós em `Regions` marcam início e fim no editor.

| Área | X inicial–final (u) | Piso principal Y (u) | Implantação |
|---|---:|---:|---|
| Chegada | 0–448 | 0 | Portal quebrado em (160, 0), fragmentos atrás do plano jogável e protagonista em (320, 0). DA-038 e DA-039. |
| Clareira inicial | 448–768 | 0 | Piso livre para andar, correr e experimentar o agachamento. |
| Floresta | 768–1408 | 0 → 32 → 64 | Raízes e duas plataformas opcionais. Degraus descendentes de 32 u em X = 1088 e 1344, com 256 u entre eles. |
| Ruínas | 1408–1664 | 64 | Monólito quebrado, muro e acesso ao percurso elevado. |
| Perigos | 1664–2176 | 64 | Caminho inferior protegido com 224 u de altura sob a varanda. Espinhos somente no piso elevado em Y = −192. |
| Primeiro encontro | 2176–3072 | 64 | Arena útil de 768 × 384 u em X = 2240–3008, livre de tetos, obstáculos e espinhos. |
| Exploração opcional | 3072–3456 | 64 | Acesso por plataformas a partir de X = 3008. Galeria elevada, túnel e vestígio. |
| Descanso | 3456–3712 | 64 | Clareira com acampamento abandonado, reserva de 256 × 224 u e ponto futuro em (3584, 64), a 128 u das duas bordas da reserva. A regeneração segue a stamina existente. |
| Santuário | 3712–4608 | 64 | Pórtico com lintel a 384 u do chão, arco megalítico, arena livre em X = 3776–4544 e posição de guardião reservada. Saída a pé. |
| Mirante | 4608–5248 | 64 → 96 | Patamar aberto após o degrau de 32 u em X = 4672, monólitos distantes, marca da ligação futura e parede final. |

O percurso principal avança a pé do nascimento ao fechamento do mirante com o piso contínuo e três descidas de 32 u. A travessia em direção contrária exige subir esses degraus por salto. A arena da árvore está na rota principal e usa o combate e o respawn existentes. A passagem segue aberta depois da arena, independentemente de uma condição de conclusão.

## Apoios, vãos e ramais

| Apoio | X (u) | Topo Y (u) | L × espessura (u) | Tipo |
|---|---:|---:|---:|---|
| Raiz oeste | 768–928 | −64 | 160 × 32 | One-way |
| Raiz leste | 1024–1184 | −64 | 160 × 32 | One-way |
| Acesso inferior das ruínas | 1344–1472 | −32 | 128 × 32 | One-way |
| Acesso superior das ruínas | 1440–1568 | −128 | 128 × 32 | One-way |
| Varanda das ruínas | 1536–2048 | −192 | 512 × 32 | Sólido |
| Acesso inferior da galeria | 3008–3136 | −32 | 128 × 32 | One-way |
| Acesso superior da galeria | 3104–3232 | −128 | 128 × 32 | One-way |
| Piso da galeria secreta | 3200–3520 | −192 | 320 × 32 | Sólido |
| Teto do túnel sob raiz | 3296–3424 | −352 | 128 × 32 | Sólido |
| Lintel do santuário | 3712–3872 | −384 | 160 × 64 | Sólido |

- **Raízes da floresta.** As raízes têm um vão de 96 u no mesmo nível, pista de 160 u em cada ponta e chão abaixo em Y = 0 ou 32 u. O primeiro apoio sobe 64 u a partir do caminho. Pode-se deixar as plataformas pelas extremidades e retornar ao chão.
- **Varanda das ruínas.** Do piso inferior partem dois saltos de 96 u e um de 64 u. Apoios consecutivos se sobrepõem nominalmente em 32 u no eixo X. Para a subida final, iniciar o salto no apoio superior antes da face sólida da varanda. A saída pelo lado leste devolve ao caminho antes da arena.
- **Espinhos.** Uma instância visível em (1760, −192), com sprite de aproximadamente 123 × 33 u e sete polígonos de dano, usando 25 HP e knockback existente. A projeção visual aproximada em X = 1698–1822 deixa 162 u de pista plana à esquerda e 226 u à direita. A varanda oferece céu livre fisicamente e indicação vermelha na linha de apoio. O contorno a pé passa sob a varanda, com o piso 256 u abaixo da base da armadilha. A borda dos espinhos fica a aproximadamente 354 u do início do trecho de combate.
- **Galeria secreta.** Do piso inferior partem dois saltos de 96 u e um de 64 u, com as mesmas folgas horizontais dos apoios das ruínas. A galeria tem 96 u livres antes e depois do teto, que desce até Y = −320 e deixa um túnel de 128 × 128 u (altura e comprimento). A cápsula agachada de 106 u passa com 22 u de folga nominal; a de 168 u pede agachamento. O vestígio roxo fica depois do túnel. É possível retornar pelo mesmo caminho ou sair pela borda direita da galeria e cair no refúgio. As quedas da varanda e da galeria, de até 256 u, terminam em piso contínuo.
- **Cálculo de referência.** O salto tem preparação de cerca de 0,167 s, sobe até 142,3 u no modelo discreto e percorre cerca de 216 u no mesmo nível a 200 u/s. Reservar cerca de 34 u de preparação a pé ou 67 u em corrida, além da folga da cápsula nas bordas. Para o degrau sólido de 64 u, prever decolagem com aproximadamente 56–64 u entre o eixo dos pés e a face do apoio. O modelo dá cerca de 30 u de deslocamento até superar a cota e cerca de 187 u até cruzá-la na descida. Conferir as transições em jogo.

## Encontro, limites e organização

A árvore nasce em (2624, 64), tem patrulha nominal em X = 2504–2744, detecta em até 200 u e avalia alvos em X = 2364–2884 por sua distância à origem. O limite de alvo informa a análise da perseguição. O movimento observado e o retorno precisam de validação. A arena conserva piso e altura contínuos para que a árvore se mova a pé. A reserva de descanso começa 832 u à direita do nascimento da árvore. O enquadramento inicial termina antes dos espinhos e da faixa de patrulha, e a posição inicial fica fora da detecção. Os socos continuam a consumir stamina. A aproximação permite esperar a regeneração antes de entrar na faixa de detecção.

`Terrain/SolidTerrain` contém o chão, os apoios maciços e os tetos. `Terrain/OneWayPlatforms` separa os apoios atravessáveis. O contorno dos sólidos e os retângulos one-way coincidem com as faces desenhadas. Tons de terra com verde nas faces identificam apoio sólido. As raízes atravessáveis usam faixa clara e perfil fino, os elementos de pedra sem colisão ficam em `Structures`, atrás do terreno. `PhysicalBounds` fecha a travessia e `Camera2D.level_bounds` limita a vista. `Enemies` e `Hazards` contêm as instâncias ativas. A decoração é geométrica e o fundo usa massas simples no mundo, sem arte de fundo de produção.

### Marcadores no editor

| Marcador | (X, Y) em u | Uso |
|---|---:|---|
| `PlayerSpawn` | (320, 0) | Posição inicial e referência de respawn existente. |
| `DestroyedPortal` | (160, 0) | Vestígio do portal. |
| `ForestEntrance` | (768, 0) | Entrada na floresta. |
| `FirstPlatformSection` | (768, −64) | Primeiro apoio one-way. |
| `FirstHazard` | (1760, −192) | Base dos espinhos. |
| `FirstEnemyEncounter` | (2624, 64) | Nascimento da árvore. |
| `SecretEntrance` | (3264, −192) | Área plana antes do túnel. |
| `SecretDiscovery` | (3472, −240) | Vestígio dimensional e reserva de descoberta. |
| `RestArea` | (3488, 64) | Início do respiro próximo ao acampamento. |
| `FutureCheckpoint` | (3584, 64) | Reserva para checkpoint. |
| `SanctuaryEntrance` | (3712, 64) | Pórtico de entrada. |
| `FutureGuardianSpawn` | (4160, 64) | Reserva no centro da arena. |
| `FinalOverlook` | (4928, 96) | Ponto de contemplação. |
| `FutureRegionExit` | (5152, 96) | Reserva para ligação regional. |

Os nós `Marker2D` são referências de edição. `LocationCues` contém as indicações geométricas do vestígio e da saída e pode ser ocultado no editor independentemente da jogabilidade.

## Diferenças e dependências

- **Planejamento.** A cena mantém o retângulo aprovado e os X candidatos de nascimento, espinhos, árvore, descanso e mirante. Três desníveis só descendentes mantêm o avanço sem saltos e mudam as cotas para Y = 64 antes da arena e Y = 96 no mirante. O ramal elevado põe os espinhos em Y = −192 e mantém o solo inferior livre. A galeria elevada oferece um túnel opcional com dois retornos. [LEVEL_DESIGN_SPEC.md](LEVEL_DESIGN_SPEC.md)
- **Protótipo.** Os números antigos da câmera e da árvore divergem dos valores efetivos por causa dos overrides da cena. Foram mantidos ±240/±160 u, início do golpe a 78 u com alcance geométrico de 109 u e caminhada a 200 u/s. A plataforma de `TestLevel.tscn` tem diferença de 2 u entre os topos visual e físico; a cena nova usa contornos coincidentes. A cópia local de `TestLevel.tscn` oculta o sprite dos espinhos com uma alteração de visibilidade; o recurso em Elyndor é instanciado com visibilidade padrão. [TILESET_ERRORS.md](TILESET_ERRORS.md)
- **Mecânicas atuais.** A recuperação de queda abaixo do limiar só é consultada durante a morte. Os ramais descem pelas bordas e não dependem de um comando para atravessar one-way para baixo. O salto continua em revisão. Como a checagem para levantar consulta sólidos na camada física do chão, conferir se ela prolonga o agachamento sob as plataformas one-way mais baixas e se libera ao sair delas.
- **Reservas futuras.** Sequência do portal, checkpoint, interação com os vestígios, guardião, condição de conclusão e ligação regional dependem de etapas posteriores. O reaparecimento existente usa a clareira inicial. A rotina de vida permanece a dos componentes atuais.

## Revisão estática

A cena foi carregada no editor Godot 4.7.2 sem iniciar a partida. A leitura da cena e dos recursos conferiu os vínculos, posições, alinhamento entre desenho e colisores, continuidade do piso, vias alternativas, tetos, folgas e limites. O alcance e a preparação do salto, a segurança em movimento, os contatos e o ritmo permanecem hipóteses até o percurso manual.

## Checklist para validação manual

- [ ] Conferir a vista inicial, a silhueta do portal destruído, a legibilidade do HUD e a ausência de árvore e espinhos no enquadramento.
- [ ] Avaliar escala dos atores e estruturas, distância percorrida e ritmo entre clareira, ruínas, encontro, descanso e encerramento.
- [ ] Verificar caminhada, corrida, frenagem, agachamento e fluidez nos desníveis de 32 u.
- [ ] Atravessar a rota principal a pé com stamina esgotada, incluindo a passagem sob os espinhos, o santuário e a descida final.
- [ ] Conferir larguras, aproximações, alturas dos obstáculos, visão da área de pouso e salto do vão de 96 u.
- [ ] Subir pelas raízes de baixo para cima, pousar nas one-way e retornar ao caminho pelas bordas em ambas as direções.
- [ ] Conferir colisões no chão, bordas, paredes, tetos e faces dos patamares, inclusive sob one-way ao tentar levantar.
- [ ] Observar leitura dos espinhos antes do salto, travessia pela varanda em ambos os sentidos e espaço de recuo ao receber dano.
- [ ] Avaliar entrada na arena, alcance dos socos, espaço de aproximação, knockback, curso de patrulha, perseguição e abandono da árvore.
- [ ] Conferir morte e reaparecimento na clareira, reposicionamento da câmera e atualização do HUD.
- [ ] Acessar o ramal secreto, agachar antes do túnel, tentar levantar embaixo da raiz e inspecionar a folga da animação na entrada e na saída.
- [ ] Verificar leitura do vestígio e retorno seguro pelos dois lados da galeria.
- [ ] Descansar com stamina baixa e confirmar isolamento de perseguição, espinhos e perda de vida no refúgio.
- [ ] Conferir escala e enquadramento do santuário e a saída caminhável.
- [ ] Chegar ao mirante, avaliar o encerramento e conferir fechamento físico e cobertura da câmera no limite direito.
