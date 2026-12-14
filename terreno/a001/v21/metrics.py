from pathlib import Path
import os
import numpy as np
from PIL import Image

folder = Path(os.environ["TEMP"]) / "a001_v21"

def read(name):
    with Image.open(folder / (name + ".png")) as im:
        assert im.size == (1280, 720)
        return np.array(im, dtype=float)[:, :, :3]

closed, opened = read("individual"), read("aberto")
changed = (closed != opened).any(axis=2)
expected = np.zeros_like(changed)
expected[628:680, 384:896] = True
assert np.array_equal(changed, expected), (changed.sum(), expected.sum())
print("base 512 x 52 px, fora da faixa", (changed & ~expected).sum())
for name, left, right, top, bottom in [
    ("individual",384,896,168,680), ("quatro",128,1152,440,696),
    ("dezesseis",77,1203,382,452), ("sola",256,1280,440,696),
    ("andar",0,1280,440,696), ("corrida",0,1280,440,696)]:
    a = read(name)
    region = a[top+2:bottom,left:right]
    holes = (region[:,:,0]-region[:,:,1] > 160).sum()
    print(name, "magenta", holes)
    assert holes == 0
for w in [256,512,1024]:
    for zoom, box in [(0,(385,452,90,1190)), (2,(442,696,0,1280))]:
        y,b,x,r = box
        frames = [read(f"pan_{w}_{zoom}_{i}")[y:b,x:r] for i in range(3)]
        for a in frames:
            assert (a[:,:,0]-a[:,:,1]).max() < 160
        p,q,t = frames
        print(w, [0.275,0.5,1][zoom], "residual", round(abs(q-(p+t)/2).mean(),3))
