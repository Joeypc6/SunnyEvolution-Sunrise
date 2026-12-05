#!/usr/bin/env python3
"""Spec data check for sections 01 (materials and ores), 02 (tiers), 03 (energy vault), 04 (energy nodes) and
05 (fusion crafting): the generated data/ (and assets/) against the numbers in the spec and recipes.md.
Prints one PASS/FAIL line per spec item and a summary; exit code 1 when anything failed.
    python tools/spec_data_check_a.py [--spec <spec folder>]
"""
import json
import os
import re
import sys
from collections import Counter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPEC = r"Z:\AE2 Converter\sunny-evolution\spec"
if "--spec" in sys.argv:
    SPEC = sys.argv[sys.argv.index("--spec") + 1]
NS = "sunnyevolution"
DATA = os.path.join(ROOT, "data")
P = F = 0


def ok(test, what):
    global P
    P += 1
    print(f"PASS {test} {what}")


def bad(test, what, why):
    global F
    F += 1
    print(f"FAIL {test} {what} ({why})")


def check(test, what, cond, why=""):
    (ok if cond else lambda t, w: bad(t, w, why))(test, what)


def load(*parts):
    p = os.path.join(DATA, *parts)
    try:
        with open(p, encoding="utf-8") as f:
            return json.load(f)
    except FileNotFoundError:
        return None


def block(name):
    return load(NS, "sunrise", "block", name + ".json") or {}


def item(name):
    return load(NS, "sunrise", "item", name + ".json") or {}


def tag(kind, ns, path):
    """The values of a tag, with nested #tags expanded (only the ones we ship)."""
    j = load(ns, "tags", kind, *path.split("/")) if False else load(ns, "tags", kind, *(path + ".json").split("/"))
    if j is None:
        return None
    out = []
    for v in j.get("values", []):
        v = v["id"] if isinstance(v, dict) else v
        if v.startswith("#"):
            ns2, p2 = v[1:].split(":", 1)
            out += tag(kind, ns2, p2) or [v]
        else:
            out.append(v)
    return out


def props(name):
    return block(name).get("properties", {})


# ---- 01 / 02 / 03 / 04 / 05: blocks -------------------------------------------------------------------------------

ORES = ["solarium_ore", "deepslate_solarium_ore", "nether_solarium_ore", "end_solarium_ore"]
pick = tag("block", "minecraft", "mineable/pickaxe") or []
iron = tag("block", "minecraft", "needs_iron_tool") or []
diamond = tag("block", "minecraft", "needs_diamond_tool") or []
wither = tag("block", "minecraft", "wither_immune") or []
dragon = tag("block", "minecraft", "dragon_immune") or []


def hardness(test, name, h, r, tool, pickaxe):
    p = props(name)
    check(test, f"{name}: hardness {h} / resistance {r}", p.get("hardness") == h and p.get("explosion_resistance") == r,
          f"hardness {p.get('hardness')} resistance {p.get('explosion_resistance')}")
    check(test, f"{name}: correct tool required = {tool}", bool(p.get("requires_tool")) == tool, f"requires_tool {p.get('requires_tool')}")
    if pickaxe is not None:
        check(test, f"{name}: in #minecraft:mineable/pickaxe = {pickaxe}", (f"{NS}:{name}" in pick) == pickaxe, "tag mismatch")


for o in ORES:
    hardness("SPEC-01-ORE", o, 3.0, 3.0, True, True)
    check("SPEC-01-ORE", f"{o}: iron level (in #minecraft:needs_iron_tool, as diamond ore)", f"{NS}:{o}" in iron, "not in needs_iron_tool")
for b in ["solarium_block", "radiant_solarium_block"]:
    hardness("SPEC-01-BLK", b, 30.0, 600.0, True, True)
    check("SPEC-01-BLK", f"{b}: wither immune (#minecraft:wither_immune)", f"{NS}:{b}" in wither, "missing")
    check("SPEC-01-BLK", f"{b}: dragon immune (#minecraft:dragon_immune)", f"{NS}:{b}" in dragon, "missing")
