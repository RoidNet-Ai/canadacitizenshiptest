"""Draws the app icon (maple leaf with a pass check) into assets/icon/icon.png."""
import math
from pathlib import Path
from PIL import Image, ImageDraw

SIZE, SS = 1024, 3
OUT = Path(__file__).resolve().parent.parent / 'assets' / 'icon' / 'icon.png'


# Right half of a stylised 11-point maple leaf (x, y), y grows downward, tip at -1.
HALF = [(0.0, -1.0), (0.13, -0.70), (0.27, -0.76), (0.24, -0.44), (0.50, -0.60),
        (0.57, -0.50), (0.72, -0.55), (0.62, -0.22), (0.93, -0.20), (0.80, 0.02),
        (0.90, 0.14), (0.52, 0.22), (0.46, 0.34), (0.10, 0.28), (0.07, 0.66),
        (0.0, 0.66)]


def leaf_points(cx, cy, scale):
    right = [(cx + x * scale, cy + y * scale) for x, y in HALF]
    left = [(cx - x * scale, cy + y * scale) for x, y in reversed(HALF[1:-1])]
    return right + left


def main():
    n = SIZE * SS
    img = Image.new('RGB', (n, n))
    px = ImageDraw.Draw(img)
    for y in range(n):
        k = y / n
        px.line([(0, y), (n, y)], fill=(int(8 + 10 * k), int(52 + 40 * k), int(48 + 36 * k)))
    d = ImageDraw.Draw(img)
    d.polygon(leaf_points(n / 2, n * 0.50, n * 0.36), fill=(247, 241, 227))
    # Pass check inside the leaf.
    w = int(n * 0.045)
    check = [(n * 0.41, n * 0.50), (n * 0.48, n * 0.57), (n * 0.60, n * 0.40)]
    d.line(check, fill=(179, 18, 43), width=w, joint='curve')
    for x, y in (check[0], check[2]):
        d.ellipse([x - w / 2, y - w / 2, x + w / 2, y + w / 2], fill=(179, 18, 43))
    OUT.parent.mkdir(parents=True, exist_ok=True)
    img.resize((SIZE, SIZE), Image.LANCZOS).save(OUT)


if __name__ == '__main__':
    main()
