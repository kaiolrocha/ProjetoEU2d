"""Importação offline das fontes locais v1.7 e das folhas de locomoção.
Python + Pillow, NumPy e OpenCV. Não grava cenas, nem altera os originais.
"""
from pathlib import Path
import json
import re

import cv2
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / "projeto-eu2d"
SOURCE = ROOT / "terreno"
ART = GAME / "terrain/v03"
ACTOR = GAME / "sprites/player/transitions"


def parts(image, count, columns):
    # As células nominais cortam as poses e várias pranchas saíram fora da grade.
    alpha = np.asarray(image.getchannel("A"))
    _, mask, stats, _ = cv2.connectedComponentsWithStats((alpha >= 96).astype("uint8"))
    regions = [(y, x, w, h, i) for i, (x, y, w, h, area) in enumerate(stats)
               if i and area > 1500]
    assert len(regions) == count, regions
    regions.sort()
    for start in range(0, count, columns):
        for y, x, w, h, i in sorted(regions[start:start+columns], key=lambda r: r[1]):
            box = (x-6, y-6, x+w+6, y+h+6)
            piece = image.crop(tuple(map(int, box)))
            core = mask[y-6:y+h+6, x-6:x+w+6] == i
            fringe = cv2.dilate(core.astype("uint8"), np.ones((9, 9), "uint8"))
            piece.putalpha(Image.fromarray(fringe * np.asarray(piece.getchannel("A"))))
            yield piece


