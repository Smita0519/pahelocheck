from PIL import Image, ImageOps
import cv2
import numpy as np


def open_photo(file):                   # read the photo
    img = Image.open(file)
    img = ImageOps.exif_transpose(img)  # turn it the right way up
    return img.convert("RGB")           # always red, green, blue


def crop_box(img, part=0.5, size=224):
    side = int(min(img.size) * part)    # the guide box in the middle
    left = (img.width - side) // 2
    top = (img.height - side) // 2
    box = img.crop((left, top, left + side, top + side))
    return box.resize((size, size))


def photo_problem(img, min_sharp=15, min_light=60, max_light=220):
    small = np.array(img.resize((500, 500)))
    gray = cv2.cvtColor(small, cv2.COLOR_RGB2GRAY)
    if gray.mean() < min_light:
        return "too_dark"
    if gray.mean() > max_light:
        return "too_bright"
    if cv2.Laplacian(gray, cv2.CV_64F).var() < min_sharp:
        return "blurry"
    return None                         # None means the photo is fine


def skin_colour(crop):
    """15 numbers that describe the colour of the skin only, not where it is."""
    rgb = np.array(crop)
    ycc = cv2.cvtColor(rgb, cv2.COLOR_RGB2YCrCb)
    skin = (ycc[..., 1] > 135) & (ycc[..., 2] < 130)
    if skin.mean() < 0.1:               # almost no skin found: use the whole crop
        skin[:] = True
    lab = cv2.cvtColor((rgb / 255).astype("float32"), cv2.COLOR_RGB2LAB)[skin]
    low, high = np.percentile(lab, [10, 90], axis=0)
    return np.concatenate([lab.mean(0), np.median(lab, 0), lab.std(0), low, high])
