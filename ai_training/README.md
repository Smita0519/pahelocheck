# ai_training

Code that trains the jaundice model. **The baby photos are not here and must never be pushed.**
They live in `pahelocheck_data` in your user folder (or wherever `PAHENLO_DATA` points):

    pahelocheck_data/raw/normal/normal/*.jpg
    pahelocheck_data/raw/jaundice/jaundice/*.jpg

Photos: NJN dataset, https://zenodo.org/records/7825810 (CC BY 4.0).

## Run it, in this order, from this folder

    py -3.12 -m venv .venv
    .venv\Scripts\activate
    pip install -r requirements.txt

| Command | Task | Makes |
|---|---|---|
| `python make_grids.py %USERPROFILE%\pahelocheck_data` | AI-06 | grids to look at |
| edit `bad.txt` and `groups.txt` | AI-06, AI-08 | photos to leave out, same-baby groups |
| `python make_labels.py` | AI-07, AI-08 | `labels.csv` |
| `python split.py` | AI-09 | `labels_split.csv`, fold -1 is the locked test |
| `python make_crops.py` | AI-10 | `crops/` |
| `python baseline.py` | AI-11 | simple colour model scores |
| `python train.py` | AI-12 | `runs/jaundice.keras` |
| `python convert.py` | AI-13 | `backend/ai/jaundice.tflite` |
| `python cutoffs.py` | AI-13 | `backend/ai/cutoffs.json` |
| `python crop_tool.py` | AI-16 | `crops_careful/`, by clicking |

`prepare.py` is only in `backend/ai/`, so training and the server prepare photos the same way.
Do not run any model on fold -1 before Day 3 (AI-28).
