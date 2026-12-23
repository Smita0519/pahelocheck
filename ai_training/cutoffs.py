"""AI-13, part 2: choose the low and high lines from the check scores of all 5 folds."""
import json

import numpy as np

from common import AI, RUNS

y = np.load(RUNS / "check_labels.npy")
# the server rounds scores to 2 decimals before the rules, so do the same here
score = np.load(RUNS / "check_scores.npy").round(2)
sick, healthy = score[y == 1], score[y == 0]
lines = np.append(np.unique(score), 1.0)

# LOW: the highest line that still catches 95% of jaundiced photos
low = max(c for c in lines if (sick >= c).mean() >= 0.95)
# HIGH: the lowest line that at most 5% of normal photos pass
high = max(low, min(c for c in np.append(lines, 1.01) if (healthy >= c).mean() <= 0.05))

print(f"low {low:.2f}: caught {(sick >= low).sum()} of {len(sick)} jaundiced,",
      f"cleared {(healthy < low).sum()} of {len(healthy)} normal")
print(f"high {high:.2f}: RED for {(sick >= high).sum()} jaundiced",
      f"and {(healthy >= high).sum()} normal")
(AI / "cutoffs.json").write_text(
    json.dumps({"low": round(float(low), 2), "high": round(float(high), 2)}) + "\n")
