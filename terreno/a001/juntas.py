"""Compara capturas brancas/pretas geradas por verify.gd no Windows."""
import os
import csv
from pathlib import Path
import numpy as np
from PIL import Image

folder = Path(os.environ["TEMP"]) / "ely_a001_v10"
out = Path(__file__).parent
with (out / "juntas.csv").open("w", encoding="utf8", newline="") as fp:
    writer = csv.writer(fp)
    writer.writerow(["modo","largura","altura","zoom","filtro","fase_px","juntas","amostras","delta_maior_3","delta_max"])
    for mode in ["window", "full"]:
        for i,zoom in enumerate([.275, .5]):
            for j,filt in enumerate(["linear_mip","nearest_mip"]):
                for phase in (0,1):
                    name = f"{mode}_{i}_{j}_{phase}"
                    dark,light = [np.asarray(Image.open(folder/f"{name}_{c}.png"))[:,:,:3] for c in (3,4)]
                    h,w = dark.shape[:2]
                    scale = w/640*zoom
                    y0,y1 = round(h/2+66*scale),round(h/2+170*scale)
                    xs = [round(w/2+(x-1024)*scale-phase*.5) for x in range(128,2048,128)]
                    xs = [x for x in xs if 3<=x<w-3]
                    delta = np.abs(light[y0:y1].astype(int)-dark[y0:y1]).max(2)
                    samples = np.hstack([delta[:,x-2:x+3] for x in xs])
                    writer.writerow([mode,w,h,zoom,filt,phase*.5,len(xs),samples.size,int((samples>3).sum()),samples.max()])
