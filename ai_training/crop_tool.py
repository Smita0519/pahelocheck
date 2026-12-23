"""AI-16: careful crops by hand.

Run:  python crop_tool.py
The orange box is the program's guess at the best bare skin.
  Left click    move the box to the middle of the bare skin
  Mouse wheel   make the box bigger or smaller
  Enter/Space   save this crop and go to the next photo
  B             skip this photo (it stays in the list for next time)
  Left arrow    go back one photo
  Esc           stop. Start again later and it continues where you stopped.

python crop_tool.py --auto  saves the guess for every photo without a crop yet.
Names in recrop.txt are left out, because the guess was checked by eye and is wrong.

Crops go to crops_careful/ beside crops/. The old crops are not changed.
"""
import sys
import tkinter as tk
from concurrent.futures import ThreadPoolExecutor

import cv2
import numpy as np
import pandas as pd
from PIL import ImageTk

from common import DATA, HERE, crop_path, photo_path
from prepare import open_photo

OUT = DATA / "crops_careful"
VIEW = 800                      # size of the photo on the screen


def guess(img):
    """Middle of the largest area of skin-like colour, as (x, y) from 0 to 1."""
    small = cv2.cvtColor(np.array(img.resize((200, 200))), cv2.COLOR_RGB2YCrCb)
    skin = cv2.inRange(small, (50, 137, 75), (245, 180, 127))
    skin = cv2.morphologyEx(skin, cv2.MORPH_OPEN, np.ones((5, 5), np.uint8))
    skin = cv2.copyMakeBorder(skin, 1, 1, 1, 1, cv2.BORDER_CONSTANT, value=0)
    far = cv2.distanceTransform(skin, cv2.DIST_L2, 5)
    y, x = np.unravel_index(far.argmax(), far.shape)
    return (x - 1) / 200, (y - 1) / 200


def crop_at(img, x, y, part):
    """Square crop around (x, y). It is moved inside if it would leave the photo."""
    side = int(min(img.size) * part)
    left = min(max(int(x * img.width - side / 2), 0), img.width - side)
    top = min(max(int(y * img.height - side / 2), 0), img.height - side)
    return left, top, side


def save_crop(img, x, y, part, name):
    left, top, side = crop_at(img, x, y, part)
    box = img.crop((left, top, left + side, top + side)).resize((224, 224))
    box.save(crop_path(name, OUT))


def auto(name):
    img = open_photo(photo_path(name))
    save_crop(img, *guess(img), 0.25, name)


class App:
    def __init__(self, root, files):
        self.root, self.files, self.i = root, files, 0
        self.canvas = tk.Canvas(root, width=VIEW, height=VIEW)
        self.canvas.pack()
        self.canvas.bind("<Button-1>", self.click)
        root.bind("<MouseWheel>", self.wheel)
        root.bind("<Return>", self.save)
        root.bind("<space>", self.save)
        root.bind("b", lambda e: self.move(1))
        root.bind("<Left>", lambda e: self.move(-1))
        root.bind("<Escape>", lambda e: root.destroy())
        self.show()

    def show(self):
        self.img = open_photo(photo_path(self.files[self.i]))
        self.x, self.y = guess(self.img)
        self.part = 0.25
        scale = VIEW / max(self.img.size)
        self.size = int(self.img.width * scale), int(self.img.height * scale)
        self.photo = ImageTk.PhotoImage(self.img.resize(self.size))
        done = len(list(OUT.glob("*.png")))
        self.root.title(f"{self.files[self.i]}   saved so far: {done}")
        self.draw()

    def draw(self):
        left, top, side = crop_at(self.img, self.x, self.y, self.part)
        s = self.size[0] / self.img.width
        self.canvas.delete("all")
        self.canvas.create_image(0, 0, image=self.photo, anchor="nw")
        self.canvas.create_rectangle(left * s, top * s, (left + side) * s,
                                     (top + side) * s, outline="orange", width=4)

    def click(self, e):
        self.x, self.y = e.x / self.size[0], e.y / self.size[1]
        self.draw()

    def wheel(self, e):
        self.part = min(0.6, max(0.1, self.part + (0.03 if e.delta > 0 else -0.03)))
        self.draw()

    def save(self, _=None):
        save_crop(self.img, self.x, self.y, self.part, self.files[self.i])
        self.move(1)

    def move(self, step):
        self.i = max(0, self.i + step)
        if self.i >= len(self.files):
            self.root.destroy()
        else:
            self.show()


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    names = pd.read_csv(HERE / "labels_split.csv").file
    left = [f for f in names if not crop_path(f, OUT).exists()]
    print(len(names) - len(left), "done,", len(left), "left")
    if "--auto" in sys.argv:
        wrong = HERE / "recrop.txt"
        skip = set(wrong.read_text().splitlines()) if wrong.exists() else set()
        with ThreadPoolExecutor(4) as pool:
            list(pool.map(auto, [f for f in left if f not in skip]))
    elif left:
        window = tk.Tk()
        App(window, left)
        window.mainloop()
