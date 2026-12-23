"""AI-10: cut out the middle of every photo into crops_v1/ (224 x 224)."""
from collections import Counter
from concurrent.futures import ThreadPoolExecutor

import pandas as pd

from common import HERE, QUICK, crop_path, photo_path
from prepare import crop_box, open_photo, photo_problem

data = pd.read_csv(HERE / "labels_split.csv")
QUICK.mkdir(parents=True, exist_ok=True)


def one(name):
    img = open_photo(photo_path(name))
    crop_box(img).save(crop_path(name, QUICK))
    return photo_problem(img)


with ThreadPoolExecutor(6) as pool:
    problems = list(pool.map(one, data.file))
made = sum(crop_path(f, QUICK).exists() for f in data.file)
assert made == len(data)
print(made, "crops saved. Photo check on the full photos:", Counter(problems))
