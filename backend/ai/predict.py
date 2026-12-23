# REAL MODEL: photo in, score from 0 to 1 out
import io
import json
from pathlib import Path
from threading import Lock

import numpy as np
from ai_edge_litert.interpreter import Interpreter

from ai.prepare import crop_box, open_photo, photo_problem, skin_colour

# v2 = our second trained version. The network itself is MobileNetV3-Small.
MODEL_NAME = "mobilenet-v2"
HERE = Path(__file__).parent
net = Interpreter(str(HERE / "jaundice.tflite"))
net.allocate_tensors()
IN = net.get_input_details()[0]["index"]
OUT = net.get_output_details()[0]["index"]
COLOUR = {k: np.array(v) for k, v in json.loads((HERE / "colour.json").read_text()).items()}
one_at_a_time = Lock()                  # two phones at once must not mix photos


def network_score(crop):
    x = np.array(crop, dtype="float32")[None]
    with one_at_a_time:
        net.set_tensor(IN, x)
        net.invoke()
        return float(net.get_tensor(OUT)[0, 0])


def colour_score(crop):
    x = (skin_colour(crop) - COLOUR["mean"]) / COLOUR["scale"]
    return float(1 / (1 + np.exp(-(x @ COLOUR["weights"] + COLOUR["start"]))))


def mix(a, b):                          # both opinions count the same
    a, b = np.clip([a, b], 0.01, 0.99)
    middle = (np.log(a / (1 - a)) + np.log(b / (1 - b))) / 2
    return float(1 / (1 + np.exp(-middle)))


def check_and_score(photo_bytes):
    img = open_photo(io.BytesIO(photo_bytes))
    problem = photo_problem(img)
    if problem:
        return {"score": None, "retake": problem}
    crop = crop_box(img)
    return {"score": mix(network_score(crop), colour_score(crop)), "retake": None}
