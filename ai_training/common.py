"""Shared paths. The photos live OUTSIDE this repo. Set PAHENLO_DATA to move them."""
import os
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
AI = HERE.parent / "backend" / "ai"
DATA = Path(os.environ.get("PAHENLO_DATA", Path.home() / "pahelocheck_data"))
CROPS = DATA / "crops"         # careful crops, skin only
QUICK = DATA / "crops_v1"      # quick crops from the middle of the photo
RUNS = DATA / "runs"          # models and scores that are not pushed

sys.path.insert(0, str(AI))   # so everyone uses the one prepare.py


def photo_path(name):
    """'normal (1).jpg' -> .../raw/normal/normal/normal (1).jpg"""
    kind = name.split(" ")[0]
    return DATA / "raw" / kind / kind / name


def crop_path(name, folder=CROPS):
    """Crops are PNG because JPG changes the pixels a little, and then the scores."""
    return folder / name.replace(".jpg", ".png")
