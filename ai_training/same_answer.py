"""AI-25: the server must give the same score as the notebook for the same skin.

Each check photo is cut so that the chosen skin fills the middle half, as the app asks
the parent to do. Then it goes through the server's check_and_score."""
import io
import sys

import numpy as np
import pandas as pd
from PIL import Image

from common import AI, HERE, RUNS, photo_path
from crop_tool import POINTS, crop_at, guess
from prepare import open_photo

sys.path.insert(0, str(AI.parent))
from ai.predict import check_and_score  # noqa: E402


def as_app_photo(name):
    img = open_photo(photo_path(name))
    x, y, part = POINTS.get(name) or (*guess(img), 0.25)
    left, top, side = crop_at(img, x, y, part)
    side -= side % 2
    full = np.pad(np.array(img), ((side, side), (side, side), (0, 0)), "edge")
    a, b = top + side - side // 2, left + side - side // 2
    out = io.BytesIO()
    Image.fromarray(full[a:a + 2 * side, b:b + 2 * side]).save(out, "PNG")
    return out.getvalue()


if __name__ == "__main__":
    data = pd.read_csv(HERE / "labels_split.csv")
    data = data[data.fold == 0]
    notebook = np.load(RUNS / "server_scores.npy")
    server = [check_and_score(as_app_photo(f)) for f in data.file]
    diff = [abs(s["score"] - n) for s, n in zip(server, notebook) if s["score"] is not None]
    print("scored", len(diff), "of", len(data), "biggest difference", round(max(diff), 4))
    print("over 0.02:", sum(d >= 0.02 for d in diff))
    print("retake:", pd.Series([s["retake"] for s in server]).value_counts().to_dict())
