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
- With these lines, 59 of 85 normal check photos get YELLOW or RED. See Day 2 for version 2.
- The model file uses 16-bit numbers (1.95 MB). The 8-bit version moved one score by 0.59.

# Day 2

## Careful crops (AI-17, AI-18)

All 728 photos now have a crop of bare skin. The crop tool found the skin in 622 photos.
For the other 106 the spot was picked by eye and saved in `ai_training/crop_points.csv`.

## Five folds, all checked on skin crops (AI-18 to AI-20)

| AUC | Fold 0 | 1 | 2 | 3 | 4 | Average | Worst |
|---|---|---|---|---|---|---|---|
| Simple colour model | 0.701 | 0.837 | 0.853 | 0.713 | 0.704 | 0.762 | 0.701 |
| Version 1 (trained on quick crops) | 0.829 | 0.673 | 0.771 | 0.783 | 0.738 | 0.759 | 0.673 |
| Trained on skin crops only | 0.761 | 0.758 | 0.760 | 0.818 | 0.767 | 0.773 | 0.758 |
| **Version 2 (trained on both)** | 0.825 | 0.774 | 0.779 | 0.845 | 0.783 | **0.801** | **0.774** |

- Version 2 is the best, but only a little better than the simple colour model. The colour model wins on folds 1 and 2.
- On fold 0, version 1 scored 0.888 on quick crops but 0.829 on skin only. It was using the background a bit.
- Fold numbers are a little too kind, because each check fold also chose when to stop training.

## Final cut-offs (AI-24)

The server uses the fold 0 model. Fold 0 check photos: 31 jaundiced, 85 normal. Small file AUC 0.828.

| Line | Value | Result |
|---|---|---|
| low | 0.33 | caught 30 of 31 jaundiced, cleared only 28 of 85 normal |
| high | 0.77 | RED for 12 of 31 jaundiced and 4 of 85 normal |

57 of 85 normal photos still get YELLOW or RED. That is the price of missing very few jaundiced babies.

## Photo checks (AI-21, not finished)

The blur line was 40 and rejected 16 of 58 good close-up skin photos. It is now 15 and rejects 7 of 58.
Still to do: test with 20 real phone photos (`photo_check.py`).

## Light test (AI-22)

Not done yet. Needs photos of the same adult hand in three kinds of light.

## Where the model looks (AI-23)

Looked at 20 check photos, including the biggest mistakes. The model often looks at the edges and
corners of the crop and not the middle of the skin. So it has not fully learned skin colour.

## Same-answer test (AI-25)

104 check photos went through the server code and the training code. Biggest difference: 0.0.
The other 12 were stopped by the blur check.
