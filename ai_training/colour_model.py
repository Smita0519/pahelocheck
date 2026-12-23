"""Second opinion from skin colour alone, mixed half and half with MobileNetV3.

The network sometimes looks at the edges of the crop. This part cannot, because it only
knows the colour of the skin. Run after train.py (folds 0 to 4), compare.py both and
convert.py. Then run cutoffs.py."""
import json

import numpy as np
import pandas as pd
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import roc_auc_score
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

from common import AI, HERE, RUNS, crop_path
from prepare import open_photo, skin_colour


def logit(p):
    p = np.clip(p, 0.01, 0.99)
    return np.log(p / (1 - p))


data = pd.read_csv(HERE / "labels_split.csv")
data = data[data.fold >= 0].reset_index(drop=True)      # never the locked photos
X = np.array([skin_colour(open_photo(crop_path(f))) for f in data.file])
y, fold = data.label.values, data.fold.values
mixed, aucs = np.zeros(len(y)), []
for k in range(5):
    t = fold != k
    model = make_pipeline(StandardScaler(), LogisticRegression(
        C=0.1, class_weight="balanced", max_iter=3000)).fit(X[t], y[t])
    net = np.load(RUNS / f"both_fold{k}.npz", allow_pickle=True)["score"]
    colour = model.predict_proba(X[~t])[:, 1]
    mixed[~t] = 1 / (1 + np.exp(-(logit(net) + logit(colour)) / 2))
    aucs.append(roc_auc_score(y[~t], mixed[~t]))
    if k == 0:                                          # goes with the fold 0 network
        scale, line = model[0], model[1]
        (AI / "colour.json").write_text(json.dumps({
            "mean": scale.mean_.tolist(), "scale": scale.scale_.tolist(),
            "weights": line.coef_[0].tolist(), "start": float(line.intercept_[0])}) + "\n")
        small = np.load(RUNS / "small_scores.npy")
        np.save(RUNS / "server_scores.npy",
                1 / (1 + np.exp(-(logit(small) + logit(colour)) / 2)))
print("AUC", np.round(aucs, 3), "average", round(np.mean(aucs), 3), "worst", round(min(aucs), 3))
np.save(RUNS / "check_scores.npy", mixed)               # all 5 folds, for cutoffs.py
np.save(RUNS / "check_labels.npy", y)
