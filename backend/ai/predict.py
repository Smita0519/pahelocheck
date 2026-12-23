# STAND-IN: gives a fixed answer until the real model is ready
MODEL_NAME = "stand-in"


def check_and_score(photo_bytes):
    # retake is None, "too_dark", "too_bright" or "blurry"
    return {"score": 0.62, "retake": None}
