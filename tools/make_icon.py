"""The listing icon (icon.png at the mod root, 128 x 128): the copied radiant core picture (CC BY-NC-SA 4.0, see
CREDITS-ART.md) scaled up 6x with hard pixels, on our own dusk gradient with a soft glow behind it.

    python tools/make_icon.py
"""
import math
from pathlib import Path

from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "assets" / "sunnyevolution" / "textures" / "item" / "components" / "radiant_core.png"
OUT = ROOT / "icon.png"
N = 128


def lerp(a, b, t):
    return tuple(round(x + (y - x) * t) for x, y in zip(a, b))


def main():
    core = Image.open(SRC).convert("RGBA")
    core = core.crop((0, 0, core.width, core.width))  # first frame if animated
    bg = Image.new("RGBA", (N, N))
    top, mid, bottom = (20, 12, 40), (70, 30, 90), (150, 90, 200)
    for y in range(N):
        for x in range(N):
            d = math.hypot(x - N / 2, y - N * 0.55) / (N * 0.75)
            t = min(1.0, d)
            c = lerp(bottom, mid, t / 0.5) if t < 0.5 else lerp(mid, top, (t - 0.5) / 0.5)
            bg.putpixel((x, y), c + (255,))
    big = core.resize((96, 96), Image.NEAREST)
    glow = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    halo = big.copy()
    halo.putalpha(halo.getchannel("A").point(lambda a: a * 0.9))
    glow.paste(halo, (16, 16), halo)
    glow = glow.filter(ImageFilter.GaussianBlur(10))
    bg = Image.alpha_composite(bg, glow)
    bg.alpha_composite(big, (16, 16))
    bg.convert("RGB").save(OUT)
    print(f"{OUT} {N}x{N}")


if __name__ == "__main__":
    main()
