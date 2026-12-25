"""Send photos through the real predict.py, as the app would, without the colour card.

python final_test.py practice   babies used for training (only to find bugs)
python final_test.py locked     the 149 locked babies. Run once, then change nothing."""
import io
import json
import sys

import numpy as np
import pandas as pd
from joblib import Parallel, delayed
from PIL import Image
from sklearn.metrics import roc_auc_score

from train_new import AI, NEO, table  # first, it also finds the backend folder
from ai.predict import check_and_score

cut = json.load(open(AI / "cutoffs.json"))


def one(r):
    img = Image.open(NEO / "images" / r["image_idx"]).convert("RGB")
    w, h = img.size                     # keep only skin: the box is the middle half of this
    img = img.crop((int(.22 * w), int(.22 * h), int(.78 * w), int(.78 * h)))
    out = io.BytesIO()
    img.save(out, "PNG")
    age = r["age(day)"] if r["age(day)"] == r["age(day)"] else 5
    return check_and_score(out.getvalue(), round(age * 24), r["gestational_age"] < 37)


if __name__ == "__main__":
    d = table()[sys.argv[1] == "locked"]
    if sys.argv[1] != "locked":
        d = d.iloc[::4].reset_index(drop=True)
    R = Parallel(8)(delayed(one)(r) for r in d.to_dict("records"))
    d["score"] = [np.nan if r["score"] is None else round(r["score"], 2) for r in R]
    print("retakes:", pd.Series([r["retake"] for r in R]).value_counts().to_dict(), "of", len(d))
    d["place"] = d.image_idx.str[5]
    if sys.argv[1] == "locked":
        d.to_csv("locked_results.csv", index=False)
    for place in ["all", "1", "2", "3"]:
        q = d[d.score.notna() & ((d.place == place) | (place == "all"))]
        s, b = q.score, q["blood(mg/dL)"]
        sick = b >= 12.9
        print(f"photo {place}: AUC {roc_auc_score(sick, s):.3f} | caught {(s[sick] >= cut['low']).sum()}/{sick.sum()}"
              f" | cleared {(s[~sick] < cut['low']).sum()}/{(~sick).sum()}"
              f" | under 8 cleared {(s[b < 8] < cut['low']).sum()}/{(b < 8).sum()}"
              f" | 15 or more caught {(s[b >= 15] >= cut['low']).sum()}/{(b >= 15).sum()}"
              f" | RED {(s[sick] >= cut['high']).sum()} sick, {(s[~sick] >= cut['high']).sum()} not")
