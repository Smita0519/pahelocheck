# AI results

Training runs on the NJN dataset (zenodo.org/records/7825810, CC BY 4.0).
**The locked NJN photos (fold -1) have not been scored. The final test of the model we use is at the end.**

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

## First version 2 cut-offs (AI-24), replaced below

Our first server used the fold 0 model. Fold 0 check photos: 31 jaundiced, 85 normal. Small file AUC 0.828.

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

# Fixing the weak points

Two problems: too many false alarms, and heatmaps that point at the edges of the crop.

| Tried, all on 5 folds | Average AUC |
|---|---|
| Correct the light using the white sheet | 0.76 |
| Ignore the border of the crop | 0.71 to 0.76 |
| Small tiles of clean skin only | 0.69 to 0.77 |
| EfficientNet-B0 (not fine-tuned) | 0.76 to 0.80 |
| **Version 2 mixed with a skin colour model (best of our first try)** | **0.822**, worst 0.774 |

- Half of the score now comes from skin colour only, which cannot look at edges. The network half still can.
- The gain over version 2 is about 0.02, and could be zero with this few photos.
- The colour of the bed sheet alone gives AUC 0.70. The light was different for the two groups, so we do not use it.
- These were picked by comparing many ideas on the same folds, so the number is a little too kind.

Cut-offs now come from all 5 folds (153 jaundiced, 429 normal): low 0.31, high 0.79.

| Low line | Jaundiced caught | Normal cleared |
|---|---|---|
| **0.31 (used in our first try)** | 146 of 153 (95%) | 166 of 429 (39%) |
| 0.42 | 139 of 153 (91%) | 257 of 429 (60%) |
| 0.46 | 131 of 153 (86%) | 277 of 429 (65%) |
| 0.54 | 123 of 153 (80%) | 320 of 429 (75%) |

Why it is hard to go further: another study on the same photos (mdpi.com/2504-4990/7/4/136) reports
accuracy 0.78 and recall 0.75. It says staff labelled the babies by looking, not with a blood test.

# New model: skin colour and parents' answers

Trained on 596 babies from the NeoJaundice photos, which have real blood test results.
It needs only a phone photo, the baby's age and whether the baby was born early. **This is
the model our server uses now.** The training code is in `ai_training/skin_model/`.

Tested on 149 other babies, 447 photos, without the colour card:

| | First test | With the age fix (used now) |
|---|---|---|
| AUC | 0.863 | 0.861 |
| Jaundiced photos caught (12.9 or more) | 174 of 177 | 176 of 177 |
| High jaundice caught (15 or more) | 118 of 120 | 120 of 120 |
| Not jaundiced and cleared | 123 of 270 | 111 of 270 |
| Under 8 and cleared | 97 of 132 | 88 of 132 |

**The age fix:** very yellow babies under 2 days or over 18 days old could still get GREEN, because most
training babies of those ages had low levels. Now they are also scored as if they were 2 or 18 days
old, and the higher score counts. We found and chose this with the training babies only, then scored
the 149 babies a second time. It catches more jaundice but gives a few more false alarms.

We also trained MobileNetV3 on these photos. It scored 0.801 with the answers, and the simple model
0.849, so we kept the simple one.

Still weak: more than half of the babies below 12.9 get YELLOW or RED. No Nepali babies were tested.
Darker skin was only simulated, and yellow bulbs still cause false alarms.

**Blur check:** close-up skin is smooth, so the old limit of 5 refused all 300 skin-only training photos
we tried. It is now 1.2, which accepts them and still refuses strongly blurred close-ups. The
results above do not change, because no photo was refused in that test.

## Limits

- The training photos come from one hospital in China. No Nepali babies were tested.
- Darker skin and different light were only simulated. Real phone photos are not tested yet.
- It is a screening demo, not a diagnosis. No health worker has approved it.
