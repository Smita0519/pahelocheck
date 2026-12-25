# The model our server uses: skin colour and parents' answers

The server calls `check_and_score(photo_bytes, age_hours, premature)`. No colour card is needed.
If the box is not on bare skin it answers with the retake reason `not_on_skin`.
`/health` shows `skin-answers-v1`.

## Files
| File | Purpose |
|---|---|
| `backend/ai/predict.py` | photo + answers in, score out |
| `backend/ai/prepare.py` | opens, checks and measures the photo |
| `backend/ai/model.npz` | the trained model |
| `backend/ai/cutoffs.json` | low 0.36, high 0.60 |
| `make_skin_tiles.py` | makes the skin and cloth examples for the skin check |
| `train_new.py` | trains the model. It replaces the files in `backend/ai/` |
| `final_test.py` | the test on the locked babies. Already used, do not tune after it |

## Final test: 149 babies never used in training, 447 photos, no card
- AUC 0.861
- Caught 176 of 177 jaundiced photos (blood level 12.9 or more)
- Caught 120 of 120 with a level of 15 or more
- Cleared 111 of 270 other photos, and 88 of 132 with a level under 8

These are with the age fix. The first test, before it, is in `docs/results.md`.

## Limits
- One hospital in China. No Nepali babies tested.
- Darker skin and yellow light were only simulated on a computer.
- On the Iraq photos this kind of model scored only about 0.66.
- White paper correction is not built.
- The skin check can still be fooled by some cream or warm-lit cloth.

Photos: NeoJaundice (figshare 22302559, CC0). Skin check: NJN (zenodo 7825810, CC BY 4.0).
