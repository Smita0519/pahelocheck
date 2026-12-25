# PahenloCheck backend

The server behind the PahenloCheck app. It receives a skin photo and a few answers, asks the model
for a score, applies our safety rules and returns GREEN, YELLOW or RED.

**This is a screening demo, not a diagnosis. No health worker has approved the rules yet.**

## Online address

https://pahelocheck.onrender.com (free plan: the first call after a rest can take up to a minute)

- `GET /health` shows `{"ok": true, "model": "<model name>"}`.
- `GET /docs` is a test page where you can try the server in a browser.

## What the app sends and gets back

`POST /screen`, form-data (not JSON)

| Field | Type | Notes |
|---|---|---|
| `photo` | file | Needed unless a danger sign is sent |
| `age_hours` | number | 0 to 672 |
| `premature` | true or false | Born early or not |
| `danger_signs` | text | Comma-separated, empty if none, for example `not_feeding,fits` |

Answer:

```json
{"result": "GREEN" | "YELLOW" | "RED" | null, "score": 0.42, "reasons": ["jaundice_score"], "retake": null}
```

If `retake` is not null (`too_dark`, `too_bright`, `blurry`, `not_on_skin`), `result` is null and the app asks
for a new photo. The score is for the team only and is never shown to parents.

## The safety rules (`rules.py`)

The first line that matches decides.

1. Any danger sign: RED (no photo needed)
2. Score at or above the high line: RED
3. Score at or above the low line and baby under 24 hours old: RED
4. Score at or above the low line and baby premature: RED
5. Score at or above the low line: YELLOW
6. Baby premature, no jaundice score: YELLOW
7. Otherwise: GREEN

The lines (`low` and `high`) are in `backend/ai/cutoffs.json`.

## Run it on your laptop

```
cd backend
py -3.12 -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
uvicorn main:app --reload
```

Open http://localhost:8000/docs.

## Run the tests

```
cd backend
pip install pytest httpx
python -m pytest
```

Run it inside `backend`. Expected: 17 passed (11 rule tests, 6 server tests).

## Backup if the online server fails

1. Start the server on the laptop: `uvicorn main:app --port 8000` (inside `backend`).
2. In a second terminal: `cloudflared tunnel --url http://localhost:8000`.
3. It prints a temporary `https://....trycloudflare.com` address. Open `/health` on it to check.
4. Give that address to the app. It changes every time.

## Keeping the free server awake

UptimeRobot calls `/health` every 5 minutes. Still open `/health` a few minutes before a demo.

## Privacy

- Our code does not save or print photos (checked with a search of `main.py`, `rules.py` and `ai/*.py`).
- The app asks for no name and no phone number, only age, premature or not, and danger signs.

## The model

Built by Anshu in `backend/ai/` (training code in `ai_training/`). Results and limits are in `docs/results.md`.
Main limits: trained on babies from one hospital in China, no Nepali babies tested, darker skin and
different light only simulated, many false alarms by design.

Dataset credit and licence: **https://springernature.figshare.com/articles/dataset/NeoJaundice_Neonatal_Jaundice_Evaluation_in_Demographic_Images/22302559**

## Team

Anshu (model), Aastha (server, rules, Nepali text and voice), Smita (app).