hardness("SPEC-01-OBS", "charged_obsidian", 100.0, 2400.0, True, True)
check("SPEC-01-OBS", "charged_obsidian: wither immune", f"{NS}:charged_obsidian" in wither, "missing")
check("SPEC-01-OBS", "charged_obsidian: dragon immune", f"{NS}:charged_obsidian" in dragon, "missing")
for b in ["energy_vault", "vault_stabilizer", "vault_pylon"]:
    hardness("SPEC-03-BLK", b, 20.0, 600.0, True, None)
hardness("SPEC-03-BLK", "formed_block", 5.0, 12.0, False, None)
check("SPEC-03-BLK", "formed_block is never obtainable (no item)", block("formed_block").get("item") is False
      and not os.path.exists(os.path.join(DATA, NS, "sunrise", "item", "formed_block.json")), "has an item")
for tier, (h, r) in {"solarium": (3.0, 8.0), "corona": (5.0, 16.0), "radiant": (8.0, 32.0)}.items():
    for kind in ["relay", "io", "wireless"]:
        hardness("SPEC-04-BLK", f"{tier}_{kind}_node", h, r, False, None)
hardness("SPEC-05-BLK", "fusion_core", 20.0, 600.0, True, None)
for t in ["solarium", "corona", "radiant", "eclipse"]:
    hardness("SPEC-05-BLK", f"{t}_fusion_injector", 20.0, 600.0, True, None)
    sp = block(f"{t}_fusion_injector").get("state_properties", {}).get("facing", {}).get("values", [])
    check("SPEC-05-BLK", f"{t}_fusion_injector is directional (6 ways)", sorted(sp) == sorted(["down", "up", "north", "south", "west", "east"]), str(sp))

# Storage-block tags the vault shell matches on (03).
for path, want in {"storage_blocks/solarium": f"{NS}:solarium_block", "storage_blocks/radiant_solarium": f"{NS}:radiant_solarium_block",
                   "storage_blocks/redstone": "minecraft:redstone_block"}.items():
    vals = tag("block", "c", path) or []
    check("SPEC-03-TAG", f"#c:{path} holds {want}", want in vals, str(vals))
glass = tag("block", "c", "glass_blocks") or []
check("SPEC-03-TAG", "#c:glass_blocks holds glass and the 16 stained glasses", "minecraft:glass" in glass
      and sum(1 for g in glass if g.endswith("_stained_glass")) == 16, f"{len(glass)} entries")

# ---- 01: ore drops (loot) ------------------------------------------------------------------------------------------

for o in ORES:
    lt = load(NS, "loot_table", "blocks", o + ".json")
    s = json.dumps(lt or {})
    silk = '"name": "sunnyevolution:%s"' % o in s and "can_silk_touch" in s
    dust = re.search(r'set_count", "count": \{"type": "minecraft:uniform", "min": 2\.0, "max": 4\.0\}', s)
    bonus = "uniform_bonus_count" in s and '"bonusMultiplier": 1' in s and "minecraft:fortune" in s
    check("SPEC-01-DROP", f"{o}: Silk Touch drops the ore", silk, s[:200])
    check("SPEC-01-DROP", f"{o}: 2..4 solarium_dust + Fortune uniform bonus x1 + explosion decay",
          bool(dust) and bonus and "explosion_decay" in s and f"{NS}:solarium_dust" in s, s[:300])

# ---- 01: world generation ------------------------------------------------------------------------------------------

