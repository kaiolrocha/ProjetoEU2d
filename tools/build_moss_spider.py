"""Run with py tools/build_moss_spider.py from a workspace with the local atlas toolkit."""
import json
import sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "projeto-eu2d/tests/asset_optimization"))
from sprite_pipeline import PROJECT, HALO, EXTRUSION, digest, extrude, plans, png, sprite_frames, verify

SOURCE = ROOT / "arte-conceitual/bestiario elyndor/moss_spider"
OUTPUT = PROJECT / "sprites/moss_spider"
CANVAS = (288, 224)
PIVOT = (144, 200)
# Columns, rows, fps, nominal side-view length calibrated on neutral body poses.
SHEETS = {
    "moss_spider_master": (1, 1, 0, 1404),
    "idle": (4, 2, 8, 422),
    "walk_start": (3, 2, 12, 490),
    "walk": (4, 4, 16, 401),
    "walk_stop": (3, 2, 12, 475),
    "run_start": (3, 2, 16, 438),
    "run": (4, 4, 24, 361),
    "run_stop": (3, 2, 16, 473),
    "turn": (4, 4, 24, 288),
    "alert": (3, 2, 12, 472),
    "alert_idle": (4, 2, 8, 420),
    "attack_prepare": (4, 2, 16, 424),
    "attack_bite": (4, 3, 24, 331),
    "attack_recovery": (4, 2, 16, 415),
    "hurt": (3, 2, 16, 525),
    "death": (4, 4, 16, 332),
    "dead_idle": (1, 1, 1, 332),
}
FILES = {"moss_spider_master": "Aranha de Musgo e Madeira", "death": "Aranha Musgosa em Colapso",
         "walk_stop": "moss_spider_walk_stop_v2", "attack_bite": "moss_spider_bite"}


def poses(image, cols, rows):
    alpha = np.asarray(image)[:, :, 3]
    # Locate separate bodies on the whole sheet. Never threshold the output alpha.
    _, labels, stats, centers = cv2.connectedComponentsWithStats((alpha > 16).astype("uint8"))
    indices = np.flatnonzero(stats[:, 4] > 5000)
    lookup = np.zeros(len(stats), np.int32)
    slots = {}
    for k in indices:
        if k == 0:
            continue
        x, y = centers[k]
        slot = int(y * rows / image.height) * cols + int(x * cols / image.width)
        assert slot not in slots
        slots[slot] = k
        lookup[k] = k
    assert len(slots) == cols * rows
    # Assign faint fringes to the nearest body, even across a nominal cell seam.
    dist, ids = cv2.distanceTransformWithLabels((lookup[labels] == 0).astype("uint8"),
                                                cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_CCOMP)
    for slot in range(len(slots)):
        k = slots[slot]
        x, y, w, h, _ = map(int, stats[k])
        box = (max(x-6, 0), max(y-6, 0), min(x+w+6, image.width), min(y+h+6, image.height))
        area = np.s_[box[1]:box[3], box[0]:box[2]]
        own = ids[area][labels[area] == k][0]
        mask = (ids[area] == own) & (dist[area] <= 5)
        cell = image.crop(box)
        cell.putalpha(Image.fromarray(np.where(mask, alpha[area], 0).astype("uint8")))
        core = np.asarray(cell)[:, :, 3] > 128
        yy, xx = np.nonzero(core)
        bounds = [int(xx.min()+box[0]), int(yy.min()+box[1]),
                  int(xx.max()+box[0]+1), int(yy.max()+box[1]+1)]
        assert bounds[0] > 0 and bounds[1] > 0 and bounds[2] < image.width and bounds[3] < image.height
        yield cell, box, bounds


