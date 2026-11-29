"""Our own icons for the item configuration screen's buttons (no art for these came with the copied assets):
8 x 8 move / copy / delete / expand / collapse / preset / global, and 16 x 16 bin and new group. White glyphs with a
1-px dark outline, drawn over the button's own fill. Written to assets/<ns>/textures/gui/sprites/config/ (the GUI atlas:
`sunnyevolution:config/<name>`).

    python tools/make_config_icons.py
"""
from pathlib import Path

from PIL import Image

OUT = Path(__file__).resolve().parent.parent / "assets" / "sunnyevolution" / "textures" / "gui" / "sprites" / "config"

W = (255, 255, 255, 255)
K = (24, 24, 30, 255)

ICONS = {
    # 8 x 8; '#' = glyph, everything else clear (the outline is added around the glyph).
    "move": [
        "...#....",
        "..###...",
        "...#....",
        ".#.#.#..",
        "#######.",
        ".#.#.#..",
        "...#....",
        "..###...",
    ],
    "copy": [
        "........",
        ".####...",
        ".#..#...",
        ".#.####.",
        ".###..#.",
        "...#..#.",
        "...####.",
        "........",
    ],
    "delete": [
        "........",
        ".#....#.",
        "..#..#..",
        "...##...",
        "...##...",
        "..#..#..",
        ".#....#.",
        "........",
    ],
    "expand": [
        "........",
        "...##...",
        "...##...",
        ".######.",
        ".######.",
        "...##...",
        "...##...",
        "........",
    ],
    "collapse": [
        "........",
        "........",
        "........",
        ".######.",
        ".######.",
        "........",
        "........",
        "........",
    ],
    "preset": [  # a bookmark
        "........",
        ".######.",
        ".######.",
        ".######.",
        ".######.",
        ".##..##.",
        ".#....#.",
        "........",
    ],
    "global": [  # a globe
        "..####..",
        ".#.##.#.",
        "#..##..#",
        "########",
        "#..##..#",
        ".#.##.#.",
        "..####..",
        "........",
    ],
    "bin": [  # 16 x 16
        "................",
        "......####......",
        "..############..",
        "..############..",
        "................",
        "...##########...",
        "...#.#.##.#.#...",
        "...#.#.##.#.#...",
        "...#.#.##.#.#...",
        "...#.#.##.#.#...",
        "...#.#.##.#.#...",
        "...#.#.##.#.#...",
        "...#.#.##.#.#...",
        "...##########...",
        "....########....",
        "................",
    ],
    "new_group": [  # 16 x 16: a window with a plus
        "................",
        ".##############.",
        ".##############.",
        ".#............#.",
        ".#............#.",
        ".#.....##.....#.",
        ".#.....##.....#.",
        ".#...######...#.",
        ".#...######...#.",
        ".#.....##.....#.",
        ".#.....##.....#.",
        ".#............#.",
        ".#............#.",
        ".##############.",
        "................",
        "................",
    ],
}


def draw(rows):
    h, w = len(rows), len(rows[0])
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    glyph = {(x, y) for y, r in enumerate(rows) for x, c in enumerate(r) if c == "#"}
    for x, y in glyph:
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                q = (x + dx, y + dy)
                if 0 <= q[0] < w and 0 <= q[1] < h and q not in glyph:
                    im.putpixel(q, K)
    for p in glyph:
        im.putpixel(p, W)
    return im


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for name, rows in ICONS.items():
        assert len({len(r) for r in rows}) == 1 and len(rows) == len(rows[0]), name
        draw(rows).save(OUT / f"{name}.png")
    print(f"{len(ICONS)} icons in {OUT}")


if __name__ == "__main__":
    main()
