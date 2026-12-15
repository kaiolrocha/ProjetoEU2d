"""Raiz do repositório. Python + Pillow + NumPy. Nunca escreve nas fontes."""
from pathlib import Path
import csv
import hashlib
import json
import re
import numpy as np
from PIL import Image

here = Path("terreno/abc")
game = Path("projeto-eu2d")
target = game/"terrain/abc"
target.mkdir(parents=True, exist_ok=True)
surfaces = json.loads((target.parent/"family_a/catalog.gd").read_text("utf8").split("ITEMS = ")[1])
inventory = Path("terreno/inventario.csv")
head, *rows = list(csv.reader(inventory.open(encoding="utf-8-sig"), delimiter=";"))
names = {r[0]: r[1] for r in rows}
records, modules, edges = {}, {}, {}
proof = Image.new("RGB", (1024, 768), "#904564")


def source(p, status):
    with Image.open(p) as im:
        entry = dict(source=p.as_posix(), original=p.name, size=im.size, format=im.format,
                     mode=im.mode, alpha="A" in im.mode, bytes=p.stat().st_size,
                     sha256=hashlib.sha256(p.read_bytes()).hexdigest(), art=status)
        im.verify()
        return entry


for key, a in surfaces.items():
    p = Path(a["source"])
    info = source(p, a["art"])
    assert info["sha256"] == a["sha256"]
    records[key] = {**a, **info}

archive = source(next(Path("terreno/familia_c").glob("*007*sheet_v01*")), "Experimental arquivada")
files = sorted(Path("terreno/familia_b/fontes").glob("elyndor_b*"))
files += sorted(p for p in Path("terreno/familia_c").glob("elyndor_c*") if "sheet_v01" not in p.name)
for p in files:
    ids = re.findall("[bc][0-9]{3}", p.name)
    version = re.search("v[0-9]{2}", p.name)[0]
    assert version == {"c002":"v03", "c007":"v02", "c010":"v02", "c012":"v02"}.get(ids[0], "v01")
    info = source(p, "Corrigida/refinada indicada" if version != "v01" else "Produzida · confirmar")
    sheet = Image.open(p)
    n = sheet.height
    assert sheet.width == len(ids)*n
    if len(ids) == 2:
        alpha = np.asarray(sheet.getchannel("A"))
        assert alpha[:, n-1].min() >= 128 and alpha[:, n].max() < 128
    for i, code in enumerate(ids):
        im = sheet.crop((i*n, 0, (i+1)*n, n))
        num = int(code[1:])
        wall = code.startswith("c")
        side = (4 if num in (7,8) else 8) if len(ids)==2 else int(re.search(r"(\d)x", p.name)[1])
        width = side*32
        key = code.upper() + (" Terra" if "terra" in p.name else "")
        assert key not in modules
        face = ("E" if num <= 6 else "O") if wall else "Interior"
        item = dict(id=key, family=key[0], title=names[key[:4]] + key[4:], version=version,
                    orientation=face, width=width, native=n, origin=[0,0], textures={})
        if len(ids)==2:
            crop = here/f"elyndor_{code}_wall_{side}x{side}_{version}.png"
            im.save(crop)
            item.update(crop=crop.as_posix(), x=i*n)
            assert np.array_equal(np.asarray(Image.open(crop)), np.asarray(im))
        if wall:
            rgba = np.asarray(im)
            a = rgba[:,:,3]
            oriented = a if face=="O" else a[:,::-1]
            assert oriented[:,0].max()<128 and oriented[:,-1].min()>=128
            margin = (oriented>=128).argmax(axis=1)*width/n
            # Referência física robusta, independente da resolução.
            inset = round(float(np.median(margin)), 2)
            item["origin"] = [inset if face=="O" else -inset, 0]
            mask = (a>=128).astype(np.int8)
            splits = int((np.abs(np.diff(mask,axis=1)).sum(axis=1)>1).sum())
            pale = int(((rgba[:,:,:3].min(axis=2)>225)&(a>0)&(a<255)).sum())
            item.update(inset=inset, ends=[float(margin[0]),float(margin[-1])],
                        samples=margin[np.linspace(0,n-1,17).astype(int)].round(2).tolist(),
                        spread=np.percentile(margin-inset,[5,95]).round(2).tolist(),
                        split_rows=splits, pale_edge=pale)
            thumb = im.resize((256,256), Image.Resampling.LANCZOS)
            proof.paste(thumb, ((num-1)%4*256,(num-1)//4*256), thumb)
        else:
            assert im.convert("RGBA").getchannel("A").getextrema()==(255,255)
        for density in (2,4,8):
            size = density*width
            if size>n:
                continue
            out = target/str(density)/(key.lower().replace(" ","_")+".png")
            out.parent.mkdir(exist_ok=True)
            resized = im.resize((size,size), Image.Resampling.LANCZOS)
            resized.save(out)
            assert Image.open(out).size==(size,size)
            item["textures"][str(density)] = "res://"+out.relative_to(game).as_posix()
        item["technical"] = "Revisar borda" if wall and (splits or pale) else "Geometria verificada"
        modules[key] = item
        records[key] = {**info, **item}
        edges[key] = np.asarray(im.convert("RGB").resize((128,128)),dtype=float)

assert len(modules)==24
proof.save(here/"silhuetas.jpg",quality=95)
(here/"fontes.json").write_text(json.dumps(dict(items=records,archive=archive),ensure_ascii=False,indent=2), "utf8")
(target/"catalog.gd").write_text("# Gerado por terreno/abc/build.py\nextends RefCounted\n\nconst ITEMS = "+
                               json.dumps(modules,ensure_ascii=False,indent=2)+"\n","utf8")

with (here/"juntas.csv").open("w",newline="",encoding="utf8") as f:
    w = csv.writer(f)
    w.writerow(["de","para","eixo","degrau_u","delta_rgb","triagem"])
    for a,x in modules.items():
        for b,y in modules.items():
            if x["orientation"] != y["orientation"]:
                continue
            for axis in (["S"] if a.startswith("C") else ["E","S"]):
                u,v = edges[a],edges[b]
                step = 0
                if a.startswith("C"):
                    step = abs((x["ends"][1]-x["inset"])-(y["ends"][0]-y["inset"]))
                    sl = slice(0,72) if x["orientation"]=="E" else slice(-72,None)
                    u,v = u[:,sl],v[:,sl]
                if axis=="E":
                    u,v = u.transpose(1,0,2),v.transpose(1,0,2)
                delta = abs(u[-3:].mean(axis=0)-v[:3].mean(axis=0)).mean()
                grade = max(np.searchsorted([4,10,20],step),np.searchsorted([12,22,35],delta))
                w.writerow([a,b,axis,round(step,2),round(delta,2),
                            ["recomendada","tolerável","restrita","incompatível"][grade]])

with inventory.open("w",encoding="utf8",newline="") as f:
    w = csv.writer(f,delimiter=";",lineterminator="\n")
    w.writerow(head)
    for r in rows:
        if r[2] not in ("B","C"):
            w.writerow(r)
            continue
        if " Terra" in r[0]:
            continue
        for key,item in modules.items():
            if key[:4]!=r[0]:
                continue
            row = r.copy()
            row[:2] = [key,item["title"]]
            row[7:9] = [f'{item["native"]}² {item["version"]}'," / ".join(str(int(d)*item["width"]) for d in item["textures"])]
            row[14:] = [records[key]["art"],"ABC experimental","Pendente",item["technical"],
                        "Face orgânica · origem compensada" if key[0]=="C" else "Miolo opaco sem corpo próprio"]
            w.writerow(row)
