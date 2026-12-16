"""Builds the phone Gallery's sample photos from a folder of raw downloads.

Usage:
    python3 tool/prepare_gallery_images.py <raw_dir>

<raw_dir> holds one folder per album (camera, uae, kerala, wallpaper), each with .jpg files.
For every photo it writes two WebP files, so grids stay light and only the opened photo is large:
    assets/gallery/app/gallery/<album>/<name>.webp         full size (long edge up to 1080 px)
    assets/gallery/app/gallery/<album>/thumbs/<name>.webp  320x320 center crop, used by grids and covers
It also writes a thumbnail of the phone's own wallpaper (assets/images/wallpaper.webp), which is
the first photo of the Wallpaper album.
"""

import sys
from pathlib import Path

from PIL import Image, ImageOps

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "gallery" / "app" / "gallery"
FULL_EDGE = 1080
FULL_QUALITY = 70
MAX_FULL_BYTES = 150 * 1024
THUMB_SIZE = 320
THUMB_QUALITY = 65


def save_thumb(img: Image.Image, dest: Path) -> int:
    thumb = ImageOps.fit(img, (THUMB_SIZE, THUMB_SIZE), Image.LANCZOS)
    dest.parent.mkdir(parents=True, exist_ok=True)
    thumb.save(dest, "WEBP", quality=THUMB_QUALITY, method=6)
    return dest.stat().st_size


def main(raw: Path) -> None:
    total = 0
    for album_dir in sorted(p for p in raw.iterdir() if p.is_dir()):
        for src in sorted(album_dir.glob("*.jpg")):
            img = ImageOps.exif_transpose(Image.open(src)).convert("RGB")
            full = img.copy()
            full.thumbnail((FULL_EDGE, FULL_EDGE), Image.LANCZOS)
            dest = OUT / album_dir.name / f"{src.stem}.webp"
            dest.parent.mkdir(parents=True, exist_ok=True)
            quality = FULL_QUALITY
            full.save(dest, "WEBP", quality=quality, method=6)
            # Detailed photos get a lower quality until they fit the size budget.
            while dest.stat().st_size > MAX_FULL_BYTES and quality > 40:
                quality -= 8
                full.save(dest, "WEBP", quality=quality, method=6)
            thumb_size = save_thumb(img, OUT / album_dir.name / "thumbs" / f"{src.stem}.webp")
            total += dest.stat().st_size + thumb_size
            print(f"{album_dir.name}/{src.stem}: full {dest.stat().st_size // 1024} KB, thumb {thumb_size // 1024} KB")

    wallpaper = Image.open(ROOT / "assets" / "images" / "wallpaper.webp").convert("RGB")
    total += save_thumb(wallpaper, OUT / "wallpaper" / "thumbs" / "current.webp")
    print(f"total: {total // 1024} KB")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(Path(sys.argv[1]))
