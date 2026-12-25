# Photo + parents' answers in, score from 0 to 1 out. No colour card needed.
# score = estimated blood level / 25. It is for the team only, never for parents.
import io
import json
from pathlib import Path

import numpy as np

from ai.prepare import (colour_numbers, crop_box, cut_tiles, open_photo, photo_problem,
                        tile_numbers)

MODEL_NAME = "skin-answers-v1"
HERE = Path(__file__).parent
M = dict(np.load(HERE / "model.npz"))    # read it all now, so many phones at once is safe
LOW = json.loads((HERE / "cutoffs.json").read_text())["low"]
NEED_SKIN = 0.6                         # this share of the box must be skin


def rbf(name, x):                       # a support vector model, saved as plain numbers
    x = (x - M[name + "_mean"]) / M[name + "_scale"]
    far = ((x[:, None] - M[name + "_points"][None]) ** 2).sum(2)
    return np.exp(-M[name + "_gamma"] * far) @ M[name + "_weights"] + M[name + "_start"]


def small_net(x):
    x = (x - M["net_mean"]) / M["net_scale"]
    for i in range(3):
        x = x @ M[f"net_w{i}"] + M[f"net_b{i}"]
        if i < 2:
            x = np.maximum(x, 0)
    return x[:, 0]


def answers(age_hours, premature):
    days = age_hours / 24
    return [days, min(days, 7), days < 1, bool(premature)]


def check_and_score(photo_bytes, age_hours, premature):
    img = open_photo(io.BytesIO(photo_bytes))
    problem = photo_problem(img)
    if problem in ("too_dark", "too_bright"):
        return {"score": None, "retake": problem}
    tiles = cut_tiles(crop_box(img))
    skin = rbf("skin", np.array([tile_numbers(t) for t in tiles])) > 0
    if skin.mean() < NEED_SKIN:
        return {"score": None, "retake": "not_on_skin"}
    if problem:
        return {"score": None, "retake": problem}
    pixels = np.concatenate([t.reshape(-1, 3) for t, ok in zip(tiles, skin) if ok])
    colour = colour_numbers(pixels[None])
    # Most training babies under 2 days or over 18 days had low levels, so the model trusts the age
    # too much there. Score those babies at the nearest usual age as well, and keep the higher one.
    ages = {age_hours, min(max(age_hours, 48), 18 * 24)}
    x = np.array([[*colour[0], *answers(a, premature)] for a in ages], dtype=float)
    level = ((rbf("blood", x) + small_net(x)) / 2).max()
    score = float(np.clip(level / 25, 0, 1))
    if (colour[0, :3] < M["range_low"]).any() or (colour[0, :3] > M["range_high"]).any():
        score = max(score, LOW)         # colour never seen in training: never Green
    return {"score": score, "retake": None}
