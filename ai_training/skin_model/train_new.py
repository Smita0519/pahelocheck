"""Train the no-card model. Skin pixels + parents' answers -> blood level (bilirubin).

Photos: NeoJaundice, figshare 22302559 (CC0). 149 babies are locked for one final test."""
import json
import sys
from pathlib import Path

import cv2
import numpy as np
import pandas as pd
from joblib import Parallel, delayed
from sklearn.model_selection import GroupKFold, GroupShuffleSplit
from sklearn.neural_network import MLPRegressor
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC, SVR

HERE = Path(__file__).resolve().parent
AI = HERE.parent.parent / "backend" / "ai"       # the model the app uses
sys.path.insert(0, str(AI.parent))
from ai.prepare import colour_numbers  # noqa: E402

DATA = Path.home() / "pahelocheck_data"
NEO = DATA / "neojaundice" / "NeoJaundice"
MELANIN = np.array([1, 1.42, 2.42])     # darker skin takes away more blue than red
rng = np.random.default_rng(1)


def skin_pixels(name):                  # the middle of the hole in the card
    a = cv2.imdecode(np.fromfile(str(NEO / "images" / name), np.uint8), 1)[..., ::-1]
    h, w = a.shape[:2]
    a = cv2.resize(a[int(.36 * h):int(.64 * h), int(.36 * w):int(.64 * w)], (160, 160),
                   interpolation=cv2.INTER_AREA).reshape(-1, 3)
    return a[np.random.default_rng(0).choice(len(a), 600, replace=False)]


def change(pixels, tone, warm, bright):
    """Copies with darker skin, a yellower or bluer light, and more or less light."""
    p = pixels / 255
    p = np.where(p <= .04045, p / 12.92, ((p + .055) / 1.055) ** 2.4)
    p = np.clip(p * np.exp(-tone[:, None] * MELANIN + warm[:, None] * [1, 0, -1]
                           + bright[:, None])[:, None], 0, 1)
    return np.where(p <= .0031308, p * 12.92, 1.055 * p ** (1 / 2.4) - .055) * 255


def blood_model():
    return make_pipeline(StandardScaler(), SVR(C=5, epsilon=1, cache_size=500))


def net_model():
    return make_pipeline(StandardScaler(), MLPRegressor(
        hidden_layer_sizes=(32, 16), alpha=3, early_stopping=True, max_iter=300, random_state=0))


def table():
    t = pd.read_csv(NEO / "chd_jaundice_published_2.csv")
    open_, locked = next(GroupShuffleSplit(1, test_size=.2, random_state=42).split(
        t, groups=t.patient_id))
    return t.iloc[open_].reset_index(drop=True), t.iloc[locked].reset_index(drop=True)


if __name__ == "__main__":
    d, _ = table()
    level, baby = d["blood(mg/dL)"].values, d.patient_id.values
    days = d["age(day)"].fillna(5).values
    said = np.c_[days, np.minimum(days, 7), days < 1, d.gestational_age < 37].astype(float)
    pixels = np.array(Parallel(8)(delayed(skin_pixels)(n) for n in d.image_idx))
    n = len(d)
    sets = [colour_numbers(pixels)] + [colour_numbers(change(
        pixels, rng.uniform(0, .7, n), rng.normal(0, .12, n), rng.normal(0, .2, n)))
        for _ in range(3)]

    def fit(rows, make):
        X = np.vstack([np.hstack([s[rows], said[rows]]) for s in sets])
        return make().fit(X, np.tile(level[rows], len(sets)))

    folds = list(GroupKFold(5).split(said, level, baby))
    jobs = Parallel(8)(delayed(fit)(a, m) for a, _ in folds for m in (blood_model, net_model))
    guess = np.zeros(n)
    for i, (_, c) in enumerate(folds):
        X = np.hstack([sets[0][c], said[c]])
        guess[c] = (jobs[2 * i].predict(X) + jobs[2 * i + 1].predict(X)) / 2
    score, sick = np.clip(guess / 25, 0, 1).round(2), level >= 12.9
    low = max(v for v in np.unique(score) if (score[sick] >= v).mean() >= .95)
    high = min(v for v in np.unique(score) if (score[~sick] >= v).mean() <= .05)
    (AI / "cutoffs.json").write_text(json.dumps(
        {"low": round(float(low), 2), "high": round(float(high), 2)}) + "\n")
    print("low", low, "high", high, "| practice: caught", (score[sick] >= low).sum(), "of",
          sick.sum(), "cleared", (score[~sick] < low).sum(), "of", (~sick).sum(),
          "| RED", (score[sick] >= high).sum(), "sick", (score[~sick] >= high).sum(), "not")

    blood, net = fit(np.arange(n), blood_model), fit(np.arange(n), net_model)
    z = np.load(DATA / "runs" / "skin_tiles.npz")       # skin and cloth tiles from NJN
    skin = make_pipeline(StandardScaler(), SVC(C=3, class_weight="balanced")).fit(z["X"], z["Y"])
    out = {}
    for name, m in (("blood", blood), ("skin", skin)):
        out |= {f"{name}_mean": m[0].mean_, f"{name}_scale": m[0].scale_,
                f"{name}_points": m[1].support_vectors_, f"{name}_weights": m[1].dual_coef_[0],
                f"{name}_start": m[1].intercept_[0], f"{name}_gamma": m[1]._gamma}
    out |= {"net_mean": net[0].mean_, "net_scale": net[0].scale_}
    for i, (w, b) in enumerate(zip(net[1].coefs_, net[1].intercepts_)):
        out |= {f"net_w{i}": w, f"net_b{i}": b}
    seen = np.vstack(sets)[:, :3]
    out |= {"range_low": np.percentile(seen, .2, axis=0), "range_high": np.percentile(seen, 99.8, axis=0)}
    np.savez_compressed(AI / "model.npz", **out)
    X = np.hstack([sets[0][:200], said[:200]])
    np.savez(DATA / "runs" / "new_check.npz", X=X, y=(blood.predict(X) + net.predict(X)) / 2)
    print("saved", round((AI / "model.npz").stat().st_size / 1e6, 2), "MB")
