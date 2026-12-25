"""Make small tiles of skin and of cloth, so the app can tell when the box is not on skin.

Uses the NJN photos and crops. The locked NJN photos are not used."""
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import cv2
import numpy as np
import pandas as pd

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parent.parent / "backend"), str(HERE.parent)]
from ai.prepare import cut_tiles, open_photo, tile_numbers  # noqa: E402
from common import RUNS, crop_path, photo_path  # noqa: E402
from crop_tool import crop_at, guess  # noqa: E402

# in these photos the first guess was skin, a face or hair, so they are not cloth examples
NOT_CLOTH = {f"normal ({i}).jpg" for i in (636, 642, 746, 1084, 702, 644, 1047)} | {
    f"jaundice ({i}).jpg" for i in (3, 60, 61, 82, 116, 117, 119, 143, 150, 51, 47, 48, 39)}


def skin_share(tile):
    y = cv2.cvtColor(tile, cv2.COLOR_RGB2YCrCb)
    return ((y[..., 1] > 136) & (y[..., 2] < 126)).mean()


def tiles_of(img):
    tiles = cut_tiles(img)
    return [tile_numbers(t) for t in tiles], [skin_share(t) for t in tiles]


def cut(img, x, y, part):
    left, top, side = crop_at(img, x, y, part)
    return img.crop((left, top, left + side, top + side))


def one_photo(row):
    img = open_photo(photo_path(row.file))
    rng = np.random.default_rng(len(row.file) * 1000 + int(row.group))
    numbers, share = tiles_of(open_photo(crop_path(row.file)))
    out = [(1, n) for n, s in zip(numbers[::3], share[::3]) if s > .9]
    if row.file in wrong_guess and row.file not in NOT_CLOTH:
        out += [(0, n) for n in tiles_of(cut(img, *guess(img), .15))[0][::2]]
    for part in (.5, .3, .15, .15, .08, .08, .08):
        numbers, share = tiles_of(cut(img, rng.random(), rng.random(), part))
        out += [(0, n) for n, s in zip(numbers[::3], share[::3]) if s < .45][:4]
    return out


data = pd.read_csv(HERE.parent / "labels_split.csv")
data = data[data.fold >= 0]
wrong_guess = set(pd.read_csv(HERE.parent / "crop_points.csv").file)
with ThreadPoolExecutor(4) as pool:
    rows = [r for photo in pool.map(one_photo, data.itertuples()) for r in photo]
Y = np.array([r[0] for r in rows])
X = np.array([r[1] for r in rows])
name = sys.argv[1] if len(sys.argv) > 1 else "skin_tiles.npz"
np.savez(RUNS / name, X=X, Y=Y)
print("skin tiles", (Y == 1).sum(), "cloth tiles", (Y == 0).sum())
