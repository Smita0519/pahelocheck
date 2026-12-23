"""AI-09: lock one fifth as the test set (fold -1), cut the rest into 5 folds."""
import pandas as pd
from sklearn.model_selection import StratifiedGroupKFold

from common import HERE

data = pd.read_csv(HERE / "labels.csv")
cutter = StratifiedGroupKFold(n_splits=5, shuffle=True, random_state=42)

# part 1 of 5 becomes the locked test set
rest, test = next(cutter.split(data, data.label, data.group))
data["fold"] = -1

# the other photos are cut into 5 folds for training and checking
left = data.iloc[rest]
for k, (_, check) in enumerate(cutter.split(left, left.label, left.group)):
    data.loc[left.index[check], "fold"] = k

assert (data.groupby("group").fold.nunique() == 1).all(), "a baby is in two folds"
data.to_csv(HERE / "labels_split.csv", index=False)
print(data.groupby("fold").label.agg(photos="size", jaundiced="sum"))
