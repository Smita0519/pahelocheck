# New version: no colour card, uses parents' answers

Not in the app yet. All three of us must agree first, because the function changes.

## What changes
- **Aastha:** copy the `ai/` files into `backend/ai/`, and call
  `check_and_score(photo_bytes, age_hours, premature)`. The app already sends both answers.
- **Smita:** one new retake answer, `not_on_skin`: ask the parent to put the box on bare skin.
- `/health` will show `skin-answers-v1`.

## Files
| File | Purpose |
|---|---|
| `ai/predict.py` | photo + answers in, score out |
| `ai/prepare.py` | opens, checks and measures the photo |
| `ai/model.npz` | the trained model |
| `ai/cutoffs.json` | low 0.36, high 0.60 |
| `make_skin_tiles.py` | makes the skin and cloth examples for the skin check |
| `train_new.py` | trains the model |
| `final_test.py` | the test on the locked babies. Already used, do not tune after it |

## Final test: 149 babies never used in training, 447 photos, no card
- AUC 0.863
- Caught 174 of 177 jaundiced photos (blood level 12.9 or more)
- Caught 118 of 120 with a level of 15 or more
- Cleared 123 of 270 other photos, and 97 of 132 with a level under 8

## Limits
- One hospital in China. No Nepali babies tested.
- Darker skin and yellow light were only simulated on a computer.
- On the Iraq photos this kind of model scored only about 0.66.
- White paper correction is not built.
- The skin check can still be fooled by some cream or warm-lit cloth.

Photos: NeoJaundice (figshare 22302559, CC0). Skin check: NJN (zenodo 7825810, CC BY 4.0).
