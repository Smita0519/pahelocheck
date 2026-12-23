"""AI-12, AI-19, AI-20: train MobileNetV3.  Run: python train.py [check fold] [crops]

crops: quick = middle of the photo (version 1), skin = careful crops only,
       both = learn from both, but always check on the careful crops (version 2)"""
import sys

import keras
import numpy as np
import pandas as pd
from keras import layers

from common import CROPS, HERE, QUICK, RUNS, crop_path
from prepare import open_photo

FOLD = int(sys.argv[1]) if len(sys.argv) > 1 else 0
KIND = sys.argv[2] if len(sys.argv) > 2 else "both"
keras.utils.set_random_seed(42)
RUNS.mkdir(parents=True, exist_ok=True)

data = pd.read_csv(HERE / "labels_split.csv")
data = data[data.fold >= 0]                     # the locked photos are never loaded


def load(folder):
    return np.array([np.array(open_photo(crop_path(f, folder))) for f in data.file],
                    dtype="float32")


X = load(QUICK if KIND == "quick" else CROPS)
y = data.label.values.astype("float32")
check = (data.fold == FOLD).values              # this fold checks the model
train = ~check                                  # the other four teach it
X_teach, y_teach = X[train], y[train]
if KIND == "both":
    X_teach = np.concatenate([X_teach, load(QUICK)[train]])
    y_teach = np.concatenate([y_teach, y_teach])

base = keras.applications.MobileNetV3Small(
    include_top=False, weights="imagenet", input_shape=(224, 224, 3))
base.trainable = False                          # freeze what it already knows

inputs = keras.Input((224, 224, 3))
x = layers.RandomFlip("horizontal")(inputs)
x = layers.RandomRotation(0.05)(x)
x = layers.RandomBrightness(0.1)(x)             # small light changes only
x = base(x, training=False)
x = layers.GlobalAveragePooling2D()(x)          # 576 summary numbers
x = layers.Dropout(0.3)(x)
output = layers.Dense(1, activation="sigmoid")(x)
model = keras.Model(inputs, output)

n, sick = train.sum(), y[train].sum()
weights = {0: n / (2 * (n - sick)), 1: n / (2 * sick)}


def teach(speed, epochs):
    stop = keras.callbacks.EarlyStopping("val_auc", mode="max", patience=5,
                                         restore_best_weights=True)
    model.compile(keras.optimizers.Adam(speed), "binary_crossentropy",
                  metrics=[keras.metrics.AUC(name="auc")])
    model.fit(X_teach, y_teach, validation_data=(X[check], y[check]),
              epochs=epochs, batch_size=32, class_weight=weights,
              callbacks=[stop], verbose=2)


teach(1e-3, 20)                                 # stage 1: only the new layer learns
base.trainable = True                           # stage 2: wake the last 20 layers
for i, layer in enumerate(base.layers):
    if i < len(base.layers) - 20 or isinstance(layer, layers.BatchNormalization):
        layer.trainable = False
teach(1e-5, 10)                                 # much smaller steps

name = f"{KIND}_fold{FOLD}"
model.save(RUNS / f"{name}.keras")
np.savez(RUNS / f"{name}.npz", photo=data.file[check].tolist(), label=y[check],
         score=model.predict(X[check], verbose=0)[:, 0])
print("saved", RUNS / f"{name}.keras")