GEN = {  # placed feature: (blob size, placement, Y min, Y max, biome tag, targets)
    "solarium_ore": (8, ("rarity_filter", 10), -64, -48, "#minecraft:is_overworld",
                     {"minecraft:stone_ore_replaceables": f"{NS}:solarium_ore", "minecraft:deepslate_ore_replaceables": f"{NS}:deepslate_solarium_ore"}),
    "nether_solarium_ore": (32, ("rarity_filter", 30), 4, 16, "#minecraft:is_nether",
                            {"minecraft:base_stone_nether": f"{NS}:nether_solarium_ore"}),
    "end_solarium_ore": (8, ("count", 3), 0, 70, "#minecraft:is_end", {"minecraft:end_stone": f"{NS}:end_solarium_ore"}),
}
for name, (size, (ptype, pval), y0, y1, biomes, targets) in GEN.items():
    feat = load(NS, "worldgen", "feature", name + ".json") or {}
    placed = load(NS, "worldgen", "placed_feature", name + ".json") or {}
    mod = load(NS, "neoforge", "biome_modifier", name + ".json") or {}
    check("SPEC-01-GEN", f"{name}: blob size {size}", feat.get("type") == "minecraft:ore" and feat.get("size") == size, f"{feat.get('type')} {feat.get('size')}")
    check("SPEC-01-GEN", f"{name}: no discard on air exposure", feat.get("discard_chance_on_air_exposure", 0) == 0, str(feat.get("discard_chance_on_air_exposure")))
    got = {}
    for t in feat.get("targets", []):
        tg = t.get("target", {})
        got[tg.get("tag") or tg.get("block")] = t.get("state") if isinstance(t.get("state"), str) else t.get("state", {}).get("Name")
    check("SPEC-01-GEN", f"{name}: replaces {sorted(targets)}", got == targets, str(got))
    pl = {p.get("type", "").split(":")[-1]: p for p in placed.get("placement", [])}
    key = "chance" if ptype == "rarity_filter" else "count"
    check("SPEC-01-GEN", f"{name}: {ptype} {pval}", pl.get(ptype, {}).get(key) == pval, str(pl.get(ptype)))
    check("SPEC-01-GEN", f"{name}: random x/z in the chunk (in_square)", "in_square" in pl, str(list(pl)))
    h = pl.get("height_range", {}).get("height", {})
    check("SPEC-01-GEN", f"{name}: uniform Y {y0}..{y1}", h.get("type") == "minecraft:uniform"
          and h.get("min_inclusive", {}).get("absolute") == y0 and h.get("max_inclusive", {}).get("absolute") == y1, json.dumps(h))
    check("SPEC-01-GEN", f"{name}: added to {biomes} (underground ores)", mod.get("biomes") == biomes
          and mod.get("features") in (f"{NS}:{name}", [f"{NS}:{name}"]) and mod.get("step") == "underground_ores", json.dumps(mod)[:200])
end_feat = json.dumps(load(NS, "worldgen", "feature", "end_solarium_ore.json") or {})
check("SPEC-01-GEN", "end_solarium_ore: also replaces the end base stone tag (spec: \"end stone (and end base stone tag)\")",
      "base_stone_end" in end_feat or "end_stone" in end_feat and "tag_match" in end_feat,
      "only a block_match on minecraft:end_stone (no tag); vanilla has no end base stone tag, so this is equivalent in vanilla")

# ---- 01 / 02: items -------------------------------------------------------------------------------------------------

MATS = ["solarium_dust", "solarium_ingot", "solarium_nugget", "radiant_solarium_dust", "radiant_solarium_ingot",
        "radiant_solarium_nugget", "drake_heart", "eclipse_shard", "large_eclipse_fragment", "medium_eclipse_fragment",
        "small_eclipse_fragment", "solarium_core", "corona_core", "radiant_core", "eclipse_core", "corona_energy_cell",
        "radiant_energy_cell", "eclipse_energy_cell"]
for m in MATS:
    j = item(m)
    check("SPEC-01-ITEM", f"{m}: exists, stacks to 64", bool(j) and j.get("max_stack_size", 64) == 64, str(j)[:120])
for b in ["solarium_block", "radiant_solarium_block", "charged_obsidian"] + ORES:
    j = item(b) or {}
    check("SPEC-01-ITEM", f"{b} item stacks to 64", j.get("max_stack_size", 64) == 64, str(j)[:120])

