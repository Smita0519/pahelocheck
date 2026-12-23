"""AI-13, AI-24: shrink the model, then score the check photos with the small file.
Run: python convert.py [model name, default both_fold0]"""
import sys

import keras
import numpy as np
import pandas as pd
import tensorflow as tf
from ai_edge_litert.interpreter import Interpreter
from sklearn.metrics import roc_auc_score

from common import AI, HERE, RUNS, crop_path
from prepare import open_photo

NAME = sys.argv[1] if len(sys.argv) > 1 else "both_fold0"
FOLD = int(NAME[-1])
model = keras.models.load_model(RUNS / f"{NAME}.keras")
converter = tf.lite.TFLiteConverter.from_keras_model(model)
# Half precision (16-bit). Plain 8-bit moved one check score by 0.59, so it is not used.
converter.optimizations = [tf.lite.Optimize.DEFAULT]
converter.target_spec.supported_types = [tf.float16]
(AI / "jaundice.tflite").write_bytes(converter.convert())

net = Interpreter(str(AI / "jaundice.tflite"))
net.allocate_tensors()
IN = net.get_input_details()[0]["index"]
OUT = net.get_output_details()[0]["index"]


def small(x):
    net.set_tensor(IN, x[None])
    net.invoke()
    return float(net.get_tensor(OUT)[0, 0])


data = pd.read_csv(HERE / "labels_split.csv")
data = data[data.fold == FOLD]
X = np.array([np.array(open_photo(crop_path(f))) for f in data.file], dtype="float32")
big = model.predict(X, verbose=0)[:, 0]
tiny = np.array([small(x) for x in X])
np.save(RUNS / "check_scores.npy", tiny)
np.save(RUNS / "check_labels.npy", data.label.values)
print("size", round((AI / "jaundice.tflite").stat().st_size / 1e6, 2), "MB")
print("biggest score difference, big against small:", abs(big - tiny).max().round(3))
print("check AUC  big", round(roc_auc_score(data.label, big), 3),
      " small", round(roc_auc_score(data.label, tiny), 3))
