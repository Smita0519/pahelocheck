# ai_training

Code behind the jaundice model that our server uses. The model itself is in `backend/ai/`.

**The baby photos are not here and must never be pushed.** They live in `pahelocheck_data` in your
user folder:

    pahelocheck_data/neojaundice/NeoJaundice/      photos with blood test results, used for the model
    pahelocheck_data/raw/normal/normal/*.jpg       photos used only to tell skin from cloth
    pahelocheck_data/raw/jaundice/jaundice/*.jpg

## Set up, from this folder

    py -3.12 -m venv .venv
    .venv\Scripts\activate
    pip install -r requirements.txt

## Files

| File | What it does |
|---|---|
| `skin_model/` | trains and tests the model, see its README |
| `make_grids.py` | shows all photos in grids, to look through them |
| `bad.txt`, `groups.txt` | photos we left out, and photos of the same baby |
| `make_labels.py` | makes `labels.csv` |
| `split.py` | makes `labels_split.csv`, fold -1 is kept apart |
| `crop_tool.py`, `crop_points.csv` | cuts out bare skin. Run `python crop_tool.py --auto` |
| `photo_check.py` | checks your own phone photos |
| `common.py` | folder paths used by the other files |

We first tried MobileNetV3. It is not used now, but its results are in `docs/results.md`.

Photos: NeoJaundice (figshare 22302559, CC0) and NJN (zenodo.org/records/7825810, CC BY 4.0).
