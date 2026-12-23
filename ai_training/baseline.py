"""AI-11: the simple colour model. MobileNetV3 has to beat this."""
import cv2
import numpy as np
import pandas as pd
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import roc_auc_score
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

from common import HERE, crop_path
from prepare import open_photo


def colour_numbers(file):
    rgb = np.array(open_photo(crop_path(file)))
    lab = cv2.cvtColor(rgb, cv2.COLOR_RGB2LAB)
    return lab.reshape(-1, 3).mean(axis=0)      # average L, a, b


data = pd.read_csv(HERE / "labels_split.csv")
data = data[data.fold >= 0].reset_index(drop=True)   # never touch the locked photos
X = np.array([colour_numbers(f) for f in data.file])
y = data.label.values
aucs = []
for k in range(5):
    train, check = data.fold != k, data.fold == k
    model = make_pipeline(StandardScaler(), LogisticRegression(class_weight="balanced"))
    model.fit(X[train], y[train])
    score = model.predict_proba(X[check])[:, 1]
    aucs.append(roc_auc_score(y[check], score))
    print("fold", k, "AUC", round(aucs[-1], 3))
print("average", round(np.mean(aucs), 3), "worst", round(min(aucs), 3))
