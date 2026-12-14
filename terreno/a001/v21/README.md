# A001 · Consolidação técnica v2.1

14/12/2026 · **Arte v02 aprovada pelo usuário. Montagem submetida à avaliação final.** Registro histórico anterior à [integração da Família A v1.0](../../familia_a/README.md). A avaliação posterior aprovou a A001 individual, a repetição e a junta própria. [Diagnóstico de origem e comparação de resoluções](../v02/README.md) · [Registro dos testes](execucao.txt).

![Quatro peças com fechamento provisório](quatro.png)

## Inspeção

Executar [A001v21.tscn](../../../projeto-eu2d/tests/a001/v21/A001v21.tscn) com F6 no checkout local. Os PNGs são externos ao jogo. Use 1 para a peça individual, 2 para quatro peças, 3 para dezesseis e 4 para travessia com o protagonista. F alterna a base, B o fundo, G a grade, V as guias, Z o zoom, Q/E a largura e M os mipmaps. H oculta o painel e R reposiciona o jogador. A origem fica fixa neste ensaio. Para testar outras cotas use a cena v2.0.

Compare [sem fechamento](aberto.png) e [com fechamento](individual.png). Em seguida confira [as juntas e o limite físico](guias.png), [a repetição em 16 módulos](dezesseis.png) e o contato em [repouso](sola.png), [caminhada](andar.png) e [corrida](corrida.png).

## Contrato provisório

Cada caixa física mede 4 × 4 células de 32 u. A linha de apoio é Y=0 u. A origem visual (0,208) na matriz corresponde ao ponto de apoio esquerdo. Escala uniforme de 128/largura em ambos os eixos, sem esticar o núcleo. A textura ocupa Y=[−13,115) u. A silhueta começa em −6,375 u e a massa sob o apoio mede 128 × 115 u. A física continua até +128 u.

| Uso | Textura quadrada | Origem px | px/u | RGBA8 com mips |
|---|---:|---:|---:|---:|
| Matriz preservada | 2048 | (0,208) | 16 | 21,33 MiB |
| Alta | 1024 | (0,104) | 8 | 5,33 MiB |
| Padrão inicial | 512 | (0,52) | 4 | 1,33 MiB |
| Econômica | 256 | (0,26) | 2 | 0,33 MiB |
| Referência | 128 | (0,13) | 1 | 0,083 MiB |

Linear com mipmaps. Uma textura compartilhada por faixa. SHA-256 confirmado da [matriz](../v02/elyndor_a001_surface_4x4_v02.png) b722deb125bc90a812ca6bfd7c862888bdbba1aa3b483217b4e51805df546fcb.

A matriz conserva os 128 pixels de alfa 254 no núcleo. Para garantir opacidade integral, a montagem eleva a 255 somente o alfa parcial sob o apoio nas cópias em memória de 1024, 512 e 256 px, respectivamente 1.962, 2.036 e 1.602 pixels. O teste compara todos os bytes antes da pré-multiplicação para renderização. RGB e margem permanecem intactos. Os cinco PNGs de entrada foram preservados.

## Fechamento e limites

O nó visual atrás da superfície cobre [111,128) u com a cor #342c1f, próxima da média da base. São 4 u de sobreposição e 13 u expostos. Fica uma faixa lisa visível. A transição de material ainda precisa de arte e avaliação. A faixa usa o retângulo interior autorizado, sem corpo físico. Um só colisor contínuo por trecho jogável, desativado na vista individual.

As montagens são retângulos sólidos. O teste de interseção exclui uma face reservada e uma área fora da faixa. Em mapas recortados, fornecer separadamente cada intervalo interior depois de excluir vazios e faces expostas. Nunca aplicar o retângulo envolvente a vários trechos descontínuos. Recortes irregulares em mapas reais continuam sem validação.

**Família B em estudo.** B003 (128 u) pode atender uma largura completa sem junta interna. B002 (64 u) permite duas seções e B001 (32 u) permite quatro ou ajustes junto a recortes. Usar uma janela de 17 u da textura em escala de mundo, com a fase vertical alinhada, sem comprimir uma peça inteira. Verificar material, luz, continuidade e sangramento nos mipmaps com recursos reais. A faixa plana não constitui uma peça B.

## Evidências

Godot 4.7.2, Intel UHD Graphics, D3D12, 1280 × 720. A diferença ao alternar F no individual a 2× foi exatamente 512 × 52 pixels, com zero alterações fora da faixa. Em 1, 4 e 16 peças e nos três estados do jogador não foi detectada fresta magenta no interior. O detector procura R−G acima de 160 após os dois primeiros pixels de tela do apoio. O teste de bytes cobre também a primeira linha do núcleo. A medição de cor da v2.0 permanece pertinente, com salto médio lateral de 9,19/255 contra 3,92 no interior. Rochas diagonais e raízes ainda evidenciam a repetição.

O jogador manteve apoio físico durante 160 passos de simulação em corrida, com desvio vertical inferior a 0,1 u. A sola de apoio acompanha a borda nas capturas. Confirmar visualmente as poses em movimento. Em três fases de câmera (0, ½, 1 px) não houve vazamento magenta nas seis combinações de densidade e zoom. O erro médio do quadro intermediário em relação à média dos extremos ficou entre 1,047 e 1,078 níveis RGB em 0,275× e entre 0,236 e 0,237 em 1×. A região inclui o fechamento. Estes valores indicam estabilidade local e não medem qualidade artística.

## Interfaces

[Guia cotado A4 v2.1](A4.svg) · [Mapa limpo 2048²](A4_mapa.png). Violeta permite silhueta sobre transparência e verde pede massa opaca. Excluir as cores técnicas da pintura. Os recortes de 8 u abaixo foram validados byte a byte contra a matriz. Manter orientação, sem espelhar ou colar as tiras.

| Tira da A001 | Intervalo em px | Consulta para A002 e A003 |
|---|---|---|
| [Oeste](oeste.png) | X=[0,128) | Ajustar a borda leste da nova peça |
| [Leste](leste.png) | X=[1920,2048) | Ajustar a borda oeste da nova peça |
| [Sul](sul.png) | Y=[1920,2048) | Conservar a fase de terra e pedra em +115 u |

A002 deve concentrar rocha em lentes no centro. A003 deve priorizar terra escura no centro. Ambas seguem a tabela de escala, origem e resolução da A001. Conservar altura de musgo, luz e direção dos estratos nas juntas. O apoio deve permanecer legível sem segunda borda. Solicitar uma matriz RGBA por peça após autorização. Validar os pares nos dois sentidos, autorrepetição e sequências mistas antes de integrar. Nenhuma variante foi pintada.

## Reprodução

Na pasta projeto-eu2d com Godot no PATH, Python, NumPy e Pillow. O primeiro comando recria somente os recortes e o mapa. O segundo grava capturas em %TEMP%/a001_v21.

~~~powershell
godot --headless --script res://tests/a001/v21/interfaces.gd
godot --disable-vsync --resolution 1280x720 --script res://tests/a001/v21/verify.gd
py ../terreno/a001/v21/metrics.py
py ../terreno/rastreador.py
~~~
