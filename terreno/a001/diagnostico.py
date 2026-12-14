"""A001 v1.0 -> d32 experimental 01. Python, NumPy e Pillow."""
import hashlib
import json
from pathlib import Path

import numpy as np
from PIL import Image

here = Path(__file__).resolve().parent
root = here.parents[1]
src = root / "arte-conceitual/cenarios/ancient_forest/a_highly_detailed_painted_2d_game_tileset_art_imag_1.png"
dest = here / "a001_v10_d32_e01.png"
dest.parent.mkdir(parents=True, exist_ok=True)
digest = hashlib.sha256(src.read_bytes()).hexdigest()
im = Image.open(src)
assert digest == "6b6d0fad23de680f2ff59f0e91940b4feac6b0c2f4511681089d8f9e6e52cc49"
assert im.mode == "RGBA" and im.size == (1217, 1293)
p = np.array(im)
a = p[:, :, 3]
rgb = p[:, :, :3].astype(float)
core = 76


def stats(region):
    return dict(total=region.size, vazio=int((region == 0).sum()),
                parcial=int(((region > 0) & (region < 255)).sum()),
                opaco=int((region == 255).sum()), maximo=int(region.max()),
                pintura_240=int((region >= 240).sum()))


def profile(threshold):
    valid = a >= threshold
    ys = valid.argmax(0)[valid.any(0)]
    return dict(colunas=len(ys), y_min_p05_mediana_p95_max=np.percentile(ys, [0,5,50,95,100]).tolist())


# Medir as bordas pintadas, excluindo o ruído RGB dos pixels quase vazios.
def strip(x):
    region = rgb[140:1280, x:x+19]
    valid = a[140:1280, x:x+19] >= 240
    return np.array([r[v].mean(0) for r,v in zip(region,valid)])


left, right = strip(8), strip(1190)
base = rgb[1212:1288, 10:-10]
base_strips = np.array([part.mean((0,1)) for part in np.array_split(base, 16, axis=1)])
info = dict(sha256=digest, tamanho=im.size, aspecto=im.width/im.height,
            referencia=512/544, modo=im.mode, primeiro_alfa={t:profile(t) for t in (16,128,230,240)},
            nucleo=stats(a[core:]), margem=stats(a[:core]), oeste=stats(a[core:,0]),
            leste=stats(a[core:,-1]), sul=stats(a[-1]), interior=stats(a[140:1280,10:-10]),
            oeste_rgb=left.mean(0).round(2).tolist(), leste_rgb=right.mean(0).round(2).tolist(),
            diferenca_rgb_media=float(abs(left-right).mean()),
            diferenca_rgb_interna=float(abs(left-strip(27)).mean()),
            base_rgb=base.mean((0,1)).round(2).tolist(),
            base_faixas_rgb=base_strips.round(2).tolist())
# Manter alfa de transição. Descartar só o piso de ruído e saturar pintura quase opaca.
clean = p.copy()
clean[:,:,3][a <= 2] = 0
clean[:,:,3][a >= 240] = 255
# Mesma escala nos dois eixos, com arredondamento do canvas para pixels inteiros.
small = np.array(Image.fromarray(clean).resize((128,136), Image.Resampling.BOX))
info["antes_das_juntas"] = stats(small[8:,:,3])
# Nas células de fronteira do d32 considerar apenas amostras realmente pintadas
# do próprio texel. Sem extensão, amostragem de vizinhos, espelho ou preenchimento.
xs = np.rint(np.linspace(0,im.width,129)).astype(int)
ys = np.rint(np.linspace(0,im.height,137)).astype(int)
changed = []
for y in range(14,136):
    for x in (range(128) if y==135 else (0,127)):
        block = p[ys[y]:ys[y+1],xs[x]:xs[x+1]]
        reliable = block[:,:,3] >= 230
        if reliable.mean() >= .15 and (block[:,:,3]>=128).mean() >= .20:
            small[y,x,:3] = np.rint(block[:,:,:3][reliable].mean(0))
            small[y,x,3] = 255
            changed.append([x,y])
info["texels_de_borda"] = len(changed)
info["d32"] = {str(y):stats(small[y:,:,3]) for y in range(8,17)}
info["base_d32"] = stats(small[-1,:,3])
info["juntas_d32"] = stats(small[14:,[0,-1],3])
Image.fromarray(small).save(dest)
info["sha256_d32"] = hashlib.sha256(dest.read_bytes()).hexdigest()
assert digest == hashlib.sha256(src.read_bytes()).hexdigest()
(here / "diagnostico.json").write_text(json.dumps(info,indent=2)+"\n",encoding="utf8")
print(info["primeiro_alfa"],info["nucleo"],info["d32"],info["juntas_d32"],info["base_d32"])
