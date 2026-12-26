from io import BytesIO

from fastapi.testclient import TestClient
from PIL import Image, ImageFilter

from main import app

client = TestClient(app)


def photo(colour):
    buf = BytesIO()
    Image.new("RGB", (300, 300), colour).save(buf, "JPEG")
    buf.seek(0)
    return ("a.jpg", buf, "image/jpeg")


def form(age=72, premature="false", signs=""):
    return {"age_hours": age, "premature": premature, "danger_signs": signs}


def test_health():
    assert client.get("/health").json()["ok"] is True


def test_normal_photo_answers_something():
    r = client.post("/screen", files={"photo": photo((200, 170, 140))}, data=form())
    body = r.json()
    assert r.status_code == 200
    assert body["result"] in ("GREEN", "YELLOW", "RED") or body["retake"]


def test_dark_photo_is_rejected():
    r = client.post("/screen", files={"photo": photo((5, 5, 5))}, data=form())
    assert r.status_code == 200 and r.json()["retake"]


def test_no_photo_no_danger_sign():
    assert client.post("/screen", data=form()).status_code == 400


def test_danger_sign_without_photo_is_red():
    r = client.post("/screen", data=form(signs="not_feeding"))
    assert r.json()["result"] == "RED"


def test_wrong_age():
    r = client.post("/screen", files={"photo": photo((200, 170, 140))}, data=form(age=9999))
    assert r.status_code == 422


def blue_cloth(blur=0):
    img = Image.new("RGB", (400, 400), (95, 130, 190))
    for x in range(0, 400, 20):
        img.paste((120, 155, 215), (x, 0, x + 10, 400))
    buf = BytesIO()
    img.filter(ImageFilter.GaussianBlur(blur)).save(buf, "PNG")
    buf.seek(0)
    return ("a.png", buf, "image/png")


def test_clear_photo_without_skin():
    r = client.post("/screen", files={"photo": blue_cloth()}, data=form())
    assert r.json()["retake"] == "not_on_skin"


def test_blurry_photo_says_blurry():
    r = client.post("/screen", files={"photo": blue_cloth(blur=30)}, data=form())
    assert r.json()["retake"] == "blurry"
