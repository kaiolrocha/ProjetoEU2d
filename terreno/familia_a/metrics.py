"""Consolida as capturas de render.gd e verifica o interior contra magenta."""
import csv
import shutil
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

raw = Path(tempfile.gettempdir())/"elyndor_family_a"
dest = Path(__file__).parent/"evidencias"
dest.mkdir(exist_ok=True)
for stem in ("painel","misto","transicao0","transicao1","transicao2","ambiente",
             "idle","andar","correr","salto","agachar"):
    shutil.copyfile(raw/(stem+".png"),dest/(stem+".png"))
assert len((raw/"render.csv").read_text().splitlines())==49
shutil.copyfile(raw/"render.csv",dest/"render.csv")


def verify(core):
    assert core.std()>5 and (core[:,:,0]-core[:,:,1]).max()<160


sheet = Image.new("RGB",(8*136,8*308),"#10242b")
draw = ImageDraw.Draw(sheet)
for i in range(64):
    im = Image.open(raw/f"pair_{i:02d}.png").convert("RGB")
    verify(np.asarray(im,dtype=float)[28:282])
    x,y = i%8*136,i//8*308
    sheet.paste(im,(x,y+22))
    draw.text((x+24,y+4),f"A{i//8+1:03} > A{i%8+1:03}",fill="#ffdb89")
sheet.save(dest/"interfaces.png")

with (dest/"movimento.csv").open("w",newline="") as f:
    writer = csv.writer(f,delimiter=";")
    writer.writerow(["px","zoom","erro_meio_px","desvio_horizontal_medio"])
    for w in (256,512,1024):
        for z,zoom in enumerate((.275,.5,1,2)):
            cores = []
            for p in range(3):
                frame = np.asarray(Image.open(raw/f"phase_{w}_{z}_{p}.png"),dtype=float)
                core = frame[round(264-108*zoom)+2:min(528,round(264+148*zoom)-1),:,:3]
                verify(core)
                cores.append(core)
            error = np.abs(cores[1]-(cores[0]+cores[2])/2).mean()
            detail = np.abs(np.diff(cores[0],axis=1)).mean()
            writer.writerow([w,zoom,round(error,4),round(detail,4)])
print("64 juntas e 36 fases sem vazamento magenta no interior")
