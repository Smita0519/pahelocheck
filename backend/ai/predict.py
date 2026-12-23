# REAL MODEL: replaces the stand-in, same function name, same answer shape
import io
from pathlib import Path
from threading import Lock

import numpy as np
from ai_edge_litert.interpreter import Interpreter

from ai.prepare import crop_box, open_photo, photo_problem

# v2 = our second trained version. The network itself is MobileNetV3-Small.
MODEL_NAME = "mobilenet-v2"
net = Interpreter(str(Path(__file__).parent / "jaundice.tflite"))
net.allocate_tensors()
IN = net.get_input_details()[0]["index"]
OUT = net.get_output_details()[0]["index"]
one_at_a_time = Lock()                  # two phones at once must not mix photos


def check_and_score(photo_bytes):
    img = open_photo(io.BytesIO(photo_bytes))
    problem = photo_problem(img)
    if problem:
        return {"score": None, "retake": problem}
    x = np.array(crop_box(img), dtype="float32")[None]
    with one_at_a_time:
        net.set_tensor(IN, x)
        net.invoke()
        score = float(net.get_tensor(OUT)[0, 0])
    return {"score": score, "retake": None}