def animations():
    ACTOR.mkdir(parents=True, exist_ok=True)
    ext, regions, animations = [], [], []
    originals = ROOT / "arte-conceitual/player/_Originais"
    for p in sorted(originals.glob("player_*.png")):
        name = re.sub("(_sheet)?_v01$", "", p.stem[7:])
        if name == "master_source":
            continue
        cols = 4 if name in ("idle_turn", "walk_turn", "run_turn") else 3
        frames = list(parts(Image.open(p), cols*2, cols))
        atlas = Image.new("RGBA", (512*cols, 1024))
        resource = name + ".png"
        ext.append(f'[ext_resource type="Texture2D" path="res://sprites/player/transitions/{resource}" id="{name}"]')
        refs = []
        # Alturas de referência por folha, preservando flexão, voo e recuperação.
        height = {"crouch_turn": 192, "crouch_walk_start": 202, "crouch_walk_stop": 202,
                  "run_turn": 282}.get(name, 320)
        factor = height / max(im.height-12 for im in frames)
        for i, im in enumerate(frames):
            frame = im.resize(tuple(round(d*factor) for d in im.size), Image.Resampling.LANCZOS)
            alpha = np.asarray(frame.getchannel("A")) >= 128
            bottom = np.where(alpha)[0].max()+1
            # Centro da pelve, evitando que um pé estendido arraste o pivô.
            waist = np.where(alpha[int(frame.height*.47):int(frame.height*.56)])[1]
            anchor = round(float(np.median(waist)))
            air = 20 if (name, i) in {("walk_to_run", 5), ("run_to_walk", 0), ("run_turn", 7)} else 0
            x, y = 256-anchor, int(448-bottom-air)
            assert min(x, y, 512-x-frame.width, 512-y-frame.height) >= 8
            left, top = (i % cols)*512, (i // cols)*512
            atlas.paste(frame, (left+x, top+y))
            key = f"{name}_{i}"
            regions.append(f'[sub_resource type="AtlasTexture" id="{key}"]\natlas = ExtResource("{name}")\nregion = Rect2({left}, {top}, 512, 512)')
            refs.append('{"duration": 1.0, "texture": SubResource("' + key + '")}')
        atlas.save(ACTOR / resource)
        fps = {"run_turn": 32, "walk_turn": 28, "idle_turn": 26}.get(name, 24)
        animations.append('{"frames": [' + ', '.join(refs) + '], "loop": false, '
                          + f'"name": &"{name}", "speed": {fps}.0' + '}')
    assert len(animations) == 10 and len(regions) == 66
    (ACTOR / "locomotion.tres").write_text('\n\n'.join([
        '[gd_resource type="SpriteFrames" format=3]', '\n'.join(ext), *regions,
        '[resource]\nanimations = [' + ',\n'.join(animations) + ']\n']), encoding="utf8")


def profile(key, w, h):
    n = int(key[1:])
    if key[0] == "D":
        pts = {10: [(0,32),(32,32),(96,0)], 11: [(0,32),(64,0),(96,0)],
               12: [(0,64),(128,32),(192,0)], 13: [(0,32),(64,0),(128,32)],
               14: [(0,0),(64,32),(128,0)]}.get(n-14 if n>14 else n, [(0,32),(w,0)])
        return [(w-x,y) for x,y in reversed(pts)] if n>14 else pts
    if key[0] == "E" and (5<=n<=13 or 18<=n<=26):
        pts = [(0,h-32),(32,h-32),(32,0),(w,0)]
        return [(w-x,y) for x,y in reversed(pts)] if n>=18 else pts
    if key[0] == "G" and n<=6:
        return [(0,64),(w,32)] if n<=3 else [(0,32),(w,64)]
    return []


def align(piece, line, w, h, ceiling):
    # Remapeamento vertical por coluna para a cota do guia. Reter o relevo
    # local da franja. Degraus têm duas faixas e uma face vertical medida.
    if ceiling:
        piece = piece.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
        line = [(x,h-y) for x,y in line]
    data = np.asarray(piece)
    silhouette = data[:,:,3] > 127
    top = silhouette.argmax(axis=0)
    first, last = np.where(silhouette.any(axis=0))[0][[0,-1]]
    xs = np.arange(4*w) / 4
    if len(line) == 4:
        mid = line[1][0]
        edges = np.diff(cv2.medianBlur(top.astype('float32'), 5).ravel())
        margin = int(len(edges)*.16)
        lip = margin + np.argmax(abs(edges[margin:-margin]))
        source_x = np.interp(xs, [0, mid, w], [first+2, lip, last-2])
        target = np.where(xs < mid, line[0][1], line[-1][1])
    else:
        source_x = np.linspace(first+2,last-2,len(xs))
        target = np.interp(xs, *zip(*line))
    surface = top[source_x.astype(int)]
    smooth = cv2.GaussianBlur(surface.astype('float32').reshape(1,-1), (13,1), 3).ravel()
    shift = np.clip(surface-smooth, -piece.height*.02, piece.height*.02)
    # 4 u de margem transparente para o musgo.
    sy = surface-shift
    ty = (target+4)*4
    ys = np.arange(4*(h+4))[:,None]
    map_y = sy+(ys-ty)*(piece.height-7-sy)/np.maximum(1,4*(h+4)-ty)
    out = Image.fromarray(cv2.remap(data, np.broadcast_to(source_x,map_y.shape).astype('float32'),
                                    map_y.astype('float32'),cv2.INTER_LINEAR))
    return out.transpose(Image.Transpose.FLIP_TOP_BOTTOM) if ceiling else out


def terrain():
    ART.mkdir(parents=True, exist_ok=True)
    html = next(SOURCE.glob("*v1.7.html")).read_text(encoding="utf8")
    atlas = json.loads(html.split('type="application/json">')[1].split('</script>')[0])
    rows = {r["ID"]: r for r in atlas["rows"]}
    manifest = {}
    for sheet in atlas['production']['sheets']:
        family, number = sheet['id'].split('-S')
        if family not in "DEFGH":
            continue
        pattern = {"D":"familia_d/"+sheet["file"], "E":"familie_E/"+sheet["file"],
                   "F":f"Familia_F/F0{number}.png", "G":f"familia_G/G-S{number}*",
                   "H":f"familia H/*_{number}*.png"}[family]
        path = next(p for p in SOURCE.glob(pattern) if "bright" not in p.name)
        im = Image.open(path)
        ids = sheet["ids"]
        if sheet["id"] == "H-S03":
            pieces = [im.crop((x,y,x+768,y+341)) for y in (0,341,682) for x in (0,768)]
        else:
            count = len(ids)
            cols = {"D": [1,1,3,3,2,1,1], "F":[1,2,1,2], "H":[1,1]}.get(family,[2]*8)[int(number)-1]
            pieces = list(parts(im, count, cols))
        for key, piece in zip(ids, pieces, strict=True):
            row = rows[key]
            w,h = row["w"], row["h"]
            line = profile(key,w,h)
            if line:
                # G-S01 veio com o sentido oposto ao guia G4E/G4O.
                if key in ("G001", "G004"):
                    piece = piece.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
                out = align(piece,line,w,h,family=="G")
            else:
                box = piece.getchannel("A").point(lambda a: 255 if a>95 else 0).getbbox()
                piece = piece.crop(box)
                if family=="H":
                    piece.thumbnail((4*w,4*h), Image.Resampling.LANCZOS)
                    out = piece
                else:
                    out = piece.resize((4*w,4*h),Image.Resampling.LANCZOS)
            out.save(ART / (key+".png"))
            manifest[key] = dict(source=path.name, size=[w,h], profile=line, status=row["Arte"])
    # As caixas I são apenas indicativas. Preservar o fundo nas provas JPEG.
    gallery = ART / "provisional_i"
    gallery.mkdir(exist_ok=True)
    for path in sorted((SOURCE / "familia I").iterdir()):
        key = re.search(r"I\d{3}",path.name)[0]
        if key == "I008" and "v02" not in path.name:
            continue
        row = rows[key]
        im = Image.open(path)
        im.thumbnail((2*row['w'],2*row['h']),Image.Resampling.LANCZOS)
        im.save(gallery / (key+".png"))
        manifest[key] = dict(source=path.name, size=[row['w'],row['h']], status=row['Arte'])
    (ART / "sources.json").write_text(json.dumps(manifest,indent=2,ensure_ascii=False)+"\n",encoding="utf8")


if __name__ == "__main__":
    animations()
    terrain()
