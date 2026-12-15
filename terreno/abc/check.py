"""Auditoria dos PNGs, fontes e interfaces em unidades físicas (perfil padrão)."""
from pathlib import Path
from hashlib import sha256
import csv
import json
import numpy as np
from PIL import Image, ImageDraw

here = Path("terreno/abc")
data = json.loads((here/"fontes.json").read_text("utf8"))
items = data["items"]
images = {}
diagnostics = []
assert len(items)==32
for info in [*items.values(), data["archive"]]:
    assert sha256(Path(info["source"]).read_bytes()).hexdigest()==info["sha256"]
for key, info in items.items():
    if key.startswith("A"):
        images[key] = np.array(Image.open(info["textures"]["512"]["path"].replace("res://","projeto-eu2d/")).convert("RGBA"))
        assert info["margin"]==13 and info["depth"]==115
        continue
    width = info["width"]
    if "crop" in info:
        im = Image.open(info["source"])
        assert np.array_equal(np.asarray(im)[:,info["x"]:info["x"]+im.height],np.asarray(Image.open(info["crop"])))
    assert width in (32,64,128,256)
    assert set(info["textures"])=={str(d) for d in (2,4,8) if d*width<=info["native"]}
    for d, path in info["textures"].items():
        p = Path(path.replace("res://","projeto-eu2d/"))
        imp = Path(str(p)+".import").read_text()
        assert all(k in imp for k in ["compress/mode=0","mipmaps/generate=false","process/fix_alpha_border=true",path])
        pixels = np.asarray(Image.open(p).convert("RGBA"))
        assert pixels.shape==(width*int(d),width*int(d),4)
        a = pixels[:,:,3]
        if key.startswith("B"):
            assert a.min()==255 and info["origin"]==[0,0]
        else:
            face = info["orientation"]
            external = a if face=="O" else a[:,::-1]
            assert external[:,0].max()<128 and external[:,-1].min()>=128
            assert abs(np.median((external>=128).argmax(axis=1))/int(d)-abs(info["origin"][0]))<=1
            assert (info["origin"][0]>0)==(face=="O")
            if d=="4":
                # Separar vazios internos do exterior, sem alterar o arquivo importado.
                mask = Image.fromarray(np.pad((a>=128).astype("uint8"),1)).copy()
                ImageDraw.floodfill(mask,(0,0),2)
                holes = int((np.asarray(mask)==0).sum())
                ImageDraw.floodfill(mask,(1 if face=="E" else len(a),1),3)
                islands = int((np.asarray(mask)==1).sum())
                diagnostics.append([key,holes,islands,info["pale_edge"],info["split_rows"]])
        if d=="4":
            images[key]=pixels

with (here/"interfaces.csv").open("w",encoding="utf8",newline="") as file:
    w = csv.writer(file)
    w.writerow(["par","interface","janela_u","delta_rgb","alfa_min","triagem"])
    for b,mid in images.items():
        if not b.startswith("B"):
            continue
        for key,src in images.items():
            n = min(len(src),len(mid))
            if key.startswith("A"):
                # 4 u de sobreposição, comparar as faixas contíguas ao fim da pintura.
                l,r = src[-4:,:n],mid[16:20,:n]
                alpha = mid[:68,:n,3].min()
                axis = "A/B"
            elif key.startswith("C"):
                if items[key]["orientation"]=="E":
                    l,r = mid[:n,-4:],src[:n,:4]
                else:
                    l,r = src[:n,-4:],mid[:n,:4]
                alpha = min(l[:,:,3].min(),r[:,:,3].min())
                axis = "B/C"
            else:
                continue
            delta = np.abs(l[:,:,:3].astype(float)-r[:,:,:3]).mean()
            grade = np.searchsorted([12,22,35],delta) if alpha>=128 else 3
            w.writerow([key+"+"+b,axis,n//4,round(delta,2),alpha,
                        ["recomendada","tolerável","restrita","incompatível"][grade]])
with (here/"alfa.csv").open("w",encoding="utf8",newline="") as file:
    w = csv.writer(file)
    w.writerow(["id","vazios_px_4","ilhas_px_4","claros_parciais_nativos","linhas_multiplas_nativas"])
    w.writerows(diagnostics)
print("32 IDs · 70 perfis B/C · 4 recortes · 240 interfaces · OK")
