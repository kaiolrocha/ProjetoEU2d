"""Python 3 + Pillow + NumPy. Recalcula a entrega ou verifica sem gravar."""
import csv
import hashlib
import io
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
LIB = ROOT / "projeto-eu2d/terrain/family_a"
CHECK = "--check" in sys.argv
SUPPORT = [208, 208, 208, 208, 208, 208, 208, 208]
MATERIAL = ["neutro", "rocha", "terra", "musgo", "raiz", "relevo", "rocha", "terra"]


def emit(path, data):
    if isinstance(data, str):
        data = data.encode()
    if CHECK:
        actual = path.read_bytes()
        if path.suffix != ".png":
            actual = actual.replace(b"\r\n", b"\n")
        assert actual == data, path
    else:
        path.parent.mkdir(exist_ok=True, parents=True)
        if not path.exists() or path.read_bytes() != data:
            path.write_bytes(data)


def table(name, rows):
    stream = io.StringIO()
    writer = csv.DictWriter(stream, fieldnames=rows[0], delimiter=";", lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
    emit(HERE / name, stream.getvalue())


def rgb(data):
    return ",".join(map(str, np.rint(data.mean(axis=(0, 1))).astype(int)))


def build(i, row):
    key, name = row[:2]
    version = "v02" if i == 0 else "v01"
    source = HERE / "fontes" if i else HERE.parent / "a001/v02"
    source /= f"elyndor_{key.lower()}_surface_4x4_{version}.png"
    sha = hashlib.sha256(source.read_bytes()).hexdigest()
    original = source.name if not i else f"{key}-{name}.png"
    local = ROOT / "arte-conceitual/cenarios/ancient_forest" / original
    if local.exists():
        assert hashlib.sha256(local.read_bytes()).hexdigest() == sha
    image = Image.open(source)
    assert image.size == (2048, 2048) and image.mode == "RGBA" and image.format == "PNG"
    w, h = image.size
    y = SUPPORT[i]
    a = np.asarray(image)[:, :, 3]
    core = a[y:]
    assert core.min() >= 244
    scale = 128 / w
    depth = (h-y)*scale
    item = dict(id=key, title=name, family="A", kind=row[4], version=version,
                source=source.relative_to(ROOT).as_posix(), original=original, sha256=sha,
                format="PNG RGBA8", size=[w,h], box=[128,128], cells=[4,4],
                support=y, origin=[0,y/h], scale=scale, margin=y*scale, depth=depth,
                fill=depth < 128, west=MATERIAL[i], east=["terra","musgo"][i-6] if i>=6 else MATERIAL[i],
                south="mineral provisório", orientation=row[9], art=row[14],
                technical=row[17], visual=row[16], textures={})
    data = np.asarray(image).astype(np.int16)
    strip = data[y:,:,:3]
    stats = dict(id=key, original=original, sha256=sha, formato="PNG RGBA8", px="2048×2048",
                 proporcao="1:1", bbox=image.getbbox(), bbox128=Image.fromarray(a>=128).getbbox(), zero=(a==0).sum(), parcial=((a>0)&(a<255)).sum(),
                 opaco=(a==255).sum(), opaco_pct=round(100*(a==255).mean(),4),
                 primeira_opaca=np.where(a.min(1)==255)[0][0], apoio=y, margem_u=y*scale,
                 massa_u=depth, falta_u=128-depth, residuos=(core<255).sum(), alfa_min=core.min(),
                 min_O=core[:,0].min(), min_E=core[:,-1].min(), min_S=core[-1].min(),
                 RGB_O=rgb(strip[:,:32]), RGB_E=rgb(strip[:,-32:]), RGB_S=rgb(strip[-128:]))
    for width in (256,512,1024):
        height = round(h*width/w)
        # RGBa é o modo de alfa pré-multiplicado do Pillow.
        resized = image.convert("RGBa").resize((width,height), Image.Resampling.LANCZOS).convert("RGBA")
        pixels = np.array(resized)
        alpha = pixels[round(y*height/h):,:,3]
        stats[f"corrigidos_{width}"] = (alpha<255).sum()
        alpha[:] = 255
        path = LIB / str(width) / (key.lower()+".png")
        buf = io.BytesIO()
        Image.fromarray(pixels).save(buf, format="PNG")
        emit(path, buf.getvalue())
        if CHECK:
            settings = Path(str(path)+".import").read_text().splitlines()
            for flag in ("compress/mode=0","mipmaps/generate=true","process/size_limit=0",
                         "process/fix_alpha_border=false","process/premult_alpha=false"):
                assert flag in settings, (path,flag)
        item["textures"][str(width)] = dict(path="res://"+path.relative_to(ROOT/"projeto-eu2d").as_posix(),
                                             size=[width,height], scale=128/width)
    return item, stats, (strip[:,:32].copy(),strip[:,-32:].copy())


def moss(edge):
    r,g,b = edge[:320].transpose(2,0,1)
    return round(((g>b+12)&(g>=r-8)).sum()/32/16,2)


def joints(edges):
    matrix, detail = [], []
    for left, (_,a) in edges.items():
        row = {"E/O":left}
        for right,(b,_) in edges.items():
            diff = np.abs(a[:,-1]-b[:,0]).mean(1)
            band = np.abs(a.mean(1)-b.mean(1))
            priority = (left,right) in [("A002","A007"),("A007","A003"),("A003","A008"),("A008","A004")]
            flag = "R" if diff.mean()>15 or diff[-128:].mean()>18 or abs(moss(a)-moss(b))>2 else "T"
            if max(left,right)>="A007" and not priority:
                flag = "O"
            if (left,right) in {("A001","A001"),("A002","A007"),("A007","A003")}:
                flag = "A"  # Revisão do usuário, Lote 03 v1.0
            row[right] = flag
            detail.append(dict(esquerda=left,direita=right,estado=flag,apoio_delta_u=0,
                               RGB_MAE=round(diff.mean(),2),RGB_p95=round(np.percentile(diff,95),2),
                               luz_delta=round(float(a.mean()-b.mean()),2),
                               musgo_E_u=moss(a),musgo_O_u=moss(b),
                               topo=round(band[:256].mean(),2),meio=round(band[256:-128].mean(),2),
                               base=round(diff[-128:].mean(),2),
                               maior_ruptura_y_u=round(diff.argmax()/16,2)))
        matrix.append(row)
    table("matriz.csv",matrix)
    table("juntas.csv",detail)


with (HERE.parent/"inventario.csv").open(encoding="utf-8-sig") as f:
    rows = list(csv.reader(f, delimiter=";"))[1:9]
catalog, diagnostics, edges = {}, [], {}
for index, record in enumerate(rows):
    key = f"A{index+1:03}"
    assert record[0] == key
    catalog[key], stats, edges[key] = build(index, record)
    diagnostics.append(stats)
    print(key, stats["sha256"], flush=True)
table("diagnostico.csv",diagnostics)
joints(edges)
emit(LIB/"catalog.gd", "# Gerado por terreno/familia_a/build.py\nextends RefCounted\n\nconst ITEMS = " +
     json.dumps(catalog, ensure_ascii=False, indent="\t")+"\n")
