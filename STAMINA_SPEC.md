# STAMINA_SPEC — Resistência do protagonista

**Projeto** — ProjetoEU2d
**Versão** — 1.0
**Motor** — Godot 4.x
**Documento complementar** — [UI_SPEC.md](UI_SPEC.md)

> Consultar esta especificação antes de implementar ou alterar ações, atributos ou efeitos que consumam, restaurem ou modifiquem stamina.

## 1. Arquitetura

A stamina limita a duração da corrida e a frequência dos saltos e socos. `PlayerStamina`, no nó `Stamina` de `Player.tscn`, concentra o saldo, os custos, o esgotamento e o intervalo de regeneração. `player.gd` continua responsável pelas entradas, pelas prioridades entre estados e pelas transições. O controlador aciona o componente no passo de física, com `delta` em segundos. O componente funciona independentemente do HUD e de `CombatHealth`.

| Arquivo | Responsabilidade |
|---|---|
| `projeto-eu2d/player_stamina.gd` | Configuração, saldo, operações de consumo e recuperação, sinais |
| `projeto-eu2d/player.gd` | Autorização de corrida, saltos e golpes, nova intenção de corrida, integração com dano e respawn |
| `projeto-eu2d/Player.tscn` | Nó `Stamina` e configuração pelo Inspector |

## 2. Configuração inicial de balanceamento

Os valores da tabela são provisórios. Ajustar no nó **Stamina** da cena do jogador antes de iniciar a partida. A inicialização valida os parâmetros e mantém o saldo em ponto flutuante dentro da capacidade. Valores negativos e não finitos são normalizados para zero, com capacidade mínima de 0,01. Saldo inicial, custos do salto e dos golpes e limite de retomada ficam limitados à capacidade.

| Propriedade no Inspector | Valor inicial |
|---|---:|
| `max_stamina` | 100 pontos |
| `initial_stamina` | 100 pontos |
| `run_stamina_cost_per_second` | 10 pontos/s |
| `jump_stamina_cost` | 10 pontos |
| `attack_1_stamina_cost` | 10 pontos |
| `attack_2_stamina_cost` | 15 pontos |
| `stamina_regeneration_rate` | 20 pontos/s |
| `stamina_regeneration_delay` | 1 s |
| `run_recovery_threshold` | 20 pontos |

## 3. Regras de jogo

### Corrida e esgotamento

O consumo proporcional a `delta` ocorre em `run_start` e `run`, com intenção de correr, direção, contato com o chão e deslocamento horizontal real. A frenagem de `run_stop` e a desaceleração até `walk` usam as transições existentes e são gratuitas. Segurar a tecla sem sair do lugar permite a regeneração.

Se o saldo acabar na corrida, o último passo consome apenas o restante. No passo seguinte, a entrada de direção leva à caminhada com desaceleração ou à frenagem até `idle`. A corrida fica bloqueada até a stamina alcançar o limite de retomada. A partir do limite, o jogador precisa pressionar novamente a ação `run`. Um pressionamento durante o bloqueio também precisa ser renovado após a recuperação. Chegar a zero com um salto ou golpe impede corrida paga enquanto o saldo estiver vazio.

### Salto

O comando exige saldo suficiente para iniciar `jump_start`. Ao fim da preparação, o controlador verifica o saldo novamente e cobra o custo uma vez, no mesmo passo de física que aplica o impulso vertical. Se a preparação for interrompida por dano ou perda do chão, o saldo é preservado. O valor zero no Inspector permite saltar gratuitamente.

### Ataques e combo

`attack_1` cobra seu custo uma vez, depois de passar pelas restrições de entrada e imediatamente antes de iniciar. `attack_2` verifica e paga seu próprio custo na transição ao fim de `attack_1`, se houver comando armazenado na janela existente. Com saldo insuficiente para `attack_2`, o primeiro soco termina e devolve o controle à locomoção. Com os valores iniciais, o combo completo custa 25 pontos. Golpes com ou sem contato seguem a mesma cobrança. Interrupções por dano ou perda do chão preservam os custos já pagos.

### Regeneração, dano e ciclo de vida

Cada gasto efetivo reinicia a contagem desde o último consumo. A regeneração começa quando o intervalo termina e a corrida ou o ataque já foi encerrado. O intervalo pode decorrer durante o ataque. A regeneração para na capacidade máxima. Idle, caminhada, preparação e voo do salto, queda, aterrissagem, agachamento, caminhada agachada, `hurt` e knockback permitem regeneração quando o intervalo estiver vencido.

Dano e knockback mantêm as prioridades do controlador. Enquanto o jogador está morto, o controlador suspende o consumo, a contagem e a regeneração. No respawn confirmado, a stamina volta à capacidade completa e o controlador limpa o esgotamento, a espera da regeneração e a exigência de uma nova entrada de corrida. A atualização ocorre antes de `CombatHealth.respawned`.

## 4. Operações e sinais

| Operação de `PlayerStamina` | Contrato |
|---|---|
| `current_stamina`, `max_stamina` | Saldo atual e capacidade, em pontos |
| `get_stamina_ratio()` | Fração de 0 a 1 para apresentação |
| `can_consume(amount)` | Consulta se o saldo cobre o custo integral |
| `try_consume(amount)` | Autoriza e consome integralmente. Retorna `false` se o custo for inválido ou exceder o saldo |
| `restore(amount)` | Restaura uma quantidade positiva até a capacidade, mantendo o prazo do último gasto |
| `restore_full()` | Restaura a capacidade, zera o prazo e limpa o esgotamento |
| `is_exhausted()` | Indica bloqueio por ter esgotado o saldo durante a corrida |
| `can_run()` | Consulta se o saldo e o esgotamento permitem correr. O controlador verifica entrada e estado |
| `spend_running(delta)`, `advance_recovery(delta, attacking)` | Operações de física chamadas pelo controlador para cobrar corrida e avançar a recuperação |

| Sinal | Emissão |
|---|---|
| `stamina_changed(current, maximum)` | Quando o saldo muda, inclusive no respawn quando havia saldo a restaurar |
| `stamina_depleted` | Ao entrar em esgotamento de corrida |
| `stamina_recovered` | Ao sair desse esgotamento por atingir o limite de retomada ou por respawn |

O HUD deve vincular `Player.stamina` após a inicialização da cena, ler de imediato `current_stamina` e `max_stamina` e acompanhar `stamina_changed`. Pode consultar `is_exhausted()` e observar os sinais de esgotamento e recuperação para estados visuais futuros. `stamina_recovered` sinaliza recuperação do atributo. O novo pressionamento continua a cargo do jogador. Um respawn com a barra cheia mantém o mesmo saldo. Para reagir ao evento mesmo nesse caso, usar `CombatHealth.respawned`.

## 5. Restrições e limites da versão

O controlador deve respeitar a prioridade de morte, dano e ações em andamento ao integrar novos custos. A API aceita custos e restaurações genéricos para futuras ações. Configuração e limites são validados ao carregar a cena. Alterações de capacidade em jogo e modificadores temporários de regeneração ficam para etapas futuras.
