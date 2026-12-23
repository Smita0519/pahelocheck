# ai_training

**The new model is in `skin_model/`.** The files below made the model the app uses today, and
the new one still needs some of them (`common.py`, `crop_tool.py`, `crop_points.csv`, `labels_split.csv`).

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
| `python make_crops.py` | AI-10 | `crops_v1/`, quick crops from the middle |
| `python crop_tool.py --auto` | AI-16, AI-17 | `crops/`, careful skin crops |
| `python baseline.py` | AI-11, AI-18 | simple colour model scores |
| `python train.py 0` | AI-12, AI-19 | the model, checked on fold 0. Use 0 to 4 for AI-20 |
| `python heatmap.py` | AI-23 | where the model looks |
| `python convert.py` | AI-13, AI-24 | `backend/ai/jaundice.tflite` |
| `python compare.py both`, then `python colour_model.py` | after AI-26 | `backend/ai/colour.json`, needs folds 0 to 4 trained |
| `python cutoffs.py` | AI-13, AI-24 | `backend/ai/cutoffs.json` |
| `python same_answer.py` | AI-25 | server score against training score |
| `python photo_check.py` | AI-21, AI-22 | checks your own phone photos |

**Version names:** the network is always MobileNetV3-Small. `mobilenet-v1` and `mobilenet-v2`
are only our first and second trained versions of it.

`prepare.py` is only in `backend/ai/`, so training and the server prepare photos the same way.
Do not run any model on fold -1 before Day 3 (AI-28).
