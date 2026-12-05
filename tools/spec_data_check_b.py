#!/usr/bin/env python3
"""Parity audit B: the generated data (data/, assets/) against the spec numbers for sections 06, 07, 08, 10, 11.

Checks block properties (hardness, resistance, correct tool, occlusion, facing), item stack sizes and other item
facts, and every shaped / shapeless / fusion recipe of recipes.md in the groups general, machines, modules and tools
(reactor parts included), plus the 13 key defaults are not data and are not checked here.
Prints PASS|FAIL <id> <what> per check and a summary; exit code 1 when anything fails.

    python tools/spec_data_check_b.py [--spec "Z:/AE2 Converter/sunny-evolution/spec"]
"""
import argparse
import collections
import glob
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "data", "sunnyevolution")
NS = "sunnyevolution:"
results = {"PASS": 0, "FAIL": 0}


def report(ok, tid, what, why=""):
    k = "PASS" if ok else "FAIL"
    results[k] += 1
    print(f"{k} {tid} {what}" + ("" if ok else f" ({why})"))


def load(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


# ---- Blocks ----------------------------------------------------------------------------------------------------------
MACHINE = (3.0, 8.0)
HARDENED = (20.0, 600.0)
# id: (hardness, resistance, requires_tool, full cube (occludes) or None = not checked, horizontal facing)
BLOCKS = {
    # 06
    "combustion_generator": (3.0, 8.0, True, False, True),
    "mob_grinder": (20.0, 600.0, None, None, True),
    # 08
    "stellar_reactor_core": (20.0, 600.0, None, None, False),
    "reactor_stabilizer": (5.0, 6000.0, None, None, False),
    "reactor_field_injector": (5.0, 6000.0, None, None, False),
    # 10
    "portal_receptacle": (3.0, 8.0, True, True, False),
    "displacer_pedestal": (3.0, 8.0, True, False, False),
    "displacement_inhibitor": (3.0, 8.0, True, None, False),
    "displacer_portal": (-1.0, None, None, None, False),
    # 11 machine blocks
    "steady_spawner": MACHINE + (True, False, False),
    "entity_sensor": MACHINE + (True, False, False),
    "advanced_entity_sensor": MACHINE + (True, False, False),
    "particle_emitter": MACHINE + (True, None, False),
    "charging_station": MACHINE + (True, False, False),
    "creative_energy_source": MACHINE + (True, None, False),
    # 11 hardened blocks
    "solarium_chest": HARDENED + (True, False, True),
    "enchant_extractor": HARDENED + (True, False, False),
    "sky_controller": HARDENED + (True, False, False),
    "energy_flow_gate": HARDENED + (True, False, False),
    "fluid_flow_gate": HARDENED + (True, False, False),
    # 11 stone-like
    "rain_sensor": (1.5, 6.0, True, False, False),
    "signal_dial": (1.5, 6.0, True, False, False),
}


def check_blocks():
    for b, (h, r, tool, full, facing) in BLOCKS.items():
        tid = f"D-B-BLK-{b}"
        p = os.path.join(DATA, "sunrise", "block", b + ".json")
        if not os.path.exists(p):
            report(False, tid, f"{b} block data exists", "missing " + p)
            continue
        d = load(p)
        pr = d.get("properties", {})
        got_h = pr.get("hardness")
        report(got_h == h, tid, f"{b} hardness {h}", f"got {got_h}")
        if r is not None:
            got_r = pr.get("explosion_resistance")
            report(got_r == r, tid, f"{b} resistance {r}", f"got {got_r}")
        if tool is not None:
            report(pr.get("requires_tool") is tool, tid, f"{b} needs the correct tool for drops", f"requires_tool {pr.get('requires_tool')}")
        if full is not None:
            occ = pr.get("occludes", True)
            report(occ is full, tid, f"{b} {'culls' if full else 'does not cull'} neighbour faces", f"occludes {occ}")
        if facing:
            vals = d.get("state_properties", {}).get("facing", {}).get("values")
            report(sorted(vals or []) == ["east", "north", "south", "west"], tid, f"{b} horizontal facing", f"facing {vals}")


# ---- Items -----------------------------------------------------------------------------------------------------------
TIERED = ["corona", "radiant", "eclipse"]
STACK1 = (["displacer", "advanced_displacer", "item_magnet", "advanced_item_magnet", "paired_displacer",
           "player_displacer", "paired_displacer_unbound", "player_displacer_unbound", "creative_capacitor"]
          + [f"{t}_{k}" for t in TIERED for k in ["axe", "bow", "capacitor", "chestpiece", "hoe", "pickaxe", "shovel", "sword"]]
          + ["radiant_staff", "eclipse_staff"])


def item_data(i):
    p = os.path.join(DATA, "sunrise", "item", i + ".json")
    return load(p) if os.path.exists(p) else None


def check_items():
    for i in STACK1:
        d = item_data(i)
        if d is None:
            if os.path.exists(os.path.join(ROOT, "assets", "sunnyevolution", "items", i + ".json")):
                report(False, f"D-B-ITM-{i}", f"{i} stack 1", "no item data")
            continue
        report(d.get("max_stack_size") == 1, f"D-B-ITM-{i}", f"{i} stacks to 1", f"max_stack_size {d.get('max_stack_size')}")
    d = item_data("displacer") or {}
    c = d.get("components", {})
    report(c.get("minecraft:max_damage") == 31, "D-B-ITM-displacer", "displacer has 31 uses", f"max_damage {c.get('minecraft:max_damage')}")
    rep = json.dumps(c.get("minecraft:repairable", {}))
    report("solarium_ingot" in rep, "D-B-ITM-displacer", "displacer repairs with solarium ingot", rep)
    report("is_fire" in json.dumps(c.get("minecraft:damage_resistant", {})), "D-B-ITM-displacer", "displacer is fire resistant", json.dumps(c)[:120])
    d = item_data("advanced_displacer") or {}
    c = d.get("components", {})
    report("minecraft:max_damage" not in c, "D-B-ITM-advanced_displacer", "advanced displacer has no durability", json.dumps(c)[:120])
    d = item_data("bottled_soul") or {}
    report(d.get("max_stack_size", 64) == 64, "D-B-ITM-bottled_soul", "bottled soul stacks to 64", f"max_stack_size {d.get('max_stack_size')}")
    d = item_data("solarium_chest") or {}
    report(d.get("rarity") == "rare" or d.get("components", {}).get("minecraft:rarity") == "rare", "D-B-ITM-solarium_chest", "solarium chest item rarity rare", f"rarity {d.get('rarity')}")
    for t in TIERED:
        d = item_data(f"{t}_chestpiece") or {}
        mods = d.get("components", {}).get("minecraft:attribute_modifiers")
        if mods is None:
            # No own attribute modifiers: the diamond chestplate template's 8 armour / 2 toughness apply.
            ok, why = d.get("template") == "minecraft:diamond_chestplate", f"template {d.get('template')}"
        else:
            a = json.dumps(mods)
            ok = bool(re.search(r'"armor"[^}]*"amount": *8', a) and re.search(r'"armor_toughness"[^}]*"amount": *2', a))
            why = a[:200]
        report(ok, f"D-B-ITM-{t}_chestpiece", f"{t} chestpiece: 8 armour, 2 toughness (diamond chestplate)", why)


# ---- Recipes ---------------------------------------------------------------------------------------------------------
NAMED = {
    "solarium ingot": "#c:ingots/solarium", "radiant solarium ingot": "#c:ingots/radiant_solarium",
    "solarium nugget": "#c:nuggets/solarium", "radiant solarium nugget": "#c:nuggets/radiant_solarium",
    "solarium block": "#c:storage_blocks/solarium", "radiant solarium block": "#c:storage_blocks/radiant_solarium",
    "solarium dust": "#c:dusts/solarium", "radiant solarium dust": "#c:dusts/radiant_solarium",
}


def norm_spec(t):
    t = t.strip().strip("`").strip()
    if t in NAMED:
        return NAMED[t]
    if t.startswith("tag #"):
        return t[4:].strip()
    m = re.match(r"(splash_potion|splash potion|potion)\s*\(([^)]*)\)", t)
    if m:
        item = "minecraft:splash_potion" if m.group(1).startswith("splash") else "minecraft:potion"
        return f"potion:{item}:minecraft:" + m.group(2).strip().replace(" ", "_")
    if ":" in t:
        return t
    return "minecraft:" + t


def norm_data(v):
    """A data ingredient as a sorted tuple of alternatives (strings)."""
    if isinstance(v, list):
        return tuple(sorted(x for e in v for x in norm_data(e)))
    if isinstance(v, dict):
        if "components" in v:
            pot = v["components"].get("minecraft:potion_contents", {})
            pot = pot.get("potion") if isinstance(pot, dict) else pot
            return (f"potion:{v.get('items')}:{pot}",)
        if "ingredient" in v:
            return norm_data(v["ingredient"])
        if "item" in v:
            return (v["item"],)
        if "tag" in v:
            return ("#" + v["tag"],)
        if "items" in v:
            return norm_data(v["items"])
        return (json.dumps(v, sort_keys=True),)
    return (v,)


def ing_match(spec, data):
    return data == (spec,)


def trim(grid):
    rows = [list(r) for r in grid]
    while rows and all(c in " ." for c in rows[0]):
        rows.pop(0)
    while rows and all(c in " ." for c in rows[-1]):
        rows.pop()
    if not rows:
        return rows
    w = max(len(r) for r in rows)
    rows = [r + [" "] * (w - len(r)) for r in rows]
    cols = [i for i in range(w) if any(r[i] not in " ." for r in rows)]
    lo, hi = cols[0], cols[-1]
    return [[(" " if c == "." else c) for c in r[lo:hi + 1]] for r in rows]


def parse_result(cell):
    m = re.match(r"\s*(?:(\d+)x\s+)?`?([a-z0-9_:]+)`?", cell)
    count = int(m.group(1) or 1)
    rid = m.group(2)
    if ":" not in rid:
        rid = "minecraft:" + rid
    return rid, count


def parse_multiset(text):
    """'4x tag #c:gems/diamond, 2x `sunnyevolution:corona_core`, radiant solarium block (7 total)'."""
    text = re.sub(r"\(\d+ total\)", "", text)
    out = collections.Counter()
    for part in [p.strip() for p in re.split(r",|\+", text) if p.strip()]:
        m = re.match(r"(\d+)x\s+(.*)", part)
        n, what = (int(m.group(1)), m.group(2)) if m else (1, part)
        out[norm_spec(what)] += n
    return out


def spec_recipes(spec_dir):
    text = open(os.path.join(spec_dir, "recipes.md"), encoding="utf-8").read()
    section = None
    rows = []
    for line in text.splitlines():
        h = re.match(r"#### (.*)", line)
        if h:
            section = h.group(1)
            continue
        if not line.startswith("| ") or line.startswith("| Result") or line.startswith("|---"):
            continue
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        rows.append((section, cells))
    return rows


MINE = re.compile(r"\((general|machines|modules|tools)\)")
# Results of other audit sections (03 vault, 04 nodes, 05 fusion) listed under "machines".
NOT_MINE = re.compile(r"(relay_node|io_node|wireless_node|fusion_injector|fusion_core|energy_vault|vault_)")


def data_recipes():
    by_result = collections.defaultdict(list)
    for p in glob.glob(os.path.join(DATA, "recipe", "**", "*.json"), recursive=True):
        d = load(p)
        r = d.get("result", {})
        rid = r.get("id") or r.get("item")
        if rid:
            by_result[rid].append((p, d))
    return by_result


def check_shaped(rid, count, grid, key, cands):
    spec_key = {}
    for part in key.split(";"):
        m = re.match(r"\s*([a-z])\s*=\s*(.*)", part)
        if m:
            spec_key[m.group(1)] = norm_spec(m.group(2))
    want = trim([r.strip() for r in grid.strip("`").split("/")])
    errs = []
    for p, d in cands:
        if d.get("type") != "minecraft:crafting_shaped":
            continue
        got = trim(d.get("pattern", []))
        dk = {k: norm_data(v) for k, v in d.get("key", {}).items()}
        n = d.get("result", {}).get("count", 1)
        if len(got) != len(want) or any(len(a) != len(b) for a, b in zip(got, want)):
            errs.append(f"{os.path.basename(p)}: shape {d.get('pattern')}")
            continue

        def same(g):
            for r1, r2 in zip(g, want):
                for a, b in zip(r1, r2):
                    if (a == " ") != (b == " "):
                        return False
                    if b != " " and not ing_match(spec_key.get(b, "?" + b), dk.get(a, ())):
                        return False
            return True

        mirrored = [list(reversed(r)) for r in got]
        if (same(got) or same(mirrored)) and n == count:
            return True, ""
        errs.append(f"{os.path.basename(p)}: pattern {d.get('pattern')} key {dk} count {n}")
    return False, "; ".join(errs) or "no shaped recipe"


def check_shapeless(rid, count, inputs, cands):
    want = parse_multiset(inputs)
    errs = []
    for p, d in cands:
        if d.get("type") != "minecraft:crafting_shapeless":
            continue
        got = collections.Counter()
        for e in d.get("ingredients", []):
            got[norm_data(e)[0] if len(norm_data(e)) == 1 else norm_data(e)] += 1
        n = d.get("result", {}).get("count", 1)
        if got == want and n == count:
            return True, ""
        errs.append(f"{os.path.basename(p)}: {dict(got)} x{n}")
    return False, "; ".join(errs) or "no shapeless recipe"


def check_fusion(rid, count, catalyst, injectors, tier, energy, cands):
    cat_name, cat_n = catalyst, 1
    m = re.match(r"(\d+)x\s+(.*)", catalyst)
    if m:
        cat_n, cat_name = int(m.group(1)), m.group(2)
    want_cat = norm_spec(cat_name)
    want = parse_multiset(injectors)
    want_e = int(energy.replace(",", ""))
    errs = []
    for p, d in cands:
        if d.get("type") != NS + "fusion_crafting":
            continue
        c = d.get("catalyst", {})
        got_cat = norm_data(c.get("ingredient", c))
        got = collections.Counter(norm_data(e)[0] for e in d.get("ingredients", []))
        n = d.get("result", {}).get("count", 1)
        ok = (got_cat == (want_cat,) and c.get("count", 1) == cat_n and got == want and n == count
              and str(d.get("tier", "")).lower() == tier.lower() and int(d.get("energy", -1)) == want_e)
        if ok:
            return True, ""
        errs.append(f"{os.path.basename(p)}: cat {got_cat}x{c.get('count', 1)} inj {dict(got)} tier {d.get('tier')} E {d.get('energy')} x{n}")
    return False, "; ".join(errs) or "no fusion recipe"


def check_recipes(spec_dir):
    have = data_recipes()
    for section, cells in spec_recipes(spec_dir):
        if not section or not MINE.search(section):
            continue
        try:
            rid, count = parse_result(cells[0])
        except AttributeError:
            continue
        if NOT_MINE.search(rid):
            continue
        cands = have.get(rid, [])
        tid = f"D-B-RCP-{rid.split(':')[1]}"
        if section.startswith("Shaped"):
            ok, why = check_shaped(rid, count, cells[1], cells[2], cands)
            report(ok, tid, f"{rid} shaped {cells[1]} ({section})", why)
        elif section.startswith("Fusion"):
            ok, why = check_fusion(rid, count, cells[1], cells[2], cells[3], cells[4], cands)
            report(ok, tid, f"{rid} fusion from {cells[1]} ({section})", why)
        elif section.startswith("Other") and len(cells) >= 3 and cells[1] == "shapeless":
            ok, why = check_shapeless(rid, count, cells[2], cands)
            report(ok, tid, f"{rid} shapeless {cells[2]} ({section})", why)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--spec", default=r"Z:/AE2 Converter/sunny-evolution/spec")
    a = ap.parse_args()
    check_blocks()
    check_items()
    check_recipes(a.spec)
    print(f"SUMMARY spec_data_check_b: {results['PASS']} passed, {results['FAIL']} failed")
    sys.exit(1 if results["FAIL"] else 0)


if __name__ == "__main__":
    main()
