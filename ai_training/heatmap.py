"""AI-23: show where the model looks, on check photos only.
Run: python heatmap.py [model name, default both_fold0]
Saves one sheet per run in runs/ (outside GitHub). Red areas raised the score most."""
import sys

import cv2
import keras
import numpy as np
from PIL import Image, ImageDraw

from common import RUNS, crop_path
from prepare import open_photo

NAME = sys.argv[1] if len(sys.argv) > 1 else "both_fold0"
model = keras.models.load_model(RUNS / f"{NAME}.keras")
base = next(m for m in model.layers if "MobileNetV3" in m.name)
importance = model.layers[-1].get_weights()[0][:, 0]     # 576 weights


def heatmap(photo):                         # photo: 224 x 224 x 3, 0 to 255
    maps = base.predict(photo[None].astype("float32"), verbose=0)[0]
    heat = np.maximum(maps @ importance, 0)              # 7 x 7 grid
    heat = cv2.resize(heat / (heat.max() + 1e-8), (224, 224))
    colour = cv2.applyColorMap((heat * 255).astype("uint8"), cv2.COLORMAP_JET)
    return cv2.addWeighted(photo, 0.6, cv2.cvtColor(colour, cv2.COLOR_BGR2RGB), 0.4, 0)


r = np.load(RUNS / f"{NAME}.npz")
wrong = np.abs(r["label"] - r["score"])
order = np.argsort(-wrong)
picks = np.concatenate([order[:14], order[-6:]])         # worst 14, then best 6
sheet = Image.new("RGB", (10 * 230, 4 * 250), "white")
draw = ImageDraw.Draw(sheet)
for i, j in enumerate(picks):
    photo = np.array(open_photo(crop_path(str(r["photo"][j]))))
    x, y = i % 10 * 230, i // 10 * 500
    sheet.paste(Image.fromarray(photo), (x, y))
    sheet.paste(Image.fromarray(heatmap(photo)), (x, y + 228))
    truth = "jaundiced" if r["label"][j] else "normal"
    draw.text((x + 2, y + 456), f"{r["photo"][j][:-4]}\n{truth}, score {r['score'][j]:.2f}",
              fill="black", font_size=16)
sheet.save(RUNS / f"heatmap_{NAME}.png")
print("saved", RUNS / f"heatmap_{NAME}.png")
