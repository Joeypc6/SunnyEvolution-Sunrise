"""Copy the English field guide's scenes (<GameScene> ... </GameScene> blocks) into every translated page
(tools/static/ae2guide/_<lang>/...). Scenes hold no text to translate, so the translation keeps the English blocks
byte for byte. A translated page with the same number of scenes gets them replaced in order; otherwise the page is
reported as needing a fresh translation.

    python tools/sync_scenes.py
"""
from pathlib import Path

ROOT = Path(__file__).resolve().parent / "static" / "ae2guide"


def chunks(text):
    """Paragraph chunks (blank-line separated); a scene block is one chunk even with blank lines inside."""
    out, cur, in_scene = [], [], False
    for line in text.split("\n"):
        if line.lstrip().startswith("<GameScene"):
            if cur:
                out.append("\n".join(cur))
                cur = []
            in_scene = True
        cur.append(line)
        if in_scene:
            if "</GameScene>" in line:
                out.append("\n".join(cur))
                cur, in_scene = [], False
            continue
        if line.strip() == "" and cur:
            if len(cur) > 1:
                out.append("\n".join(cur[:-1]))
            cur = []
    if cur:
        out.append("\n".join(cur))
    return [c for c in out if c.strip()]


def is_scene(c):
    return c.lstrip().startswith("<GameScene")


def sync(en_text, tr_text):
    en, tr = chunks(en_text), chunks(tr_text)
    en_scenes = [c for c in en if is_scene(c)]
    tr_scenes = [c for c in tr if is_scene(c)]
    if not en_scenes and not tr_scenes:
        return tr_text
    if len(en_scenes) == len(tr_scenes):
        it = iter(en_scenes)
        new = [next(it) if is_scene(c) else c for c in tr]
    else:
        # Different scene counts: the page's text changed too, so it needs a fresh translation (placing scenes by
        # paragraph count misplaced them once, 2026-11-28).
        return None
    return "\n\n".join(new) + "\n"


def main():
    changed = 0
    for en in sorted(ROOT.rglob("*.md")):
        rel = en.relative_to(ROOT)
        if rel.parts[0].startswith("_"):
            continue
        for lang in sorted(p for p in ROOT.iterdir() if p.is_dir() and p.name.startswith("_")):
            tp = lang / rel
            if not tp.is_file():
                continue
            old = tp.read_text(encoding="utf-8")
            new = sync(en.read_text(encoding="utf-8"), old)
            if new is None:
                print(f"NEEDS TRANSLATION {lang.name}/{rel.as_posix()}: its scene count differs from the English page")
                continue
            if new != old:
                tp.write_text(new, encoding="utf-8", newline="\n")
                changed += 1
                print(f"synced {lang.name}/{rel.as_posix()}")
    print(f"{changed} translated pages updated")


if __name__ == "__main__":
    main()
