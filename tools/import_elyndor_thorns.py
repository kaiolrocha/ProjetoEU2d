"""Deriva texturas de jogo sem modificar as matrizes ou a galeria I."""
import argparse
import json
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / "projeto-eu2d"


def thorns(folder):
    output = GAME / "sprites/traps/elyndor"
    output.mkdir(exist_ok=True)
    fixed = Image.open(folder / "Espinheiro vivo das raízes esquecidas.png").convert("RGBA")
    sheet = Image.open(folder / "Seis poses do Espinheiro Vivo.png").convert("RGBA")
    assert fixed.size == (2172, 724) and sheet.size == (1774, 887)
    # Limites medidos no alfa. O corte horizontal da segunda linha fica
    # acima das pontas do quadro 4 e abaixo das raízes do quadro 2.
    frames = [fixed]
    for top, bottom in [(0, 282), (282, 600), (600, 887)]:
        for left in [0, 887]:
            frames.append(sheet.crop((left, top, left + 887, bottom)))
    for i, frame in enumerate(frames):
        alpha = frame.getchannel("A")
        frame.putalpha(alpha.point(lambda a: a if a >= 12 else 0))
        x, y, right, base = alpha.point(lambda a: 255 if a >= 100 else 0).getbbox()
        factor = 512 / (2112 if i == 0 else 860)
        crop = frame.crop((x-5, y-5, right+5, base+5))
        sprite = crop.resize(tuple(round(n*factor) for n in crop.size), Image.Resampling.LANCZOS)
        canvas = Image.new("RGBA", (544, 192))
        canvas.paste(sprite, (272-sprite.width//2, 176-sprite.height+round(5*factor)))
        assert canvas.getbbox()[1] > 8
        canvas.save(output / ("permanent.png" if i == 0 else f"reactive_{i}.png"))


def formations():
    art = GAME / "terrain/v03"
    output = art / "provisional_i/modules"
    output.mkdir(exist_ok=True)
    for key, item in json.loads((art / "sources.json").read_text(encoding="utf8")).items():
        if not key.startswith("I"):
            continue
        src = Image.open(ROOT / "terreno/familia I" / item["source"])
        if src.mode == "RGB":
            # Remover também o branco interno dos arcos. Suavizar a franja JPEG.
            rgb = np.asarray(src)
            alpha = np.clip((247 - rgb.min(axis=2).astype("int16")) * 8, 0, 255)
            src.putalpha(Image.fromarray(alpha.astype("uint8")))
        src.thumbnail(tuple(4*n for n in item["size"]), Image.Resampling.LANCZOS)
        src.save(output / f"{key}.png")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("folder", type=Path, help="Pasta com as duas matrizes aprovadas")
    thorns(parser.parse_args().folder)
    formations()
