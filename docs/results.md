# AI results

Training runs on the NJN dataset (zenodo.org/records/7825810, CC BY 4.0).
**The locked test photos (fold -1) have not been scored. No number here is a final result.**

## Photo count (AI-04)

| Folder | Files |
|---|---|
| normal | 560 |
| jaundice | 200 |
| **Total** | **760** (the paper is right, the website's 670 is not) |

## Cleaning (AI-06 to AI-09)

32 photos are left out. Names and reasons are in `ai_training/bad.txt`.

| Reason | Photos |
|---|---|
| Exact copy of another photo | 5 |
| Too blurry | 2 |
| Clothes or blankets, almost no bare body skin | 13 |
| Same baby found in both the normal and jaundice folders | 12 |

That leaves 728 photos: 537 normal and 191 jaundiced, in 227 same-baby groups matched by eye.
Mistakes in the matching are possible, because NJN gives no baby IDs.

| Fold | Photos | Jaundiced |
|---|---|---|
| -1 (locked test) | 146 | 38 |
| 0 | 116 | 31 |
| 1 | 117 | 31 |
| 2 | 117 | 31 |
| 3 | 116 | 30 |
| 4 | 116 | 30 |

## Simple colour model, quick centre crops (AI-11)

| Fold | AUC |
|---|---|
| 0 | 0.688 |
| 1 | 0.644 |
| 2 | 0.724 |
| 3 | 0.536 |
| 4 | 0.571 |
| **Average** | **0.633** |
| **Worst** | **0.536** |

## MobileNetV3, version 1 (AI-12, AI-13)

Trained on folds 1 to 4, checked on fold 0 only (31 jaundiced, 85 normal).

| | Fold 0 AUC |
|---|---|
| Simple colour model | 0.688 |
| MobileNetV3 | 0.888 |
| MobileNetV3, small .tflite file | 0.891 |

| Line | Value | On the fold 0 check photos |
|---|---|---|
| low | 0.20 | caught 30 of 31 jaundiced, but only 26 of 85 normal photos were cleared |
| high | 0.66 | RED for 19 of 31 jaundiced and 4 of 85 normal |

- These numbers are a little too kind: fold 0 also chose when to stop training and where the lines go.
- With these lines, 59 of 85 normal check photos get YELLOW or RED. Version 2 needs to improve this.
- The model file uses 16-bit numbers (1.95 MB). The 8-bit version moved one score by 0.59.

## Known problem: the model may use the background

Many jaundiced babies wear a light-treatment eye mask, and few normal babies do. The quick centre
crops still show masks, nappies and sheets, so the model may partly learn those and not the skin.
Careful skin-only crops (AI-16, AI-17) and the heatmaps (AI-23) are how we find out.
