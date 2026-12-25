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


def photo_problem(img, min_sharp=1.2, min_light=60, max_light=220):
    small = np.array(img.resize((500, 500)))
    gray = cv2.cvtColor(small, cv2.COLOR_RGB2GRAY)
    if gray.mean() < min_light:
        return "too_dark"
    if gray.mean() > max_light:
        return "too_bright"
    if cv2.Laplacian(gray, cv2.CV_64F).var() < min_sharp:
        return "blurry"
    return None                         # None means the photo is fine


def colour_numbers(pixels):
    """15 numbers for the colour of each group of skin pixels (groups, pixels, 3), 0 to 255."""
    lab = cv2.cvtColor((np.asarray(pixels) / 255).astype("float32"), cv2.COLOR_RGB2LAB)
    low, middle, high = np.percentile(lab, [10, 50, 90], axis=1)
    return np.hstack([lab.mean(1), middle, lab.std(1), low, high])


def cut_tiles(crop):
    """The crop as 16 small tiles, 40 x 40 each."""
    a = cv2.resize(np.array(crop), (160, 160), interpolation=cv2.INTER_AREA)
    return [a[r:r + 40, c:c + 40] for r in range(0, 160, 40) for c in range(0, 160, 40)]


def tile_numbers(tile):
    """10 numbers that help tell skin from cloth."""
    lab = cv2.cvtColor((tile / 255).astype("float32"), cv2.COLOR_RGB2LAB)
    light, a, b = lab[..., 0], lab[..., 1], lab[..., 2]
    return [light.mean(), a.mean(), b.mean(), light.std(), a.std(), b.std(),
            a.mean() / (light.mean() + 5), b.mean() / (light.mean() + 5),
            a.mean() / (abs(b.mean()) + 5), np.abs(cv2.Laplacian(light, cv2.CV_32F)).mean()]
