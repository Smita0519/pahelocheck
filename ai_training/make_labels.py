"""AI-07 and AI-08: write labels.csv (file, label, group). 0 normal, 1 jaundiced."""
import re

import pandas as pd

from common import DATA, HERE

bad = {s.strip() for s in open(HERE / "bad.txt") if s.strip() and s[0] != "#"}

group_of = {}
for g, line in enumerate(s for s in open(HERE / "groups.txt") if s.strip() and s[0] != "#"):
    kind, *parts = line.split()
    for part in parts:
        a, _, b = part.partition("-")
        for n in range(int(a), int(b or a) + 1):
            name = f"{kind} ({n}).jpg"
            assert name not in group_of, f"{name} is in two groups"
            group_of[name] = g

rows, everything = [], []
extra = 1000                        # photos not in groups.txt: one group each
for label, kind in enumerate(["normal", "jaundice"]):
    names = [p.name for p in (DATA / "raw" / kind / kind).glob("*.jpg")]
    names.sort(key=lambda s: int(re.search(r"\((\d+)\)", s)[1]))
    everything += names
    for name in names:
        if name in bad:
            continue
        if name not in group_of:
            group_of[name] = extra
            extra += 1
        rows.append((name, label, group_of[name]))

assert bad <= set(everything), bad - set(everything)
assert set(group_of) <= set(everything), set(group_of) - set(everything)
data = pd.DataFrame(rows, columns=["file", "label", "group"])
assert len(data) == len(everything) - len(bad)
data.to_csv(HERE / "labels.csv", index=False)
print(len(everything), "photos -", len(bad), "bad =", len(data), "rows")
print(data.groupby("label").agg(photos=("file", "size"), groups=("group", "nunique")))