TIERS = {"corona": (15, "uncommon"), "radiant": (25, "rare"), "eclipse": (35, "epic")}
TOOLS = ["pickaxe", "shovel", "axe", "hoe", "sword", "bow", "staff", "chestpiece", "capacitor"]
for t, (ench, rarity) in TIERS.items():
    for tool in TOOLS:
        name = f"{t}_{tool}"
        j = item(name)
        if not j:
            if not (t == "corona" and tool == "staff"):
                bad("SPEC-02-TIER", f"{name} exists", "no item file")
            continue
        comps = j.get("components", {})
        if tool != "capacitor":
            e = comps.get("minecraft:enchantable", {}).get("value")
            check("SPEC-02-ENCH", f"{name}: enchantability {ench}", e == ench, f"enchantable {e}")
        check("SPEC-02-TIER", f"{name}: rarity {rarity}, stack 1", j.get("rarity") == rarity and j.get("max_stack_size") == 1,
              f"{j.get('rarity')} {j.get('max_stack_size')}")
        check("SPEC-02-TIER", f"{name}: fire resistant", "is_fire" in json.dumps(comps.get("minecraft:damage_resistant", {})), str(comps)[:150])
        check("SPEC-02-TIER", f"{name}: no durability", "minecraft:max_damage" not in comps, "has max_damage")
ench_tags = os.listdir(os.path.join(DATA, "minecraft", "tags", "item", "enchantable"))
for t in ["mining", "weapon", "bow", "durability"]:
    vals = tag("item", "minecraft", f"enchantable/{t}") or []
    check("SPEC-02-ENCH", f"#minecraft:enchantable/{t} lists our tools", any(v.startswith(NS + ":") for v in vals), str(vals)[:150])

# Mining-level tags (02): exist and are empty by default.
for t in ["corona", "radiant", "eclipse"]:
    vals = tag("block", NS, f"needs_{t}_tool")
    check("SPEC-02-MINE", f"#{NS}:needs_{t}_tool exists and is empty by default", vals == [], str(vals))

# ---- Recipes (recipes.md) for items of sections 01..05 ----------------------------------------------------------

MINE = set(MATS) | {"solarium_block", "radiant_solarium_block", "charged_obsidian", "energy_vault", "vault_stabilizer",
                    "vault_pylon", "fusion_core", "node_linker"} \
    | {f"{t}_{k}_node" for t in ["solarium", "corona", "radiant"] for k in ["relay", "io", "wireless"]} \
    | {f"{t}_fusion_injector" for t in ["solarium", "corona", "radiant", "eclipse"]}
NAMED = {"solarium ingot": "#c:ingots/solarium", "radiant solarium ingot": "#c:ingots/radiant_solarium",
         "solarium nugget": "#c:nuggets/solarium", "radiant solarium nugget": "#c:nuggets/radiant_solarium",
         "solarium block": "#c:storage_blocks/solarium", "radiant solarium block": "#c:storage_blocks/radiant_solarium",
         "solarium dust": "#c:dusts/solarium", "radiant solarium dust": "#c:dusts/radiant_solarium",
         "any solarium ore": "#c:ores/solarium"}


def norm(s):
    s = s.strip().strip(".")
    m = re.fullmatch(r"`([^`]+)`", s)
    if m:
        return m.group(1)
    m = re.fullmatch(r"tag (#\S+)", s)
    if m:
        return m.group(1)
    if s in NAMED:
        return NAMED[s]
    return "minecraft:" + s.replace(" ", "_")


def ing_json(v):
    if isinstance(v, str):
        return v
    if isinstance(v, list):
        return "|".join(sorted(ing_json(x) for x in v))
    if isinstance(v, dict):
        if "tag" in v:
            return "#" + v["tag"]
        if "item" in v:
            return v["item"]
        if "ingredient" in v:
            return ing_json(v["ingredient"])
    return json.dumps(v)


def multiset(text):
    out = []
    for part in re.split(r",\s*(?![^()]*\))", re.sub(r"\(\d+ total\)", "", text)):
        part = part.strip()
        if not part:
            continue
        m = re.match(r"(\d+)x (.*)", part)
        n, what = (int(m.group(1)), m.group(2)) if m else (1, part)
        out += [norm(what)] * n
    return Counter(out)


def result_of(cell):
    m = re.match(r"(?:(\d+)x )?(.*)", cell.strip())
    rid = norm(m.group(2)).split(" ")[0]
    return rid, int(m.group(1) or 1)


