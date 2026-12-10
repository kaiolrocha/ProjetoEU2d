# UI_SPEC — Interface e HUD

**Projeto** — ProjetoEU2d\
**Versão do HUD** — 1.0\
**Motor** — Godot 4.x\
**Documentos complementares** — [DISPLAY_SPEC.md](DISPLAY_SPEC.md), [STAMINA_SPEC.md](STAMINA_SPEC.md)

## 1. Posicionamento e apresentação

O HUD usa a área lógica de **640 × 360 px**. A cena `res://ui/hud.tscn` mantém a interface acima do mundo com um `CanvasLayer` na camada 10. O `Control` raiz e o `MarginContainer` ocupam a área útil. A margem de **12 px** nos quatro lados define a área segura de **616 × 336 px**. O `VBoxContainer` alinha as barras no canto superior esquerdo e reserva **3 px** entre elas. Os nós gráficos ignoram o mouse.

| Barra | Caixa externa (L × A) | Origem na viewport | Preenchimento (L × A) | Deslocamento interno |
|---|---:|---:|---:|---:|
| Vida, vermelha | 112 × 16 px | (12, 12) | 102 × 8 px | (5, 4) |
| Stamina, verde | 86 × 10 px | (12, 31) | 79 × 5 px | (4, 2) |

Os recortes de `novos-movimentos/HUD-vida-stamina.png` (1672 × 941 px) foram reduzidos na mesma escala nominal, aproximadamente 1:5,8, com arredondamento para a grade lógica. Assim, a arte fornecida define a altura e a largura relativa das duas barras. A interface mantém coordenadas lógicas inteiras e filtro Nearest com o stretch `canvas_items`, aspecto `keep` e escala fracionária do projeto.

Os PNGs RGBA em `res://ui/hud/textures/` usam compressão sem perdas e ficam sem mipmaps. Cada barra tem moldura (`*_frame.png`), canaleta vazia (`*_track.png`), preenchimento colorido (`*_fill.png`) e máscara para efeitos (`*_mask.png`). A silhueta e a paleta da moldura e do preenchimento vêm do asset. As molduras e canaletas ficam fixas. Cada `TextureProgressBar` recorta seu preenchimento da esquerda para a direita, com passo de um pixel lógico. As duas barras compõem todo o HUD.

## 2. Integração com o protagonista

`TestLevel.tscn` vincula o HUD aos nós `Player/Health` (`CombatHealth`) e `Player/Stamina` (`PlayerStamina`). Após a inicialização, `hud.gd` lê os componentes e acompanha `health_changed(current_hp, max_hp)` e `stamina_changed(current, maximum)`. A largura-alvo vem da fração saldo/capacidade. As transições atuam somente na apresentação.

`CombatHealth.respawned` ocorre após a restauração dos atributos. Nesse sinal, o HUD cancela os tweens, limpa as sobreposições e sincroniza imediatamente os dois preenchimentos com os valores restaurados. A pulsação crítica volta a ser avaliada com a vida do respawn.

## 3. Efeitos

| Efeito | Comportamento |
|---|---|
| Damage Flash | Uma sobreposição branca pisca sobre a faixa ocupada antes do impacto, inclusive em dano fatal. |
| Damage Trail | Uma camada cinza atrás da vida mostra a perda. Após uma breve espera, a faixa encolhe e perde opacidade. Um novo impacto reinicia a transição a partir da faixa ainda visível ou do valor anterior, o que for maior. |
| Healing | A vida avança suavemente até o novo valor. Um brilho acompanha o preenchimento e perde opacidade durante a transição. |
| Critical Health | Com vida positiva até 20%, inclusive, a cor do preenchimento pulsa suavemente em vermelho. Ao sair dessa faixa, o preenchimento recupera a cor original. |
| Consumo e regeneração de stamina | O preenchimento segue o saldo do componente com resposta mais rápida na redução e progressiva na recuperação. |
| Esgotamento | A canaleta recebe um pulso verde discreto quando o saldo passa de positivo para zero, tanto na corrida quanto em um golpe que gasta o restante. |

O componente atual emite mudanças de saldo e sinais de esgotamento e recuperação da corrida. Uma tentativa recusada por saldo insuficiente não emite sinal.

## 4. Parâmetros no Inspector

Os grupos **Health** e **Stamina** ficam no nó `HUD`. As cores com alfa incluem a opacidade máxima do efeito.

| Propriedade | Padrão | Uso |
|---|---:|---|
| `damage_flash_duration` | 0,14 s | Duração do flash |
| `damage_flash_opacity` | 0,80 | Opacidade inicial do flash |
| `damage_trail_hold` | 0,18 s | Espera antes de reduzir a faixa cinza |
| `damage_trail_duration` | 0,38 s | Tempo para reduzir e apagar a faixa cinza |
| `damage_trail_color` | RGBA (0,62 / 0,62 / 0,62 / 0,85) | Cor da perda temporária |
| `healing_duration` | 0,28 s | Duração da subida e do brilho |
| `healing_glow_opacity` | 0,18 | Opacidade inicial do brilho |
| `critical_threshold` | 0,20 | Limite inclusivo da vida crítica |
| `critical_period` | 1,30 s | Duração de um ciclo completo |
| `critical_tint` | RGB (1,00 / 0,65 / 0,65) | Tonalidade no pico do pulso crítico |
| `stamina_spend_response` | 0,04 s | Constante de tempo para seguir a redução do saldo |
| `stamina_recovery_response` | 0,07 s | Constante de tempo para seguir a recuperação |
| `stamina_pulse_duration` | 0,32 s | Duração total do pulso de esgotamento |
| `stamina_pulse_color` | RGBA (0,55 / 0,79 / 0,50 / 0,32) | Cor do pulso de esgotamento |
