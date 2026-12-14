"""Métricas somente de leitura. Executar após check.gd em 1280×720."""
from pathlib import Path
import os
import numpy as np
from PIL import Image

folder = Path(__file__).parent
shots = Path(os.environ["TEMP"]) / "a001_v02"
src = np.asarray(Image.open(folder / "elyndor_a001_surface_4x4_v02.png"))
a = src[:, :, 3]
print("alfa 0, parcial, 255", (a == 0).sum(), ((a > 0) & (a < 255)).sum(), (a == 255).sum())
for threshold in (1, 128, 240, 255):
    y = (a >= threshold).argmax(axis=0)
    print(threshold, np.percentile(y, [0, 5, 50, 95, 100]))
for region in (a[208:], a[208:, 0], a[208:, -1], a[-1]):
    print(region.size, region.min(), (region < 255).sum())
rgb = src[208:, :, :3].astype(float)
print("junta, interior", abs(rgb[:, 0]-rgb[:, -1]).mean(), abs(np.diff(rgb, axis=1)).mean())
print("base", rgb[-128:].mean((0, 1)))

def read(name):
    with Image.open(shots / (name + ".png")) as img:
        assert img.size == (1280, 720)
        return np.asarray(img)[:, :, :3].astype(float)

for i in range(5):
    detail = read(f"detail{i}")[180:620, 385:895]
    print(2048 >> i, "gradiente", abs(np.diff(detail, axis=1)).mean())
    for m in (1, 0):
        p, q, r = [read(f"p{i}_{m}_{k}")[385:443, 88:1192] for k in range(3)]
        print("mips", m, "resíduo", abs(q-(p+r)/2).mean(), "mudança", abs(p-r).mean())