all_recipes = []
for dp, _, files in os.walk(os.path.join(DATA, NS, "recipe")):
    for fn in files:
        with open(os.path.join(dp, fn), encoding="utf-8") as f:
            all_recipes.append((fn, json.load(f)))


def find(rid, rtype):
    return [(fn, r) for fn, r in all_recipes if r.get("result", {}).get("id") == rid and r.get("type") == rtype]


def trim(rows):
    rows = [r.replace(".", " ").replace(" ", " ") for r in rows]
    w = max(len(r) for r in rows)
    rows = [r.ljust(w) for r in rows]
    while rows and not rows[0].strip():
        rows.pop(0)
    while rows and not rows[-1].strip():
        rows.pop()
    cols = [i for i in range(w) if any(r[i] != " " for r in rows)]
    return [r[min(cols):max(cols) + 1] for r in rows] if cols else rows


with open(os.path.join(SPEC, "recipes.md"), encoding="utf-8") as f:
    md = f.read().splitlines()
section = ""
for line in md:
    if line.startswith("####"):
        section = line.lower()
        continue
    if not line.startswith("| `") and not re.match(r"\| \d+x `", line):
        continue
    cells = [c.strip() for c in line.strip().strip("|").split("|")]
    rid, count = result_of(cells[0])
    if rid.split(":")[-1] not in MINE or not rid.startswith(NS):
        continue
    short = rid.split(":")[-1]
    if "fusion" in section:
        cat_n, cat = result_of(cells[1])[1], cells[1]
        m = re.match(r"(?:(\d+)x )?(.*)", cat)
        cat_id, cat_n = norm(m.group(2)), int(m.group(1) or 1)
        want = multiset(cells[2])
        tier = cells[3].lower()
        energy = int(cells[4].replace(",", ""))
        cands = find(rid, f"{NS}:fusion_crafting")
        good = False
        why = f"{len(cands)} fusion recipes for {rid}"
        for fn, r in cands:
            c = r.get("catalyst", {})
            got = Counter(ing_json(i) for i in r.get("ingredients", []))
            fields = (ing_json(c), c.get("count", 1), got, r.get("tier"), r.get("energy"), r.get("result", {}).get("count", 1))
            if fields == (cat_id, cat_n, want, tier, energy, count):
                good = True
                break
            why = f"{fn}: catalyst {fields[0]} x{fields[1]}, {dict(fields[2])}, {fields[3]}, {fields[4]} E, x{fields[5]}"
        check("SPEC-REC-FUS", f"fusion {count}x {short} <- {cat_n}x {cat_id.split(':')[-1]} + {sum(want.values())} ingredients, {tier}, {energy} E", good, why[:300])
    elif "shaped" in section:
        grid = [g.strip().strip("`") for g in cells[1].split("/")]
        key = {}
        for kv in re.split(r";\s*", cells[2]):
            m = re.match(r"(\w) = (.*)", kv.strip())
            if m:
                key[m.group(1)] = norm(m.group(2))
        want_rows = trim([g.strip() for g in grid])
        good = False
        why = "no shaped recipe"
        for fn, r in find(rid, "minecraft:crafting_shaped"):
            rk = {k: ing_json(v) for k, v in r.get("key", {}).items()}
            got_rows = trim(r.get("pattern", []))
            sub = lambda rows, k: ["".join(k.get(ch, ch) if ch != " " else "." for ch in row) for row in rows]
            a = [[key.get(ch, "?") if ch != " " else "." for ch in row] for row in want_rows]
            b = [[rk.get(ch, "?") if ch != " " else "." for ch in row] for row in got_rows]
            if r.get("result", {}).get("count", 1) == count and (a == b or a == [row[::-1] for row in b]):
                good = True
                break
            why = f"{fn}: {got_rows} {rk} x{r.get('result', {}).get('count', 1)}"
        check("SPEC-REC-SHP", f"shaped {count}x {short}", good, why[:300])
    else:  # Other: smelting / shapeless
        typ = cells[1].lower()
        if typ == "smelting":
            m = re.match(r"(.*), (\d+) ticks, ([\d.]+) xp", cells[2])
            src, ticks, xp = norm(m.group(1)), int(m.group(2)), float(m.group(3))
            good = any(ing_json(r.get("ingredient")) == src and r.get("cookingtime") == ticks and float(r.get("experience", 0)) == xp
                       for _, r in find(rid, "minecraft:smelting"))
            check("SPEC-REC-SML", f"smelting {short} <- {src} ({ticks} ticks, {xp} xp)", good,
                  str([(r.get("ingredient"), r.get("cookingtime"), r.get("experience")) for _, r in find(rid, "minecraft:smelting")]))
            blast = find(rid, "minecraft:blasting")
            check("SPEC-REC-SML", f"no blast-furnace recipe for {short}", not blast, str(blast)[:100])
        elif typ == "shapeless":
            want = Counter(norm(x) for x in cells[2].split(" + "))
            good = any(Counter(ing_json(i) for i in r.get("ingredients", [])) == want and r.get("result", {}).get("count", 1) == count
                       for _, r in find(rid, "minecraft:crafting_shapeless"))
            check("SPEC-REC-SHL", f"shapeless {count}x {short} <- {dict(want)}", good,
                  str([(r.get("ingredients"), r.get("result")) for _, r in find(rid, "minecraft:crafting_shapeless")])[:300])

