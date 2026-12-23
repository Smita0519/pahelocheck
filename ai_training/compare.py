"""AI-19, AI-20: score every trained model on its own check fold, using the skin crops."""
import sys

import keras
import numpy as np
import pandas as pd
from sklearn.metrics import roc_auc_score

from common import HERE, RUNS, crop_path
from prepare import open_photo

data = pd.read_csv(HERE / "labels_split.csv")
data = data[data.fold >= 0]
for kind in sys.argv[1:] or ["quick", "skin", "both"]:
    aucs = []
    for k in range(5):
        path = RUNS / f"{kind}_fold{k}.keras"
        if not path.exists():
            continue
        d = data[data.fold == k]
        X = np.array([np.array(open_photo(crop_path(f))) for f in d.file], dtype="float32")
        score = keras.models.load_model(path).predict(X, verbose=0)[:, 0]
        np.savez(RUNS / f"{kind}_fold{k}.npz", photo=d.file.tolist(),
                 label=d.label.values, score=score)
        aucs.append(roc_auc_score(d.label, score))
    print(kind, np.round(aucs, 3), "average", round(np.mean(aucs), 3), "worst", round(min(aucs), 3))
