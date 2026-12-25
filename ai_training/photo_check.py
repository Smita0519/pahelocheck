"""AI-21, AI-22: print brightness, sharpness and score for your own phone photos.

Put photos in pahelocheck_data/phone/ and start each name with what it is:
good_1.jpg  dark_1.jpg  bright_1.jpg  blurry_1.jpg   (AI-21)
light_window.jpg  light_shade.jpg  light_bulb.jpg    (AI-22, the same adult hand)

The score needs a baby's age, so every photo is scored as a 3 day old, not born early."""
import sys

import cv2
import numpy as np

from common import AI, DATA
from prepare import open_photo, photo_problem

WANT = {"good": None, "dark": "too_dark", "bright": "too_bright", "blurry": "blurry"}


def numbers(img):
    gray = cv2.cvtColor(np.array(img.resize((500, 500))), cv2.COLOR_RGB2GRAY)
    return gray.mean(), cv2.Laplacian(gray, cv2.CV_64F).var()


if __name__ == "__main__":
    sys.path.insert(0, str(AI.parent))
    from ai.predict import check_and_score

    right = total = 0
    for p in sorted((DATA / "phone").glob("*.*")):
        img = open_photo(p)
        light, sharp = numbers(img)
        kind, says = p.name.split("_")[0], photo_problem(img)
        note = ""
        if kind in WANT:
            total += 1
            right += says == WANT[kind]
            note = "ok" if says == WANT[kind] else "WRONG"
        print(f"{p.name:24} light {light:5.0f}  sharp {sharp:6.0f}  {says}  "
              f"score {check_and_score(p.read_bytes(), 72, False)['score']}  {note}")
    print(right, "of", total, "judged correctly")