# ---- 03: vault capacity / fusion and vault config defaults (the default config text in src/game/mod.rs) ------------

with open(os.path.join(ROOT, "src", "game", "mod.rs"), encoding="utf-8") as f:
    src = f.read()
cfg = {}
for m in re.finditer(r"^(\w+) = (.*)$", src, re.M):
    cfg.setdefault(m.group(1), m.group(2).strip())
check("SPEC-03-CFG", "vaultCapacity default = 8 entries (45.5M .. 2.14T, -1)",
      cfg.get("vaultCapacity") == "[45500000, 273000000, 1640000000, 9880000000, 59300000000, 356000000000, 2140000000000, -1]",
      cfg.get("vaultCapacity"))
for k, v in {"fusionRange": "16", "fusionMinDistance": "2", "fusionChargeTicks": "[300, 220, 140, 60]",
             "fusionCraftTicks": "[300, 220, 140, 60]", "harvestSpeed": "[10, 15, 25, 50]",
             "baseDamage": "[1.125, 1.25, 1.75, 2.5]", "swingSpeed": "[1.125, 1.25, 1.5, 2.0]", "enchantability": "[12, 15, 25, 35]"}.items():
    check("SPEC-CFG", f"default {k} = {v}", cfg.get(k) == v, cfg.get(k))

# ---- Assets: textures the visuals of 01/03/04 name --------------------------------------------------------------

TEX = os.path.join(ROOT, "assets", NS, "textures")
for rel in ["block/solarium_ore_overlay.png", "block/energy_core/energy_vault_base.png", "block/energy_core/energy_vault_overlay.png",
            "block/energy_core/stabilizer_sphere.png", "block/energy_core/stabilizer_beam.png", "block/energy_core/stabilizer_large.png",
            "block/pylon_sphere_texture.png", "particle/energy_beam_basic.png", "particle/energy_beam_wyvern.png",
            "particle/energy_beam_draconic.png", "particle/energy_beam_highlight.png"]:
    hit = os.path.exists(os.path.join(TEX, *rel.split("/")))
    if not hit:  # the asset map may rename a file: accept the same base name anywhere under textures/
        base = os.path.basename(rel)
        hit = any(base in fs for _, _, fs in os.walk(TEX))
    check("SPEC-14-TEX", f"texture {rel} present", hit, "missing")
anim = os.path.join(TEX, "block", "solarium_ore_overlay.png.mcmeta")
check("SPEC-01-TEX", "solarium_ore_overlay is animated (.mcmeta)", os.path.exists(anim)
      or any(f.endswith("overlay.png.mcmeta") for _, _, fs in os.walk(TEX) for f in fs), "no .mcmeta")

print(f"SUMMARY spec_data_check_a: {P} passed, {F} failed")
sys.exit(1 if F else 0)
