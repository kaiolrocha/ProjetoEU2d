# UI_SPEC — Interface e HUD

**Projeto** — ProjetoEU2d  
**Versão** — 1.0  
**Motor** — Godot 4.x  
**Documentos complementares** — [DISPLAY_SPEC.md](DISPLAY_SPEC.md), [STAMINA_SPEC.md](STAMINA_SPEC.md)

## 1. Contrato técnico vigente

- A interface usa uma área lógica fixa de **640 × 360 px**, com origem no canto superior esquerdo, X para a direita e Y para baixo. Posicionar com coordenadas lógicas inteiras. O stretch fracionário amplia a interface proporcionalmente e o canvas renderiza na resolução útil da janela. Barras de preenchimento ficam fora da área de layout.
- `res://ui/hud.tscn` contém um `CanvasLayer` independente do mundo. A camada 10 mantém a interface sobre a cena, com `follow_viewport_enabled` no valor padrão desativado. O `Control` raiz e seu `MarginContainer` ocupam a viewport por âncoras. O `VBoxContainer` de conteúdo se alinha ao topo esquerdo.
- A margem inicial é **12 px nos quatro lados**, com área segura de **616 × 336 px**, de (12, 12) inclusive a (628, 348) exclusive. As duas barras compartilham o X inicial. A separação vertical do container é de 3 px.
- Os nós atuais ignoram o mouse e funcionam como base vazia do HUD. A futura barra de vida deve ler `CombatHealth.current_hp` e `max_hp` ao vincular o jogador e acompanhar `health_changed(current_hp, max_hp)`. A vida atual tem máximo de 100 HP.
- Para a barra de stamina, vincular `Player.stamina` (`PlayerStamina`) após a inicialização da cena. Ler `current_stamina` e `max_stamina` ao vincular e acompanhar `stamina_changed(current, maximum)`. `get_stamina_ratio()` retorna a fração de preenchimento entre 0 e 1. Capacidade e saldo inicial padrão são de 100 pontos.
- `is_exhausted()` informa o esgotamento de corrida no momento da vinculação. Os sinais `stamina_depleted` e `stamina_recovered` permitem acompanhar o início e o fim desse estado. No respawn, `stamina_changed` atualiza a barra se o saldo mudou. Usar `CombatHealth.respawned` caso a interface precise executar uma atualização visual em todo respawn. A interface consulta o componente e recebe sinais.

```text
HUD (CanvasLayer, camada 10)
└── Root (Control, âncoras em toda a área)
    └── SafeArea (MarginContainer, 12 px)
        └── Vitals (VBoxContainer, superior esquerdo, separação de 3 px)
```

## 2. Direção visual e dimensões propostas

Estética minimalista, sombria e medieval. Usar a apresentação de Hollow Knight e Castlevania: Belmont's Curse como referência de proporção, hierarquia e contenção ornamental. A arte do ProjetoEU2d deve ter molduras discretas, fundo transparente ao redor das barras e leitura clara tanto diante de cenários claros quanto escuros. Vida fica acima e usa vermelho. Stamina fica abaixo, usa verde e tem largura e altura menores para reconhecimento pela posição e pela silhueta.

| Elemento proposto | Caixa externa (L × A) | Área de preenchimento | Origem no HUD |
|---|---:|---:|---|
| Vida | 112 × 12 px | 108 × 8 px | (12, 12) |
| Stamina | 92 × 10 px | 88 × 6 px | (12, 27) |

As dimensões são recomendações na resolução adotada e aguardam aprovação visual. As caixas ocupam cerca de 18% e 14% da largura útil. Reservar **2 px de moldura em cada lado**, com uma borda escura e um filete claro discreto. Ornamentos devem caber na caixa externa e preservar o retângulo interno útil. O conjunto recomendado ocupa 112 × 25 px sem contar as margens.

| Função | Paleta proposta |
|---|---|
| Contorno | `#181319` |
| Moldura metálica envelhecida | `#8E745A` |
| Filete de luz | `#C1A782` |
| Fundo da canaleta | `#28222A` |
| Vida | `#B84444`, realce `#DF7070` |
| Stamina | `#518A57`, realce `#8BB779` |

Manter o contorno escuro sobre fundos claros e o filete claro sobre fundos escuros. Conferir as barras vazias, parciais e cheias em ambas as condições e em escala de cinza. A composição inicial usa somente as duas barras, sem minimapa, retrato, numeração permanente, inventário, ícones de habilidades ou indicadores extras.

## 3. Entrega futura dos recursos gráficos

- Gerar um componente por arquivo, sem texto, fundo de cenário, sombra externa, marca de corte ou xadrez desenhado. Usar **PNG RGBA**, compressão sem perdas e alfa zero fora da arte. Preparar os PNGs finais nas dimensões lógicas da tabela e conferir em escalas inteiras e fracionárias. Nearest é a referência para arte em grade. Em molduras ilustradas com linhas finas, avaliar Linear se a escala fracionária tornar a espessura irregular. Uma imagem de origem maior pode ser normalizada antes da importação.
- A moldura e a canaleta vazia formam a base estática na caixa externa. O preenchimento é um PNG separado nas dimensões internas, alinhado em (2, 2) dentro da caixa. Manter a moldura fixa e recortar o preenchimento da esquerda para a direita pela fração atual/máximo. Converter a largura visível para pixels inteiros e garantir 0 px e largura completa nos extremos. Um `TextureProgressBar` em modo esquerda → direita, ou um `Control` que recorte a textura, pode aplicar essa regra. Evitar comprimir a textura ou seus ornamentos conforme o valor varia.
- Usar minúsculas e `snake_case`. Na produção, salvar recursos ativos em `res://ui/hud/textures/` com nomes como `health_frame.png`, `health_fill.png`, `stamina_frame.png` e `stamina_fill.png`. Manter a cena base em `res://ui/hud.tscn`. Guardar referências e originais de geração na pasta de produção, fora das texturas ativas.
