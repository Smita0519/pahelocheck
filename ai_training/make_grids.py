"""AI-06: show every photo in grids of 30, with the file name under each one.

Run:  python make_grids.py C:/Users/HP/pahelocheck_data
Reads raw/, writes grids/. Both stay outside GitHub because they hold baby photos.
"""
import re
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

from PIL import Image, ImageDraw, ImageOps


def number(p):
    return int(re.search(r"\((\d+)\)", p.name).group(1))


def one_grid(job):
    photos, out = job
    sheet = Image.new("RGB", (6 * 250, 5 * 270), "white")
    draw = ImageDraw.Draw(sheet)
    for i, p in enumerate(photos):
        img = ImageOps.exif_transpose(Image.open(p)).convert("RGB")
        img.thumbnail((246, 246))
        x, y = i % 6 * 250, i // 6 * 270
        sheet.paste(img, (x + 2, y + 2))
        draw.text((x + 5, y + 249), p.stem, fill="black", font_size=18)
    sheet.save(out, quality=85)


if __name__ == "__main__":
    data = Path(sys.argv[1])
    (data / "grids").mkdir(exist_ok=True)
    jobs = []
    for name in ("jaundice", "normal"):
        photos = sorted((data / "raw" / name / name).glob("*.jpg"), key=number)
        for i in range(0, len(photos), 30):
            jobs.append((photos[i:i + 30], data / "grids" / f"{name}_{i // 30:02d}.jpg"))
    with ProcessPoolExecutor(6) as pool:
        list(pool.map(one_grid, jobs))
    print(len(jobs), "grids saved")
