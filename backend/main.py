import json
from pathlib import Path

from fastapi import FastAPI, File, Form, HTTPException, UploadFile

from ai.predict import MODEL_NAME, check_and_score
from rules import decide

app = FastAPI(title="PahenloCheck")

from fastapi.middleware.cors import CORSMiddleware
app.add_middleware(CORSMiddleware, allow_origins=["*"],
                   allow_methods=["*"], allow_headers=["*"])

CUT = json.loads((Path(__file__).parent / "ai/cutoffs.json").read_text())


@app.get("/health")
def health():
    return {"ok": True, "model": MODEL_NAME}


@app.post("/screen")
def screen(photo: UploadFile | None = File(None),
           age_hours: int = Form(ge=0, le=672),
           premature: bool = Form(),
           danger_signs: str = Form("")):
    signs = [s for s in danger_signs.split(",") if s]
    score = None
    if not signs:  # a danger sign needs no photo
        if photo is None:
            raise HTTPException(400, "photo is missing")
        try:
            ai = check_and_score(photo.file.read(), age_hours, premature)
        except OSError:
            raise HTTPException(400, "this file is not a photo")
        if ai["retake"]:
            return {"result": None, "score": None,
                    "reasons": [], "retake": ai["retake"]}
        score = round(ai["score"], 2)
    result, reasons = decide(score, CUT["low"], CUT["high"],
                             age_hours, premature, signs)
    return {"result": result, "score": score,
            "reasons": reasons, "retake": None}