def build():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    frames, sheets, sequences, crops, atlas, pages = {}, {}, {}, {}, {}, {}
    manifest = dict(canvas=CANVAS, pivot=PIVOT, halo=HALO, extrusion=EXTRUSION,
                    sources=sheets, frames=frames, sequences=sequences, pages=pages)
    items = []
    for name, (cols, rows, fps, length) in SHEETS.items():
        path = SOURCE / (FILES.get(name, "moss_spider_" + name) + ".png")
        image = Image.open(path)
        assert image.format == "PNG" and image.mode == "RGBA"
        rgb = np.asarray(image)
        visible = rgb[rgb[:, :, 3] > 160, :3]
        sheets[name] = dict(file=path.name, size=image.size, grid=(cols, rows), sha256=digest(path.read_bytes()),
                            bytes=path.stat().st_size, mean_rgb=visible.mean(0).round(2).tolist(),
                            std_rgb=visible.std(0).round(2).tolist(), scale=224/length)
        cells = list(poses(image, cols, rows))
        if name == "death":
            final = image.crop((1086, 814, 1448, 1086))
        if name == "dead_idle":
            assert image.size == final.size and image.tobytes() == final.tobytes()
            sequences[name] = dict(slots=[("moss_spider_death_016", 1.0)], fps=1, loop=0)
            continue
        slots = []
        for i, (cell, box, bounds) in enumerate(cells, 1):
            # Side-view abdominal masses remain stable during extension of the front legs.
            # Register the feet, keeping the entire painted vertical arc above them.
            left, _, right, ground = bounds
            axis = (left + right) / 2
            if name in ("attack_bite", "attack_prepare", "attack_recovery", "death"):
                axis = left + length / 2
            s = length / 224
            frame = cell.transform(CANVAS, Image.Transform.AFFINE, (
                s, 0, axis - box[0] - PIVOT[0]*s, 0, s, ground - box[1] - PIVOT[1]*s
            ), resample=Image.Resampling.BICUBIC)
            x, y, r, b = frame.getbbox()
            assert x >= HALO and y >= HALO and r+HALO <= CANVAS[0] and b+HALO <= CANVAS[1]
            key = f"moss_spider_{name}_{i:03}"
            if not fps:
                (OUTPUT / "moss_spider_master.png").write_bytes(png(frame))
                sheets[name].update(bounds=bounds, anchor=(axis, ground))
                continue
            crop = frame.crop((x-HALO, y-HALO, r+HALO, b+HALO))
            fingerprint = digest(png(crop))
            frames[key] = dict(source=name, box=box, bounds=bounds, anchor=(axis, ground),
                               physical_size=crop.size, logical_size=CANVAS, offset=(x-HALO, y-HALO),
                               sha256=fingerprint)
            items.append((key, fingerprint, *crop.size))
            crops[key] = frame, crop
            slots.append((key, 1.0))
        if fps:
            sequences[name] = dict(slots=slots, fps=fps, loop=int(name in ("idle", "walk", "run", "alert_idle")))
    for index, (size, placements) in enumerate(plans(items, "adaptive")[0], 1):
        path = Path(f"moss_spider_atlas_{index:02}.png")
        page = Image.new("RGBA", size)
        for _, key, x, y in placements:
            extrude(page, crops[key][1], x, y)
            atlas[key] = dict(page=path, origin=(x, y))
            frames[key].update(page=path.name, origin=(x, y))
        payload = png(page)
        (OUTPUT / path).write_bytes(payload)
        pages[path.name] = dict(size=size, bytes=len(payload), sha256=digest(payload))
        with Image.open(OUTPUT / path) as encoded:
            for _, key, x, y in placements:
                frame, crop = crops[key]
                verify(frame, encoded.crop((x, y, x+crop.width, y+crop.height)), frames[key]["offset"])
    (OUTPUT / "moss_spider_frames.tres").write_bytes(sprite_frames(OUTPUT, sequences, frames, atlas, "atlas"))
    (OUTPUT / "manifest.json").write_text(json.dumps(manifest, indent=2, ensure_ascii=False)+"\n", encoding="utf8")
    print(pages, len(items), len(set(item[1] for item in items)))


if __name__ == "__main__":
    build()
