#!/usr/bin/env python3
"""Generates Sunny Evolution's data and assets from the behaviour spec (../spec) and the CC BY-NC-SA art
(../assets-from-de). Run from anywhere: `python tools/make_content.py`. It rewrites `assets/` and `data/`
(everything in them is generated; hand-written files live in `tools/static/`).

Only Milestone 1 content is emitted: recipes whose result or inputs are not M1 items are skipped and listed in
`tools/skipped-recipes.txt`.
"""
import json
import re
import shutil
import struct
import zlib
from pathlib import Path

MOD = Path(__file__).resolve().parent.parent
SPEC = MOD.parent / "spec"
ART = MOD.parent / "assets-from-de"
NS = "sunnyevolution"
ASSETS = MOD / "assets" / NS
DATA = MOD / "data"

TIERS = ["solarium", "corona", "radiant", "eclipse"]
TIER_RARITY = {"solarium": "common", "corona": "uncommon", "radiant": "rare", "eclipse": "epic"}
TOOL_TIERS = ["corona", "radiant", "eclipse"]
TOOLS = ["pickaxe", "shovel", "axe", "hoe", "sword", "bow"]
# 02 "Tier-wide item rules": tools, chestpieces and capacitors are enchantable with the tier's enchantability (12-config
# `enchantability`; the game applies the config value over this default at load, src/game/items.rs).
ENCHANTABILITY = {"solarium": 12, "corona": 15, "radiant": 25, "eclipse": 35}
# Which enchantments fit: vanilla's `enchantable/*` item tags as the diamond tool, the bow and the chestplate are in
# them, without `durability` (these items have none); the staff takes the tools' and the sword's; capacitors only
# vanishing (S23).
ENCHANT_TAGS = {
    "pickaxe": ["mining", "mining_loot", "vanishing"],
    "shovel": ["mining", "mining_loot", "vanishing"],
    "hoe": ["mining", "mining_loot", "vanishing"],
    "axe": ["mining", "mining_loot", "sharp_weapon", "weapon", "vanishing"],
    "sword": ["fire_aspect", "melee_weapon", "sharp_weapon", "sweeping", "weapon", "vanishing"],
    "bow": ["bow", "vanishing"],
    "chestpiece": ["armor", "chest_armor", "equippable", "vanishing"],
    "staff": ["mining", "mining_loot", "fire_aspect", "melee_weapon", "sharp_weapon", "sweeping", "weapon", "vanishing"],
    "capacitor": ["vanishing"],
}

# ---------------------------------------------------------------------------------------------------------------
# Blocks: id -> (template, hardness, resistance, requires_tool, extra json)
# ---------------------------------------------------------------------------------------------------------------
BLOCKS = {}


def block(id_, template, hardness, resistance, requires_tool=True, sounds=None, **extra):
    BLOCKS[id_] = dict(template=template, hardness=hardness, resistance=resistance, requires_tool=requires_tool,
                       sounds=sounds, extra=extra)


FACING6 = {"facing": {"type": "enum", "values": ["down", "up", "north", "south", "west", "east"]}}
FACING4 = {"facing": {"type": "enum", "values": ["north", "south", "west", "east"]}}

for ore, tmpl in [("solarium_ore", "minecraft:diamond_ore"), ("deepslate_solarium_ore", "minecraft:deepslate_diamond_ore"),
                  ("nether_solarium_ore", "minecraft:diamond_ore"), ("end_solarium_ore", "minecraft:diamond_ore")]:
    block(ore, tmpl, 3.0, 3.0, True, sounds="minecraft:deepslate" if ore.startswith("deepslate") else "minecraft:stone")
block("solarium_block", "minecraft:iron_block", 30.0, 600.0)
block("radiant_solarium_block", "minecraft:iron_block", 30.0, 600.0)
block("charged_obsidian", "minecraft:obsidian", 100.0, 2400.0)
block("energy_vault", "minecraft:iron_block", 20.0, 600.0,
      state_properties={"active": {"type": "boolean"}}, default_state={"active": "false"})
block("vault_stabilizer", "minecraft:iron_block", 20.0, 600.0, occludes=False,
      state_properties={"large": {"type": "boolean"}, "axis": {"type": "enum", "values": ["x", "y", "z"]}},
      default_state={"large": "false", "axis": "y"})
block("vault_pylon", "minecraft:iron_block", 20.0, 600.0,
      state_properties={"mode": {"type": "enum", "values": ["output", "input"]},
                        "facing": {"type": "enum", "values": ["none", "down", "up", "north", "south", "west", "east"]}},
      default_state={"mode": "output", "facing": "none"})
# The invisible stand-in for formed shell, large-stabilizer and pylon-glass blocks: drawn by the structure's owner.
block("formed_block", "minecraft:glass", 5.0, 12.0, False, sounds="minecraft:glass", occludes=False,
      render_shape="INVISIBLE", no_item=True)
# M3 (11): the creative source is a machine-strength cube (3 / 8, pickaxe); the particle emitter a machine block that
# does not cull its neighbours (a crafting part, inert, Q49).
block("creative_energy_source", "minecraft:iron_block", 3.0, 8.0)
block("particle_emitter", "minecraft:iron_block", 3.0, 8.0, occludes=False)
NODE_HARD = {"solarium": (3.0, 8.0), "corona": (5.0, 16.0), "radiant": (8.0, 32.0)}
for t in ["solarium", "corona", "radiant"]:
    h, r = NODE_HARD[t]
    block(f"{t}_relay_node", "minecraft:glass", h, r, False, sounds="minecraft:glass", occludes=False,
          shapes={"default": [[0.3125, 0.3125, 0.3125, 0.6875, 0.6875, 0.6875]]})
    block(f"{t}_wireless_node", "minecraft:glass", h, r, False, sounds="minecraft:glass", occludes=False,
          state_properties={"mode": {"type": "enum", "values": ["output", "input"]}}, default_state={"mode": "output"},
          shapes={"default": [[0.25, 0.25, 0.25, 0.75, 0.75, 0.75]]})
    block(f"{t}_io_node", "minecraft:glass", h, r, False, sounds="minecraft:glass", occludes=False,
          state_properties={**FACING6, "mode": {"type": "enum", "values": ["input", "output"]}},
          default_state={"facing": "north", "mode": "input"},
          shapes={"properties": ["facing"], "values": {
              "down": [[0.3125, 0.0, 0.3125, 0.6875, 0.375, 0.6875]],
              "up": [[0.3125, 0.625, 0.3125, 0.6875, 1.0, 0.6875]],
              "north": [[0.3125, 0.3125, 0.0, 0.6875, 0.6875, 0.375]],
              "south": [[0.3125, 0.3125, 0.625, 0.6875, 0.6875, 1.0]],
              "west": [[0.0, 0.3125, 0.3125, 0.375, 0.6875, 0.6875]],
              "east": [[0.625, 0.3125, 0.3125, 1.0, 0.6875, 0.6875]]}})
block("fusion_core", "minecraft:iron_block", 20.0, 600.0)
for t in TIERS:
    block(f"{t}_fusion_injector", "minecraft:iron_block", 20.0, 600.0, occludes=False,
          state_properties=FACING6, default_state={"facing": "up"},
          shapes={"properties": ["facing"], "values": {
              "up": [[0.0, 0.0, 0.0, 1.0, 0.375, 1.0]], "down": [[0.0, 0.625, 0.0, 1.0, 1.0, 1.0]],
              "north": [[0.0, 0.0, 0.625, 1.0, 1.0, 1.0]], "south": [[0.0, 0.0, 0.0, 1.0, 1.0, 0.375]],
              "west": [[0.625, 0.0, 0.0, 1.0, 1.0, 1.0]], "east": [[0.0, 0.0, 0.0, 0.375, 1.0, 1.0]]}})
block("combustion_generator", "minecraft:iron_block", 3.0, 8.0, occludes=False,
      state_properties={**FACING4, "active": {"type": "boolean"}}, default_state={"facing": "north", "active": "false"})
block("mob_grinder", "minecraft:iron_block", 20.0, 600.0,
      state_properties={**FACING4, "active": {"type": "boolean"}}, default_state={"facing": "north", "active": "false"})
# M2: the stellar reactor (08). The core is drawn by its block entity (the sphere); the components' moving parts too.
block("stellar_reactor_core", "minecraft:iron_block", 20.0, 600.0, occludes=False, render_shape="INVISIBLE")
block("reactor_stabilizer", "minecraft:iron_block", 5.0, 6000.0, occludes=False, state_properties=FACING6,
      default_state={"facing": "up"})
block("reactor_field_injector", "minecraft:iron_block", 5.0, 6000.0, occludes=False, state_properties=FACING6,
      default_state={"facing": "up"},
      shapes={"properties": ["facing"], "values": {
          "up": [[0.0, 0.0, 0.0, 1.0, 0.75, 1.0]], "down": [[0.0, 0.25, 0.0, 1.0, 1.0, 1.0]],
          "north": [[0.0, 0.0, 0.25, 1.0, 1.0, 1.0]], "south": [[0.0, 0.0, 0.0, 1.0, 1.0, 0.75]],
          "west": [[0.25, 0.0, 0.0, 1.0, 1.0, 1.0]], "east": [[0.0, 0.0, 0.0, 0.75, 1.0, 1.0]]}})
# M2: displacers, pedestal and portal (10): 3 / 8, metal sounds, pickaxe for drops.
block("displacement_inhibitor", "minecraft:iron_block", 3.0, 8.0)
# The pedestal: a 0.3 x 0.3 post 0.8 tall, turned to the placer in 16 steps; its block entity draws the turned model
# (and the displacer on top), so the chunk mesh draws nothing.
block("displacer_pedestal", "minecraft:iron_block", 3.0, 8.0, occludes=False, render_shape="INVISIBLE",
      state_properties={"rotation": {"type": "enum", "values": [str(i) for i in range(16)]}}, default_state={"rotation": "0"},
      shapes={"default": [[0.35, 0.0, 0.35, 0.65, 0.8, 0.65]]})
block("portal_receptacle", "minecraft:iron_block", 3.0, 8.0,
      state_properties={"active": {"type": "boolean"}, "camo": {"type": "boolean"}}, default_state={"active": "false", "camo": "false"})
# The portal: no collision, unbreakable, no light blocking, no item; its block entity draws the surface (so it can
# hide near an arriving player), the chunk mesh nothing. The outline is a thin pane across the normal (S66).
PORTAL_PANE = {"x": [[0.375, 0.0, 0.0, 0.625, 1.0, 1.0]], "y": [[0.0, 0.375, 0.0, 1.0, 0.625, 1.0]],
               "z": [[0.0, 0.0, 0.375, 1.0, 1.0, 0.625]]}
block("displacer_portal", "minecraft:glass", -1.0, 3600000.0, False, sounds="minecraft:glass", occludes=False,
      no_item=True, render_shape="INVISIBLE", state_properties={"normal": {"type": "enum", "values": ["x", "y", "z"]}},
      default_state={"normal": "z"}, shapes={"properties": ["normal"], "values": PORTAL_PANE},
      collision_shapes={"default": []})
# M2: the Eclipse Isle (09). The crystal (100 / 4000) and its part blocks 2 above and 2 below draw nothing themselves:
# the crystal's block entity draws the shard (14 "Eclipse crystal block"). The parts cannot be broken (S48).
CRYSTAL_SHAPE = {"default": [[0.1875, 0.0, 0.1875, 0.8125, 1.0, 0.8125]]}
block("eclipse_crystal", "minecraft:obsidian", 100.0, 4000.0, True, sounds="minecraft:glass", occludes=False,
      render_shape="INVISIBLE", shapes=CRYSTAL_SHAPE)
block("eclipse_crystal_part", "minecraft:glass", -1.0, 3600000.0, False, sounds="minecraft:glass", occludes=False,
      render_shape="INVISIBLE", no_item=True, shapes=CRYSTAL_SHAPE)
# M3 devices (11; tools/m3_devices.py): entity sensors, flow gates, rain sensor, signal dial, sky controller, charging
# station.
import m3_devices  # noqa: E402
m3_devices.declare(block)
# M3 storage and spawning (11; tools/m3_storage.py): steady spawner, solarium chest, enchant extractor, placed item.
import m3_storage  # noqa: E402
m3_storage.declare(block)

# Perf budget (src/game/sleep.rs): the block entities whose idle can be told stop ticking at `sleep=true` (their type's
# ticker selector gives those states no server ticker). `false` is the default, so a block from an older world loads
# as it always ticked: it ticks, finds nothing to do and sleeps. The models ignore it (`sleep_blockstates`).
SLEEPERS = ["combustion_generator", "creative_energy_source", "solarium_chest", "enchant_extractor", "steady_spawner",
            "energy_flow_gate", "fluid_flow_gate", "charging_station", "sky_controller", "portal_receptacle",
            "displacer_pedestal"] + [f"{t}_{k}_node" for t in ["solarium", "corona", "radiant"] for k in ["relay", "wireless", "io"]]
for _b in SLEEPERS:
    _ex = BLOCKS[_b]["extra"]
    _ex["state_properties"] = {**(_ex.get("state_properties") or {}), "sleep": {"type": "boolean"}}
    _ex["default_state"] = {**(_ex.get("default_state") or {}), "sleep": "false"}

# ---------------------------------------------------------------------------------------------------------------
# Items: id -> (template, max stack, rarity, texture)
# ---------------------------------------------------------------------------------------------------------------
ITEMS = {}


def optional(id_):
    """A tag entry the game skips when its id is missing instead of dropping the whole tag."""
    return {"id": id_, "required": False}


def item(id_, texture, stack=64, rarity=None, template="minecraft:paper", fire_resistant=False, handheld=False,
         enchantability=None):
    ITEMS[id_] = dict(texture=texture, stack=stack, rarity=rarity, template=template, fire=fire_resistant,
                      handheld=handheld, enchantability=enchantability)


for n in ["solarium_dust", "solarium_ingot", "solarium_nugget", "radiant_solarium_dust", "radiant_solarium_ingot",
          "radiant_solarium_nugget", "drake_heart", "module_base"]:
    item(n, f"item/components/{n}", rarity="epic" if n == "drake_heart" else None)
for n in ["eclipse_shard", "large_eclipse_fragment", "medium_eclipse_fragment", "small_eclipse_fragment"]:
    item(n, f"item/generated/{n}", rarity="epic")
for t in TIERS:
    item(f"{t}_core", f"item/components/{t}_core", rarity=TIER_RARITY[t])
for t in ["corona", "radiant", "eclipse"]:
    item(f"{t}_energy_cell", f"item/components/{t}_energy_cell", rarity=TIER_RARITY[t])
item("node_linker", "item/node_linker", stack=1)
for t in TOOL_TIERS:
    for tool in TOOLS + ["capacitor"]:
        item(f"{t}_{tool}", f"item/tools/{t}_{tool}", stack=1, rarity=TIER_RARITY[t], fire_resistant=True,
             handheld=tool != "capacitor", template="minecraft:paper", enchantability=ENCHANTABILITY[t])
    item(f"{t}_chestpiece", f"item/tools/{t}_chestpiece", stack=1, rarity=TIER_RARITY[t], fire_resistant=True,
         template="minecraft:diamond_chestplate", enchantability=ENCHANTABILITY[t])
for t in ["radiant", "eclipse"]:
    item(f"{t}_staff", f"item/tools/{t}_staff", stack=1, rarity=TIER_RARITY[t], fire_resistant=True, handheld=True,
         enchantability=ENCHANTABILITY[t])
item("creative_capacitor", "item/tools/creative_capacitor", stack=1, rarity="epic", fire_resistant=True)
# Reactor parts (M2): our own generated pictures (no art was copied for them; S25).
REACTOR_PARTS = ["reactor_stabilizer_frame", "reactor_inner_rotor", "reactor_outer_rotor", "reactor_rotor_assembly",
                 "reactor_focus_ring"]
for n in REACTOR_PARTS:
    item(n, f"item/generated/{n}")
# Displacers (10). The basic one wears like a tool (31 uses, anvil repair with a solarium ingot); its glint while bound
# is the stack's `enchantment_glint_override` (set in code).
# Every displacer kind: stack 1, fire resistant (never despawns on the ground: despawn.rs).
item("displacer", "item/displacer", stack=1, rarity="uncommon", fire_resistant=True)
item("advanced_displacer", "item/advanced_displacer", stack=1, rarity="rare", fire_resistant=True)
item("paired_displacer_unbound", "item/paired_displacer_unbound", stack=1, rarity="uncommon", fire_resistant=True)
item("paired_displacer", "item/paired_displacer", stack=1, rarity="uncommon", fire_resistant=True)
item("player_displacer_unbound", "item/paired_displacer_unbound", stack=1, rarity="uncommon", fire_resistant=True)
item("player_displacer", "item/paired_displacer", stack=1, rarity="uncommon", fire_resistant=True)
# M3 (11): item magnets (stack 1, Q27; on / off and the glow are set in code) and the bottled soul (stack 64; it
# stores one entity type in its custom data, so souls only stack with the same mob). The soul picture is our own.
item("item_magnet", "item/item_magnet", stack=1)
item("advanced_item_magnet", "item/advanced_item_magnet", stack=1)
item("bottled_soul", "item/generated/bottled_soul")
# The field guide (11): opens the GuideME pages; no recipe in recipes.md (S106), so it comes from the creative tab.
item("field_guide", "item/field_guide", stack=1)

# Modules: (kind, tiers) from 07-tools-and-armour.md; the recipe list (recipes.md) names the same set.
MODULES = {
    "energy": TIERS, "energy_link": ["corona", "radiant", "eclipse"], "speed": TIERS, "damage": TIERS,
    "area": TIERS, "mining_stability": ["corona"], "tree_harvest": ["corona", "radiant", "eclipse"],
    "junk_filter": ["corona"], "ender_collection": ["corona", "radiant"],
    "proj_velocity": ["corona", "radiant", "eclipse"], "proj_accuracy": ["corona", "radiant", "eclipse"],
    "proj_grav_comp": ["corona", "radiant", "eclipse"], "proj_penetration": ["corona", "radiant", "eclipse"],
    "proj_damage": ["corona", "radiant", "eclipse"], "auto_fire": ["corona"], "proj_anti_immune": ["radiant"],
    "shield_control": ["corona", "radiant", "eclipse"], "shield_capacity": ["corona", "radiant", "eclipse"],
    "large_shield_capacity": ["corona", "radiant", "eclipse"], "shield_recovery": ["corona", "radiant", "eclipse"],
    "flight": ["corona", "radiant", "eclipse"], "undying": ["corona", "radiant", "eclipse"],
    "auto_feed": ["solarium", "corona", "radiant"], "night_vision": ["corona"], "hill_step": ["corona"],
    "jump": TIERS, "aqua_adept": ["corona"],
}
MODULE_TEXTURE_KIND = {"aqua_adept": "aqua_adapt"}
for kind, tiers in MODULES.items():
    for t in tiers:
        stack = 1 if kind == "energy_link" else 64
        item(f"{t}_{kind}_module", f"module/{t}_{MODULE_TEXTURE_KIND.get(kind, kind)}", stack=stack,
             rarity=TIER_RARITY[t])

M1_IDS = set(BLOCKS) | set(ITEMS)

# ---------------------------------------------------------------------------------------------------------------
# Names (our own words)
# ---------------------------------------------------------------------------------------------------------------
KIND_NAMES = {
    "energy": "Energy", "energy_link": "Energy Link", "speed": "Speed", "damage": "Damage", "area": "Area",
    "mining_stability": "Mining Stability", "tree_harvest": "Tree Harvest", "junk_filter": "Junk Filter",
    "ender_collection": "Ender Collection", "proj_velocity": "Projectile Velocity",
    "proj_accuracy": "Projectile Accuracy", "proj_grav_comp": "Projectile Anti-Gravity",
    "proj_penetration": "Projectile Penetration", "proj_damage": "Projectile Damage", "auto_fire": "Auto Fire",
    "proj_anti_immune": "Projectile Anti-Immunity", "shield_control": "Shield Control",
    "shield_capacity": "Shield Capacity", "large_shield_capacity": "Large Shield Capacity",
    "shield_recovery": "Shield Recovery", "flight": "Flight", "undying": "Undying", "auto_feed": "Auto Feed",
    "night_vision": "Night Vision", "hill_step": "Hill Step", "jump": "Jump", "aqua_adept": "Aqua Adept",
}
NAMES = {
    "solarium_ore": "Solarium Ore", "deepslate_solarium_ore": "Deepslate Solarium Ore",
    "nether_solarium_ore": "Nether Solarium Ore", "end_solarium_ore": "End Solarium Ore",
    "solarium_block": "Block of Solarium", "radiant_solarium_block": "Block of Radiant Solarium",
    "charged_obsidian": "Charged Obsidian", "energy_vault": "Energy Vault", "vault_stabilizer": "Vault Stabilizer",
    "vault_pylon": "Vault Pylon", "formed_block": "Structure Part", "creative_energy_source": "Creative Energy Source",
    "particle_emitter": "Particle Emitter", "fusion_core": "Fusion Core", "combustion_generator": "Combustion Generator",
    "mob_grinder": "Mob Grinder", "solarium_dust": "Solarium Dust", "solarium_ingot": "Solarium Ingot",
    "solarium_nugget": "Solarium Nugget", "radiant_solarium_dust": "Radiant Solarium Dust",
    "radiant_solarium_ingot": "Radiant Solarium Ingot", "radiant_solarium_nugget": "Radiant Solarium Nugget",
    "drake_heart": "Drake Heart", "module_base": "Module Base", "eclipse_shard": "Eclipse Shard",
    "large_eclipse_fragment": "Large Eclipse Fragment", "medium_eclipse_fragment": "Medium Eclipse Fragment",
    "small_eclipse_fragment": "Small Eclipse Fragment", "node_linker": "Node Linker",
    "creative_capacitor": "Creative Capacitor",
    "stellar_reactor_core": "Stellar Reactor Core", "reactor_stabilizer": "Reactor Stabilizer",
    "reactor_field_injector": "Reactor Field Injector", "reactor_stabilizer_frame": "Reactor Stabilizer Frame",
    "reactor_inner_rotor": "Reactor Inner Rotor", "reactor_outer_rotor": "Reactor Outer Rotor",
    "reactor_rotor_assembly": "Reactor Rotor Assembly", "reactor_focus_ring": "Reactor Focus Ring",
    "displacer": "Displacer", "advanced_displacer": "Advanced Displacer",
    "paired_displacer_unbound": "Unbound Paired Displacer", "paired_displacer": "Paired Displacer",
    "player_displacer_unbound": "Unbound Player Displacer", "player_displacer": "Player Displacer",
    "displacement_inhibitor": "Displacement Inhibitor", "displacer_pedestal": "Displacer Pedestal",
    "portal_receptacle": "Portal Receptacle", "displacer_portal": "Displacer Portal",
    "eclipse_crystal": "Eclipse Crystal", "eclipse_crystal_part": "Eclipse Crystal",
    "item_magnet": "Item Magnet", "advanced_item_magnet": "Advanced Item Magnet", "bottled_soul": "Bottled Soul", "field_guide": "Field Guide",
}
NAMES.update(m3_devices.NAMES)
NAMES.update(m3_storage.NAMES)
for t in TIERS:
    T = t.capitalize()
    NAMES[f"{t}_core"] = f"{T} Core"
    NAMES[f"{t}_energy_cell"] = f"{T} Energy Cell"
    NAMES[f"{t}_fusion_injector"] = f"{T} Fusion Injector"
    for k in ["relay", "io", "wireless"]:
        NAMES[f"{t}_{k}_node"] = f"{T} {'IO' if k == 'io' else k.capitalize()} Node"
    for tool in TOOLS + ["capacitor", "chestpiece", "staff"]:
        NAMES[f"{t}_{tool}"] = f"{T} {tool.capitalize()}"
    for kind in MODULES:
        NAMES[f"{t}_{kind}_module"] = f"{T} {KIND_NAMES[kind]} Module"

# ---------------------------------------------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------------------------------------------


def write(path: Path, obj):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(obj, indent=2) + "\n", encoding="utf-8", newline="\n")


def png(path: Path, w, h, pixels):
    """A tiny RGBA PNG writer (our own generated textures)."""
    raw = b"".join(b"\x00" + bytes(c for px in row for c in px) for row in pixels)

    def chunk(t, d):
        return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xFFFFFFFF)
    data = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
    data += chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)


def crystal(path, base, glow, shard=False):
    """A 16x16 crystal: a diamond of `base` with a `glow` core, our own simple art for parts with no picture."""
    pix = []
    for y in range(16):
        row = []
        for x in range(16):
            d = abs(x - 7.5) + abs(y - 7.5) * (0.6 if shard else 1.0)
            if d < 3:
                row.append(glow + (255,))
            elif d < 7:
                f = 1 - (d - 3) / 6
                row.append(tuple(int(b * (0.55 + 0.45 * f)) for b in base) + (255,))
            elif d < 7.6:
                row.append(tuple(int(b * 0.35) for b in base) + (255,))
            else:
                row.append((0, 0, 0, 0))
        pix.append(row)
    png(path, 16, 16, pix)


# ---------------------------------------------------------------------------------------------------------------
# Art: copy per asset-map.md
# ---------------------------------------------------------------------------------------------------------------


def copy_art():
    rows = [line for line in (SPEC / "asset-map.md").read_text(encoding="utf-8").splitlines() if line.startswith("| `")]
    renamed = {}
    for line in rows:
        a, b = re.findall(r"`([^`]*)`", line)[:2]
        renamed[a] = b
    n = 0
    for f in ART.rglob("*"):
        if not f.is_file():
            continue
        rel = f.relative_to(ART).as_posix()
        if rel in ("CREDITS.md",):
            continue
        if rel == "sounds.json":
            target = ASSETS / "sounds.json"
        else:
            target = ASSETS / renamed.get(rel, rel)
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(f, target)
        n += 1
    # sounds.json names its files in the original namespace: point them at ours (the portal file was renamed).
    sj = json.loads((ASSETS / "sounds.json").read_text(encoding="utf-8"))
    for ev in sj.values():
        # 26.3's sounds.json has no `category` (the game ignores it; the source is chosen where a sound plays).
        ev.pop("category", None)
        for snd in ev.get("sounds", []):
            name = snd["name"] if isinstance(snd, dict) else snd
            path = name.split(":", 1)[-1]
            path = {"portal": "displacer_portal"}.get(path, path)
            if isinstance(snd, dict):
                snd["name"] = f"{NS}:{path}"
    write(ASSETS / "sounds.json", sj)
    credits = (ART / "CREDITS.md").read_text(encoding="utf-8")
    credits += ("\n## Changes made by Sunny Evolution\n\n"
                "- Files renamed to Sunny Evolution ids as listed in `spec/asset-map.md`.\n"
                "- `sounds.json`: the sound file references now use the `sunnyevolution` namespace (and the renamed "
                "`displacer_portal` file) and the unused `category` keys are removed; event names unchanged.\n"
                "- Added our own generated textures (not from the original): `textures/block/generated/*_node.png`, "
                "`textures/item/generated/*eclipse*.png`.\n"
                "- Copies of `textures/particle/energy_beam_*.png` and `white_orb.png` in `textures/block/fx/`, and "
                "`textures/block/fx/spark_strip.png`: the 8 `spark_*.png` frames side by side in one image.\n"
                "- Copies of `textures/particle/reactor_beam.png` and `reactor_energy_beam.png` in `textures/block/fx/`.\n"
                "- Our own generated pictures of the reactor parts: `textures/item/generated/reactor_*.png`.\n"
                "- Our own animated portal surface: `textures/block/generated/displacer_portal_swirl.png`.\n"
                "- Our own bottled soul picture: `textures/item/generated/bottled_soul.png`.\n"
                "- Copies of `textures/entity/warden_crystal_beam.png`, `guardian_fireball.png`, `chaos_guardian.png`, "
                "`warden_crystal.png` and `textures/item/equipment/chaos_shader.png` in `textures/block/fx/`.\n")
    (MOD / "CREDITS-ART.md").write_text(credits, encoding="utf-8", newline="\n")
    # Our own art for the parts that have no picture in the copied set.
    gen = ASSETS / "textures"
    tier_colours = {"solarium": ((70, 110, 230), (190, 220, 255)), "corona": ((150, 40, 200), (240, 180, 255)),
                    "radiant": ((240, 130, 20), (255, 235, 150)), "eclipse": ((60, 10, 20), (230, 40, 40))}
    for t, (b, g) in tier_colours.items():
        if t == "eclipse":
            continue
        crystal(gen / "block" / "generated" / f"{t}_node.png", b, g)
    crystal(gen / "item" / "generated" / "eclipse_shard.png", (60, 10, 30), (230, 40, 60), shard=True)
    # Node link visuals (vault_fx.rs): the copied beam, highlight and orb art also goes in the block atlas (render
    # pipelines can only sample block and item atlas sprites), and the 8 spark frames side by side in one strip.
    fx = gen / "block" / "fx"
    fx.mkdir(parents=True, exist_ok=True)
    for name in ["energy_beam_basic", "energy_beam_wyvern", "energy_beam_draconic", "energy_beam_highlight", "white_orb"]:
        shutil.copyfile(ART / "textures" / "particle" / f"{name}.png", fx / f"{name}.png")
    from PIL import Image
    strip = Image.new("RGBA", (64, 8))
    for i in range(8):
        strip.paste(Image.open(ART / "textures" / "particle" / f"spark_{i}.png").convert("RGBA"), (8 * i, 0))
    strip.save(fx / "spark_strip.png")
    for i, size in enumerate(["large", "medium", "small"]):
        crystal(gen / "item" / "generated" / f"{size}_eclipse_fragment.png", (70 - i * 10, 15, 35), (210, 40, 60), shard=True)
    # The reactor beams sample the copied particle art from the block atlas too (reactor_fx.rs).
    for name in ["reactor_beam", "reactor_energy_beam"]:
        shutil.copyfile(ART / "textures" / "particle" / f"{name}.png", fx / f"{name}.png")
    # The Eclipse Warden fight (warden_fx.rs): the copied entity art and the starfield noise, also in the block atlas
    # for the render pipelines (beams, the projectile, the dissolving body, the eclipse crystal's starfield).
    for src, name in [("textures/entity/warden_crystal_beam.png", "warden_crystal_beam"),
                      ("textures/entity/guardian_fireball.png", "guardian_fireball"),
                      ("textures/entity/chaos_guardian.png", "chaos_guardian"),
                      ("textures/entity/warden_crystal.png", "warden_crystal"),
                      ("textures/item/equipment/chaos_shader.png", "chaos_shader")]:
        shutil.copyfile(ASSETS / src, fx / f"{name}.png")
    reactor_parts(gen / "item" / "generated")
    bottled_soul(gen / "item" / "generated" / "bottled_soul.png")
    portal_swirl(gen / "block" / "generated" / "displacer_portal_swirl.png")
    return n


def bottled_soul(path):
    """Our own 16x16 bottled soul (no art was copied for it): a glass bottle with a cork, holding a pale wisp."""
    from PIL import Image, ImageDraw
    path.parent.mkdir(parents=True, exist_ok=True)
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0)); dr = ImageDraw.Draw(im)
    glass, rim, shine = (170, 200, 220, 120), (210, 230, 245, 255), (245, 250, 255, 230)
    cork, cork_dark = (150, 105, 60, 255), (105, 70, 40, 255)
    # Body (a round flask) and neck.
    dr.ellipse([2, 5, 13, 15], fill=glass, outline=rim)
    dr.rectangle([6, 2, 9, 6], fill=glass, outline=rim)
    dr.rectangle([5, 1, 10, 2], fill=cork, outline=cork_dark)
    # The soul: a swirl of blue-white light, brightest in the middle.
    soul = [(7, 9, (120, 230, 255, 255)), (8, 9, (200, 250, 255, 255)), (7, 10, (230, 255, 255, 255)),
            (8, 10, (150, 240, 255, 255)), (6, 11, (90, 200, 240, 255)), (9, 11, (110, 215, 250, 255)),
            (6, 9, (70, 170, 220, 230)), (9, 8, (80, 190, 235, 230)), (8, 12, (90, 205, 245, 240)),
            (7, 12, (60, 160, 215, 220)), (9, 10, (130, 225, 255, 255)), (6, 10, (100, 210, 245, 255)),
            (8, 8, (60, 150, 210, 200)), (5, 10, (50, 130, 190, 180)), (10, 11, (50, 130, 190, 180)),
            (7, 13, (50, 120, 180, 170))]
    for x, y, c in soul:
        dr.point((x, y), fill=c)
    # A glint on the glass.
    dr.point((4, 8), fill=shine); dr.point((4, 9), fill=shine); dr.point((5, 7), fill=shine)
    im.save(path)


def reactor_parts(folder):
    """Our own 16x16 pictures of the five reactor parts (no art was copied for them)."""
    import math
    from PIL import Image, ImageDraw
    folder.mkdir(parents=True, exist_ok=True)
    dark, mid, light = (52, 54, 60, 255), (96, 100, 110, 255), (150, 156, 168, 255)
    orange, gold, cyan, blue = (255, 140, 20, 255), (240, 200, 60, 255), (90, 230, 255, 255), (40, 110, 255, 255)

    def blades(dr, n, r0, r1, colour, edge, turn=0.0):
        for k in range(n):
            a = turn + 2 * math.pi * k / n
            for t in range(r0 * 4, r1 * 4 + 1):
                rr = t / 4
                for w in (-0.6, 0.0, 0.6):
                    x = 7.5 + rr * math.cos(a) - w * math.sin(a)
                    y = 7.5 + rr * math.sin(a) + w * math.cos(a)
                    dr.point((round(x), round(y)), fill=colour if abs(w) < 0.5 else edge)

    # Frame: a grey square housing, diagonal struts and an orange hub.
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0)); dr = ImageDraw.Draw(im)
    dr.rectangle([1, 1, 14, 14], outline=dark); dr.rectangle([2, 2, 13, 13], outline=light)
    dr.line([3, 3, 12, 12], fill=mid); dr.line([3, 12, 12, 3], fill=mid)
    dr.rectangle([6, 6, 9, 9], fill=orange, outline=dark)
    im.save(folder / "reactor_stabilizer_frame.png")
    # Inner rotor: five cyan blades on a hub.
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0)); dr = ImageDraw.Draw(im)
    blades(dr, 5, 2, 7, cyan, (30, 120, 150, 255))
    dr.ellipse([5, 5, 10, 10], fill=mid, outline=dark)
    im.save(folder / "reactor_inner_rotor.png")
    # Outer rotor: seven blue blades.
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0)); dr = ImageDraw.Draw(im)
    blades(dr, 7, 3, 7, blue, (20, 50, 140, 255), 0.3)
    dr.ellipse([5, 5, 10, 10], fill=mid, outline=dark)
    im.save(folder / "reactor_outer_rotor.png")
    # Rotor assembly: both rotors on one shaft.
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0)); dr = ImageDraw.Draw(im)
    blades(dr, 7, 4, 7, blue, (20, 50, 140, 255), 0.3)
    blades(dr, 5, 2, 5, cyan, (30, 120, 150, 255))
    dr.ellipse([6, 6, 9, 9], fill=orange, outline=dark)
    im.save(folder / "reactor_rotor_assembly.png")
    # Focus ring: a gold ring of four segments with a diamond-blue lens.
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0)); dr = ImageDraw.Draw(im)
    dr.ellipse([1, 1, 14, 14], outline=gold, width=2)
    for x, y in [(7, 1), (1, 7), (13, 7), (7, 13)]:
        dr.rectangle([x, y, x + 1, y + 1], fill=(170, 120, 30, 255))
    dr.ellipse([5, 5, 10, 10], fill=(120, 230, 255, 170), outline=(60, 160, 200, 255))
    im.save(folder / "reactor_focus_ring.png")


# ---------------------------------------------------------------------------------------------------------------
# Models and blockstates
# ---------------------------------------------------------------------------------------------------------------
def tex(path):
    return f"{NS}:{path}"


def cube_all(name, texture):
    write(ASSETS / "models" / "block" / f"{name}.json", {"parent": "minecraft:block/cube_all", "textures": {"all": tex(texture)}})


def simple_state(name, model=None):
    write(ASSETS / "blockstates" / f"{name}.json", {"variants": {"": {"model": model or f"{NS}:block/{name}"}}})


def item_def(name, model):
    write(ASSETS / "items" / f"{name}.json", {"model": {"type": "minecraft:model", "model": model}})


ROT6 = {"down": (180, 0), "up": (0, 0), "north": (90, 0), "south": (90, 180), "west": (90, 270), "east": (90, 90)}
ROT4 = {"north": 0, "east": 90, "south": 180, "west": 270}


def models():
    m = ASSETS / "models" / "block"
    for ore, base in [("solarium_ore", "block/solarium_ore"), ("deepslate_solarium_ore", "block/deepslate_solarium_ore"),
                      ("nether_solarium_ore", "block/nether_solarium_ore"), ("end_solarium_ore", "block/end_solarium_ore")]:
        # The base stone and the animated glow overlay, as two layers of one cube.
        faces = lambda t: {d: {"texture": t, "cullface": d} for d in ["down", "up", "north", "south", "west", "east"]}
        write(m / f"{ore}.json", {"parent": "minecraft:block/block", "render_type": "minecraft:cutout",
                                  "textures": {"particle": tex(base), "base": tex(base), "overlay": tex("block/solarium_ore_overlay")},
                                  "elements": [{"from": [0, 0, 0], "to": [16, 16, 16], "faces": faces("#base")},
                                               {"from": [0, 0, 0], "to": [16, 16, 16], "faces": faces("#overlay")}]})
        simple_state(ore)
    cube_all("solarium_block", "block/solarium_block")
    write(m / "radiant_solarium_block.json", {"parent": "minecraft:block/cube_column",
                                              "textures": {"end": tex("block/radiant_solarium_block"), "side": tex("block/radiant_solarium_block_side")}})
    simple_state("solarium_block"); simple_state("radiant_solarium_block")
    cube_all("charged_obsidian", "block/charged_obsidian"); simple_state("charged_obsidian")
    cube_all("energy_vault", "block/energy_vault")
    cube_all("energy_vault_active", "block/energy_core/energy_vault_base")
    write(ASSETS / "blockstates" / "energy_vault.json", {"variants": {"active=false": {"model": f"{NS}:block/energy_vault"},
                                                                     "active=true": {"model": f"{NS}:block/energy_vault_active"}}})
    cube_all("vault_stabilizer", "block/vault_stabilizer")
    # The large look: the centre block draws the ring itself (block entity), the block model is the core part only.
    write(m / "vault_stabilizer_large.json", {"parent": "minecraft:block/block", "textures": {"particle": tex("block/vault_stabilizer"), "c": tex("block/vault_stabilizer")},
                                              "elements": [{"from": [4, 4, 4], "to": [12, 12, 12], "faces": {d: {"texture": "#c"} for d in ["down", "up", "north", "south", "west", "east"]}}]})
    write(ASSETS / "blockstates" / "vault_stabilizer.json", {"variants": {
        f"axis={a},large={l}": {"model": f"{NS}:block/vault_stabilizer" + ("_large" if l == "true" else "")}
        for a in "xyz" for l in ["false", "true"]}})
    for mode in ["input", "output"]:
        write(m / f"vault_pylon_{mode}.json", {"parent": "minecraft:block/cube_all", "textures": {"all": tex(f"block/energy_pylon/vault_pylon_{mode}")}})
    write(ASSETS / "blockstates" / "vault_pylon.json", {"variants": {
        f"facing={f},mode={md}": {"model": f"{NS}:block/vault_pylon_{md}"}
        for f in ["none", "down", "up", "north", "south", "west", "east"] for md in ["input", "output"]}})
    write(m / "formed_block.json", {"textures": {"particle": "minecraft:block/glass"}, "elements": []})
    simple_state("formed_block")
    cube_all("creative_energy_source", "block/creative_energy_source"); simple_state("creative_energy_source")
    cube_all("particle_emitter", "block/particle_emitter"); simple_state("particle_emitter")
    for t in ["solarium", "corona", "radiant"]:
        node_tex = tex(f"block/generated/{t}_node")
        for kind, (a, b) in [("relay", (5, 11)), ("wireless", (4, 12))]:
            write(m / f"{t}_{kind}_node.json", {"parent": "minecraft:block/block", "render_type": "minecraft:translucent",
                                                "textures": {"particle": node_tex, "n": node_tex},
                                                "elements": [{"from": [a, a, a], "to": [b, b, b],
                                                              "faces": {d: {"texture": "#n"} for d in ["down", "up", "north", "south", "west", "east"]}}]})
        write(ASSETS / "blockstates" / f"{t}_relay_node.json", {"variants": {"": {"model": f"{NS}:block/{t}_relay_node"}}})
        write(ASSETS / "blockstates" / f"{t}_wireless_node.json", {"variants": {f"mode={md}": {"model": f"{NS}:block/{t}_wireless_node"} for md in ["input", "output"]}})
        # IO node: a crystal on a plate, modelled pointing down (into the block below) and rotated.
        write(m / f"{t}_io_node.json", {"parent": "minecraft:block/block", "render_type": "minecraft:translucent",
                                        "textures": {"particle": node_tex, "n": node_tex, "p": "minecraft:block/iron_block"},
                                        "elements": [{"from": [4, 0, 4], "to": [12, 1, 12], "faces": {d: {"texture": "#p"} for d in ["down", "up", "north", "south", "west", "east"]}},
                                                     {"from": [5, 1, 5], "to": [11, 6, 11], "faces": {d: {"texture": "#n"} for d in ["down", "up", "north", "south", "west", "east"]}}]})
        io_rot = {"down": (0, 0), "up": (180, 0), "north": (90, 180), "south": (90, 0), "west": (90, 90), "east": (90, 270)}
        write(ASSETS / "blockstates" / f"{t}_io_node.json", {"variants": {
            f"facing={f},mode={md}": {"model": f"{NS}:block/{t}_io_node", "x": io_rot[f][0], "y": io_rot[f][1]}
            for f in io_rot for md in ["input", "output"]}})
    # The fusion core's texture is a small UV sheet (grey bars, blue corner squares, a light-cyan strip), not a face
    # picture: drawn on a plain cube it left mostly holes (2026-11-28 guide and world check). Our own model: a frame
    # of grey bars between blue corner blocks around a light-cyan centre.
    def faces(uv, tx="#t"):
        return {d: {"texture": tx, "uv": uv} for d in ["down", "up", "north", "south", "west", "east"]}
    BLUE, GREY, CYAN = [4, 0, 8, 4], [0, 4, 4, 8], [8, 0, 14, 3]
    els = []
    for x in (0, 12):
        for y in (0, 12):
            for z in (0, 12):
                els.append({"from": [x, y, z], "to": [x + 4, y + 4, z + 4], "faces": faces(BLUE)})
    for a_ in (1, 13):
        for b_ in (1, 13):
            els.append({"from": [4, a_, b_], "to": [12, a_ + 2, b_ + 2], "faces": faces(GREY)})   # along x
            els.append({"from": [a_, 4, b_], "to": [a_ + 2, 12, b_ + 2], "faces": faces(GREY)})   # along y
            els.append({"from": [a_, b_, 4], "to": [a_ + 2, b_ + 2, 12], "faces": faces(GREY)})   # along z
    els.append({"from": [5, 5, 5], "to": [11, 11, 11], "faces": faces(CYAN)})
    write(m / "fusion_core.json", {"parent": "minecraft:block/block", "ambientocclusion": False, "textures": {
        "particle": tex("block/crafting/fusion_core"), "t": tex("block/crafting/fusion_core")}, "elements": els})
    simple_state("fusion_core")
    core_names = {"solarium": "draconium", "corona": "wyvern", "radiant": "draconic", "eclipse": "chaotic"}
    for t in TIERS:
        write(m / f"{t}_fusion_injector.json", {"parent": "minecraft:block/block", "textures": {
            "particle": tex("block/crafting/injector_base"), "base": tex("block/crafting/injector_base"),
            "top": tex("block/crafting/injector_top"), "core": tex(f"block/crafting/injector_core_{core_names[t]}"),
            "ring": tex("block/crafting/injector_ring")},
            # injector_top (32 x 16) and injector_ring (16 x 16) are UV sheets: an 8 x 8 pad square and a thin strip
            # under it. The base is a full slab; the pad, the core and four rim rails use the sheets' parts.
            "elements": [
                {"from": [0, 0, 0], "to": [16, 4, 16], "faces": {d: {"texture": "#base"} for d in ["down", "up", "north", "south", "west", "east"]}},
                {"from": [4, 4, 4], "to": [12, 5, 12], "faces": {"up": {"texture": "#top", "uv": [0, 0, 4, 8]},
                    **{d: {"texture": "#top", "uv": [0, 8, 4, 9]} for d in ["north", "south", "west", "east"]}}},
                {"from": [5, 5, 5], "to": [11, 7, 11], "faces": {d: {"texture": "#core"} for d in ["down", "up", "north", "south", "west", "east"]}},
                {"from": [0, 4, 0], "to": [16, 5, 1], "faces": {"up": {"texture": "#ring", "uv": [0, 8, 16, 9]},
                    **{d: {"texture": "#ring", "uv": [0, 9, 16, 10]} for d in ["north", "south"]}, **{d: {"texture": "#ring", "uv": [0, 9, 1, 10]} for d in ["west", "east"]}}},
                {"from": [0, 4, 15], "to": [16, 5, 16], "faces": {"up": {"texture": "#ring", "uv": [0, 8, 16, 9]},
                    **{d: {"texture": "#ring", "uv": [0, 9, 16, 10]} for d in ["north", "south"]}, **{d: {"texture": "#ring", "uv": [0, 9, 1, 10]} for d in ["west", "east"]}}},
                {"from": [0, 4, 1], "to": [1, 5, 15], "faces": {"up": {"texture": "#ring", "uv": [0, 8, 14, 9], "rotation": 90},
                    **{d: {"texture": "#ring", "uv": [0, 9, 14, 10]} for d in ["west", "east"]}}},
                {"from": [15, 4, 1], "to": [16, 5, 15], "faces": {"up": {"texture": "#ring", "uv": [0, 8, 14, 9], "rotation": 90},
                    **{d: {"texture": "#ring", "uv": [0, 9, 14, 10]} for d in ["west", "east"]}}},
            ]})
        write(ASSETS / "blockstates" / f"{t}_fusion_injector.json", {"variants": {
            f"facing={f}": {"model": f"{NS}:block/{t}_fusion_injector", "x": ROT6[f][0], "y": ROT6[f][1]} for f in ROT6}})
    reactor_models(m)
    displacer_models(m)
    m3_devices.flow_gate_textures(ASSETS)
    m3_devices.models(m, ASSETS, write)
    # The eclipse crystal: its block entity draws it; the block model only names the break particles.
    for b in ["eclipse_crystal", "eclipse_crystal_part"]:
        write(m / f"{b}.json", {"textures": {"particle": tex("block/eclipse_crystal")}, "elements": []})
        simple_state(b)
    for mdl, front in [("combustion_generator", "block/generator/combustion_generator"),
                       ("combustion_generator_on", "block/generator/combustion_generator_2"),
                       ("mob_grinder", "block/mob_grinder"), ("mob_grinder_on", "block/mob_grinder")]:
        write(m / f"{mdl}.json", {"parent": "minecraft:block/orientable", "textures": {
            "front": tex(front), "side": tex("block/parts/machine_side"), "top": tex("block/parts/machine_top")}})
    for b in ["combustion_generator", "mob_grinder"]:
        write(ASSETS / "blockstates" / f"{b}.json", {"variants": {
            f"active={a},facing={f}": {"model": f"{NS}:block/{b}" + ("_on" if a == "true" else ""), "y": ROT4[f]}
            for a in ["false", "true"] for f in ROT4}})
    # Block items
    for b in BLOCKS:
        if BLOCKS[b]["extra"].get("no_item"):
            continue
        if b == "eclipse_crystal":
            write(ASSETS / "models" / "item" / f"{b}.json", {"parent": "minecraft:item/generated", "textures": {"layer0": tex("item/eclipse_crystal")}})
            item_def(b, f"{NS}:item/{b}")
            continue
        model = {"vault_stabilizer": "vault_stabilizer", "vault_pylon": "vault_pylon_output"}.get(b, b)
        item_def(b, f"{NS}:block/{model}")
    # Items
    im = ASSETS / "models" / "item"
    for i, d in ITEMS.items():
        parent = "minecraft:item/handheld" if d["handheld"] else "minecraft:item/generated"
        write(im / f"{i}.json", {"parent": parent, "textures": {"layer0": tex(d["texture"])}})
        if i.endswith("_bow"):
            pulls = []
            for k in range(3):
                write(im / f"{i}_pulling_{k}.json", {"parent": "minecraft:item/bow", "textures": {"layer0": tex(f"{d['texture']}_pulling_e{k}")}})
                pulls.append(f"{NS}:item/{i}_pulling_{k}")
            write(ASSETS / "items" / f"{i}.json", {"model": {"type": "minecraft:condition", "property": "minecraft:using_item",
                "on_false": {"type": "minecraft:model", "model": f"{NS}:item/{i}"},
                "on_true": {"type": "minecraft:range_dispatch", "property": "minecraft:use_duration", "scale": 0.05,
                            "fallback": {"type": "minecraft:model", "model": pulls[0]},
                            "entries": [{"threshold": 0.65, "model": {"type": "minecraft:model", "model": pulls[1]}},
                                        {"threshold": 0.9, "model": {"type": "minecraft:model", "model": pulls[2]}}]}}})
            continue
        item_def(i, f"{NS}:item/{i}")


def displacer_models(m):
    """Displacer blocks (10): the inhibitor cube, the pedestal (our own boxes over the copied texture; the block
    entity draws the displacer on it), the receptacle (inactive / active, both animated), and the portal pane with
    our own animated swirl."""
    all6 = ["down", "up", "north", "south", "west", "east"]
    cube_all("displacement_inhibitor", "block/displacement_inhibitor"); simple_state("displacement_inhibitor")
    t = tex("block/displacer_pedestal")
    # A foot, the 0.3 x 0.3 post (x and z 0.35..0.65) and a small top plate, 0.8 tall in all.
    boxes = [([4, 0, 4], [12, 1.5, 12]), ([5.6, 1.5, 5.6], [10.4, 11.5, 10.4]), ([4.8, 11.5, 4.8], [11.2, 12.8, 11.2])]
    els = []
    for fr, to in boxes:
        faces = {}
        for d in all6:
            if d in ("up", "down"):
                uv = [fr[0], fr[2], to[0], to[2]]
            elif d in ("north", "south"):
                uv = [fr[0], 16 - to[1], to[0], 16 - fr[1]]
            else:
                uv = [fr[2], 16 - to[1], to[2], 16 - fr[1]]
            faces[d] = {"texture": "#t", "uv": uv}
        if fr[1] == 0:
            faces["down"]["cullface"] = "down"
        els.append({"from": fr, "to": to, "faces": faces})
    write(m / "displacer_pedestal.json", {"parent": "minecraft:block/block", "textures": {"particle": t, "t": t}, "elements": els})
    write(ASSETS / "blockstates" / "displacer_pedestal.json", {"variants": {
        f"rotation={i}": {"model": f"{NS}:block/displacer_pedestal"} for i in range(16)}})
    cube_all("portal_receptacle", "block/portal_receptacle_inactive")
    cube_all("portal_receptacle_active", "block/portal_receptacle_active")
    # The camouflage look renders like charged obsidian.
    write(ASSETS / "blockstates" / "portal_receptacle.json", {"variants": {
        "active=false,camo=false": {"model": f"{NS}:block/portal_receptacle"},
        "active=true,camo=false": {"model": f"{NS}:block/portal_receptacle_active"},
        "active=false,camo=true": {"model": f"{NS}:block/charged_obsidian"},
        "active=true,camo=true": {"model": f"{NS}:block/charged_obsidian"}}})
    pt = tex("block/generated/displacer_portal_swirl")
    for n, pane in [("x", ([6, 0, 0], [10, 16, 16])), ("y", ([0, 6, 0], [16, 10, 16])), ("z", ([0, 0, 6], [16, 16, 10]))]:
        fr, to = pane
        axis = "xyz".index(n)
        faces = {}
        for d in all6:
            d_axis = {"west": 0, "east": 0, "down": 1, "up": 1, "north": 2, "south": 2}[d]
            f = {"texture": "#p"}
            if d_axis != axis:
                f["cullface"] = d
                # The thin edge shows a 4-pixel strip of the swirl.
                f["uv"] = [6, 0, 10, 16] if d_axis != 1 else [0, 6, 16, 10]
            faces[d] = f
        write(m / f"displacer_portal_{n}.json", {"parent": "minecraft:block/block", "render_type": "minecraft:translucent",
                                                 "textures": {"particle": pt, "p": pt},
                                                 "elements": [{"from": fr, "to": to, "faces": faces}]})
    write(ASSETS / "blockstates" / "displacer_portal.json", {"variants": {
        f"normal={n}": {"model": f"{NS}:block/displacer_portal_{n}"} for n in "xyz"}})


def portal_swirl(path):
    """Our own animated portal surface: 32 frames of a violet and blue swirl, translucent (no art was copied for
    the portal's moving look; the copied `displacer_portal.png` is a plain black square)."""
    import math
    from PIL import Image
    frames = 32
    im = Image.new("RGBA", (16, 16 * frames))
    for f in range(frames):
        ph = 2 * math.pi * f / frames
        for y in range(16):
            for x in range(16):
                # Tileable: every term is periodic over 16 pixels.
                u, v = 2 * math.pi * x / 16, 2 * math.pi * y / 16
                a = math.sin(u + ph) + math.sin(v - ph) + math.sin(u + v + 2 * ph) + 0.6 * math.sin(2 * u - v + ph)
                k = (a + 3.6) / 7.2
                r = int(70 + 120 * k * k)
                g = int(20 + 60 * k ** 3)
                b = int(150 + 105 * k)
                alpha = int(170 + 70 * k)
                im.putpixel((x, f * 16 + y), (min(r, 255), min(g, 255), min(b, 255), min(alpha, 255)))
    path.parent.mkdir(parents=True, exist_ok=True)
    im.save(path)
    write(path.with_name(path.name + ".mcmeta"), {"animation": {"frametime": 2}})


def reactor_models(m):
    """The stellar reactor's blocks (14-visuals "Stellar reactor"): our own models, built pointing up (the face
    toward the core is +y) and turned like an end rod. The core is drawn by its block entity; its model is the
    item icon and the break particles. The stabilizer's rotors and focus ring and the injector's emitters move or
    glow, so the block entity draws them (reactor_fx.rs); these models are the static parts."""
    cube_all("stellar_reactor_core", "block/reactor/stellar_reactor_core"); simple_state("stellar_reactor_core")
    all6 = ["down", "up", "north", "south", "west", "east"]

    def box(fr, to, uv, tex="#t", rot=None, faces=None):
        e = {"from": fr, "to": to, "faces": {d: {"texture": tex, "uv": (faces or {}).get(d, uv)} for d in all6}}
        if rot:
            e["rotation"] = rot
        return e
    # Stabilizer texture (64 x 64, uv units of 4 px): frame greys in the top rows (0..36 x 0..4 px, 0..38 x 4..12 px),
    # a purple I/O square (1..15 x 25..39 px), the orange hub square (17..31 x 25..39 px) and a dark plate
    # (32..47 x 25..39 px).
    grey, bar, purple, hub, plate = [0, 0, 9, 1], [0, 1, 9.5, 3], [0.25, 6.25, 3.75, 9.75], [4.25, 6.25, 7.75, 9.75], [8, 6.25, 11.75, 9.75]
    els = [box([2, 0, 2], [14, 1.5, 14], plate, faces={"down": purple}),         # the I/O plate on the back
           box([6, 1.5, 6], [10, 9, 10], hub)]                                     # the central hub
    for x0, z0 in [(0, 0), (14, 0), (0, 14), (14, 14)]:                           # corner posts
        els.append(box([x0, 0, z0], [x0 + 2, 14, z0 + 2], grey))
    for y0 in (0, 12):                                                             # edge bars, back and front rim
        els += [box([2, y0, 0], [14, y0 + 2, 2], bar), box([2, y0, 14], [14, y0 + 2, 16], bar),
                box([0, y0, 2], [2, y0 + 2, 14], bar), box([14, y0, 2], [16, y0 + 2, 14], bar)]
    for ang in (45, -45):                                                          # two diagonal struts
        els.append(box([7, 3, 0.5], [9, 5, 15.5], bar, rot={"origin": [8, 4, 8], "axis": "y", "angle": ang, "rescale": True}))
    tex_ = tex("block/reactor/reactor_stabilizer")
    write(m / "reactor_stabilizer.json", {"parent": "minecraft:block/block", "textures": {"particle": tex_, "t": tex_},
                                          "elements": els})
    # Injector texture (128 x 64; uv units are 8 px across, 4 px down): a grey plate (0..32, 0..32 px), the blue
    # emitter square (32..64), the dark port (64..96) and grey support strips (0..112, 32..36 px).
    plate_i, port, strip = [0, 0, 4, 8], [8, 0, 12, 8], [0, 8, 14, 9]
    els = [box([0, 0, 0], [16, 2, 16], plate_i, faces={"down": port}), box([2, 2, 2], [14, 4, 14], plate_i)]
    for cx, cz in [(3, 3), (13, 3), (3, 13), (13, 13)]:                            # four groups of four supports
        for dx, dz in [(-1.5, -1.5), (0.5, -1.5), (-1.5, 0.5), (0.5, 0.5)]:
            els.append(box([cx + dx, 4, cz + dz], [cx + dx + 1, 10, cz + dz + 1], strip))
    els.append(box([4, 4, 4], [12, 5, 12], plate_i))
    tex_ = tex("block/reactor/reactor_field_injector")
    write(m / "reactor_field_injector.json", {"parent": "minecraft:block/block", "textures": {"particle": tex_, "t": tex_},
                                              "elements": els})
    for b in ["reactor_stabilizer", "reactor_field_injector"]:
        write(ASSETS / "blockstates" / f"{b}.json", {"variants": {
            f"facing={f}": {"model": f"{NS}:block/{b}", "x": ROT6[f][0], "y": ROT6[f][1]} for f in ROT6}})


# ---------------------------------------------------------------------------------------------------------------
# Sunrise content declarations
# ---------------------------------------------------------------------------------------------------------------
def declarations():
    d = DATA / NS / "sunrise"
    for b, spec in BLOCKS.items():
        props = {"hardness": spec["hardness"], "explosion_resistance": spec["resistance"], "requires_tool": spec["requires_tool"]}
        if spec["sounds"]:
            props["sounds"] = spec["sounds"]
        ex = dict(spec["extra"])
        if "occludes" in ex:
            props["occludes"] = ex.pop("occludes")
        if "render_shape" in ex:
            props["render_shape"] = ex.pop("render_shape")
        if "light" in ex:
            props["light"] = ex.pop("light")
        out = {"template": spec["template"], "properties": props}
        no_item = ex.pop("no_item", False)
        for k in ["state_properties", "default_state", "shapes", "collision_shapes"]:
            if k in ex:
                out[k] = ex.pop(k)
        if no_item:
            out["item"] = False
        assert not ex, (b, ex)
        write(d / "block" / f"{b}.json", out)
    for i, spec in ITEMS.items():
        out = {"template": spec["template"]}
        if spec["stack"] != 64:
            out["max_stack_size"] = spec["stack"]
        if spec["rarity"]:
            out["rarity"] = spec["rarity"]
        comps = {}
        if spec["fire"]:
            comps["minecraft:damage_resistant"] = {"types": "#minecraft:is_fire"}
        if spec.get("enchantability"):
            comps["minecraft:enchantable"] = {"value": spec["enchantability"]}
        if spec["template"] == "minecraft:bow":
            comps["!minecraft:max_damage"] = {}
            comps["!minecraft:damage"] = {}
        if spec["template"] == "minecraft:diamond_chestplate":
            comps["!minecraft:max_damage"] = {}
            comps["!minecraft:damage"] = {}
        if i == "displacer":
            comps["minecraft:max_damage"] = 31
            comps["minecraft:damage"] = 0
            comps["minecraft:repairable"] = {"items": f"{NS}:solarium_ingot"}
        if comps:
            out["components"] = comps
        write(d / "item" / f"{i}.json", out)
    order = [b for b in BLOCKS if not BLOCKS[b]["extra"].get("no_item")] + list(ITEMS)
    write(d / "creative_tab" / "main.json", {"title": f"itemGroup.{NS}", "icon": f"{NS}:energy_vault", "items": [f"{NS}:{x}" for x in order]})
    for menu, slots, data_slots in [("energy_vault", 0, 20), ("fusion_core", 2, 16), ("combustion_generator", 4, 16),
                                    ("mob_grinder", 2, 16), ("module_grid", 0, 0), ("item_config", 0, 0),
                                    ("stellar_reactor", 0, 48), ("advanced_displacer", 0, 0)]:
        write(d / "menu" / f"{menu}.json", {"slots": slots, "data_slots": data_slots})
    for menu, slots, data_slots in m3_devices.MENUS:
        write(d / "menu" / f"{menu}.json", {"slots": slots, "data_slots": data_slots})


# ---------------------------------------------------------------------------------------------------------------
# Language
# ---------------------------------------------------------------------------------------------------------------
LANG_EXTRA = {
    f"itemGroup.{NS}": "Sunny Evolution",
    # The Eclipse Warden fight (09).
    f"entity.{NS}.eclipse_warden": "Eclipse Warden",
    f"entity.{NS}.warden_crystal": "Warden Crystal",
    f"entity.{NS}.warden_projectile": "Warden Fireball",
    f"entity.{NS}.warden_wither": "Warden Wither",
    f"death.attack.{NS}.warden": "%1$s was mauled by %2$s",
    f"death.attack.{NS}.warden.item": "%1$s was mauled by %2$s",
    f"death.attack.{NS}.warden.player": "%1$s was mauled by %2$s",
    f"death.attack.{NS}.warden_laser": "%1$s was burned away by %2$s's beam",
    f"death.attack.{NS}.warden_laser.item": "%1$s was burned away by %2$s's beam",
    f"death.attack.{NS}.warden_laser.player": "%1$s was burned away by %2$s's beam",
    f"death.attack.{NS}.warden_projectile": "%1$s was blasted apart by %2$s",
    f"death.attack.{NS}.warden_projectile.item": "%1$s was blasted apart by %2$s",
    f"death.attack.{NS}.warden_projectile.player": "%1$s was blasted apart by %2$s",
    f"death.attack.{NS}.implosion": "%1$s was crushed by the eclipse crystal's pull",
    f"death.attack.{NS}.implosion.item": "%1$s was crushed by the eclipse crystal's pull",
    f"death.attack.{NS}.implosion.player": "%1$s was crushed by the eclipse crystal's pull while fighting %2$s",
    # Item magnets, the Reaper enchantment and bottled souls (11).
    f"enchantment.{NS}.reaper": "Reaper",
    f"key.{NS}.toggle_magnet": "Toggle item magnet",
    f"tooltip.{NS}.magnet.range": "Pulls dropped items within %1$s blocks",
    f"tooltip.{NS}.magnet.toggle": "Sneak + right-click to turn on or off",
    f"tooltip.{NS}.magnet.on": "On",
    f"tooltip.{NS}.magnet.off": "Off",
    f"tooltip.{NS}.magnet.sneak": "Sneak to stop pulling for a moment",
    f"item.{NS}.bottled_soul.named": "%1$s Soul",
    f"tooltip.{NS}.bottled_soul.release": "Sneak + right-click a block to let it out",
    f"tooltip.{NS}.bottled_soul.unknown": "Unknown mob: shows and spawns as a pig",
    # The field guide (11).
    f"tooltip.{NS}.field_guide": "Right-click to read about everything in Sunny Evolution",
    f"chat.{NS}.field_guide.no_guideme": "The field guide needs the GuideME mod to open.",
}

LANG_EXTRA.update(m3_devices.LANG)
LANG_EXTRA.update(m3_storage.LANG)


def lang():
    out = dict(LANG_EXTRA)
    for b in BLOCKS:
        out[f"block.{NS}.{b}"] = NAMES[b]
    for i in ITEMS:
        out[f"item.{NS}.{i}"] = NAMES[i]
    static = MOD / "tools" / "static" / "lang_en_us.json"
    if static.exists():
        out.update(json.loads(static.read_text(encoding="utf-8")))
    write(ASSETS / "lang" / "en_us.json", dict(sorted(out.items())))
    # Other languages are hand-translated files (tools/static/lang_<code>.json, keys a subset of en_us; checked by
    # validate_assets.py), copied as they are.
    for f in sorted((MOD / "tools" / "static").glob("lang_*.json")):
        code = f.stem[len("lang_"):]
        if code != "en_us":
            write(ASSETS / "lang" / f"{code}.json", dict(sorted(json.loads(f.read_text(encoding="utf-8")).items())))


# ---------------------------------------------------------------------------------------------------------------
# Tags, loot, worldgen
# ---------------------------------------------------------------------------------------------------------------
C_TAGS = {  # common tags the recipes use, with their vanilla and our members
    "ingots/iron": ["minecraft:iron_ingot"], "ingots/gold": ["minecraft:gold_ingot"],
    "ingots/netherite": ["minecraft:netherite_ingot"], "gems/diamond": ["minecraft:diamond"],
    "gems/emerald": ["minecraft:emerald"], "gems/lapis": ["minecraft:lapis_lazuli"],
    "nether_stars": ["minecraft:nether_star"], "ender_pearls": ["minecraft:ender_pearl"],
    "dusts/redstone": ["minecraft:redstone"], "dusts/glowstone": ["minecraft:glowstone_dust"],
    "storage_blocks/redstone": ["minecraft:redstone_block"], "storage_blocks/lapis": ["minecraft:lapis_block"],
    "storage_blocks/iron": ["minecraft:iron_block"], "obsidians/normal": ["minecraft:obsidian"],
    "stones": ["minecraft:stone", "minecraft:andesite", "minecraft:diorite", "minecraft:granite", "minecraft:deepslate", "minecraft:tuff"],
    "bricks/nether": ["minecraft:nether_brick"], "chests": ["minecraft:chest", "minecraft:trapped_chest"],
    "chests/ender": ["minecraft:ender_chest"],
    "ingots/solarium": [f"{NS}:solarium_ingot"], "ingots/radiant_solarium": [f"{NS}:radiant_solarium_ingot"],
    "nuggets/solarium": [f"{NS}:solarium_nugget"], "nuggets/radiant_solarium": [f"{NS}:radiant_solarium_nugget"],
    "dusts/solarium": [f"{NS}:solarium_dust"], "dusts/radiant_solarium": [f"{NS}:radiant_solarium_dust"],
    "storage_blocks/solarium": [f"{NS}:solarium_block"], "storage_blocks/radiant_solarium": [f"{NS}:radiant_solarium_block"],
    "ores/solarium": [f"{NS}:{o}" for o in ["solarium_ore", "deepslate_solarium_ore", "nether_solarium_ore", "end_solarium_ore"]],
}
COLOURS = ["white", "orange", "magenta", "light_blue", "yellow", "lime", "pink", "gray", "light_gray", "cyan",
           "purple", "blue", "brown", "green", "red", "black"]
C_BLOCK_TAGS = {
    "storage_blocks/solarium": [f"{NS}:solarium_block"], "storage_blocks/radiant_solarium": [f"{NS}:radiant_solarium_block"],
    "storage_blocks/redstone": ["minecraft:redstone_block"],
    "glass_blocks": ["minecraft:glass", "minecraft:tinted_glass"] + [f"minecraft:{c}_stained_glass" for c in COLOURS],
    "ores/solarium": C_TAGS["ores/solarium"],
}
USED_C_TAGS = set()


def tags():
    for t in list(C_TAGS):
        pass
    for name, vals in C_TAGS.items():
        if name in USED_C_TAGS or "solarium" in name:
            write(DATA / "c" / "tags" / "item" / f"{name}.json", {"replace": False, "values": vals})
    for name, vals in C_BLOCK_TAGS.items():
        write(DATA / "c" / "tags" / "block" / f"{name}.json", {"replace": False, "values": vals})
    bt = DATA / "minecraft" / "tags" / "block"
    pick = [b for b in BLOCKS if b not in ("formed_block", "displacer_portal", "eclipse_crystal_part") and not b.endswith("_node")]
    write(bt / "mineable" / "pickaxe.json", {"replace": False, "values": [f"{NS}:{b}" for b in pick]})
    write(bt / "needs_iron_tool.json", {"replace": False, "values": C_TAGS["ores/solarium"]})
    write(bt / "needs_diamond_tool.json", {"replace": False, "values": [f"{NS}:charged_obsidian"]})
    proof = [f"{NS}:{b}" for b in ["solarium_block", "radiant_solarium_block", "charged_obsidian", "eclipse_crystal",
                                   "eclipse_crystal_part"]]
    write(bt / "wither_immune.json", {"replace": False, "values": proof})
    write(bt / "dragon_immune.json", {"replace": False, "values": proof})
    ot = DATA / NS / "tags" / "block"
    for t in ["corona", "radiant", "eclipse"]:
        write(ot / f"needs_{t}_tool.json", {"replace": False, "values": []})
    # 02: vanilla's netherite-incorrect blocks also hold #needs_corona_tool (the plain tier tag corona tools follow,
    # and radiant / eclipse tools too with cfg plainTierTags).
    write(bt / "incorrect_for_netherite_tool.json", {"replace": False, "values": [f"#{NS}:needs_corona_tool"]})
    write(ot / "mineable_with_staff.json", {"replace": False, "values": ["#minecraft:mineable/pickaxe", "#minecraft:mineable/axe",
                                                                         "#minecraft:mineable/shovel", "#minecraft:mineable/hoe"]})
    write(ot / "vault_shell.json", {"replace": False, "values": ["#c:storage_blocks/solarium", "#c:storage_blocks/redstone", "#c:storage_blocks/radiant_solarium"]})
    # 01 "World generation": the end ore replaces the End's base stone. 26.3 has no vanilla end base stone tag, so ours
    # holds end stone and the `c:end_stones` convention tag (skipped when missing).
    write(ot / "end_base_stone.json", {"replace": False, "values": ["minecraft:end_stone", optional("#c:end_stones")]})
    # The vanilla enchantable/* item tags our tools, chestpieces and capacitors belong to (ENCHANT_TAGS).
    ench = {}
    for i, spec in ITEMS.items():
        if spec.get("enchantability"):
            kind = i.split("_", 1)[1]
            for tag in ENCHANT_TAGS[kind]:
                ench.setdefault(tag, []).append(f"{NS}:{i}")
    # The basic displacer takes Mending and Unbreaking from an anvil (10: "full mending repair ratio"; S35).
    ench.setdefault("durability", []).append(f"{NS}:displacer")
    for tag, members in sorted(ench.items()):
        write(DATA / "minecraft" / "tags" / "item" / "enchantable" / f"{tag}.json", {"replace": False, "values": members})
    it = DATA / NS / "tags" / "item"
    write(it / "modules.json", {"replace": False, "values": [f"{NS}:{i}" for i in ITEMS if i.endswith("_module")]})
    write(it / "modular.json", {"replace": False, "values": [f"{NS}:{i}" for i in ITEMS if ITEMS[i]["stack"] == 1 and (i.split("_", 1)[0] in TOOL_TIERS and not i.endswith("_module") or i == "creative_capacitor")]})
    # Tier damage tags (07: energy arrows and melee by tier)
    dt = DATA / NS / "tags" / "damage_type"
    for t in TIERS:
        # Both arrow types: the variant keeps the arrow's values but for projectile counting (S24).
        # Eclipse also holds the reactor blast and the warden's own three types (07, 09).
        extra = [f"{NS}:fusion_explosion", f"{NS}:warden", f"{NS}:warden_laser", f"{NS}:warden_projectile"] if t == "eclipse" else []
        # Optional entries: on ba1f24e some loaders bind damage tags against the vanilla types only, and a missing
        # required entry drops the whole tag ("damage tag ... has unresolved required entries", 2026-11-28 game test).
        write(dt / f"{t}_damage.json", {"replace": False, "values": [optional(v) for v in
              [f"{NS}:{t}_arrow", f"{NS}:{t}_arrow_unblockable"] + extra]})
    vanilla_damage_tags()
    for t in TIERS:
        for variant in ["", "_unblockable"]:
            write(DATA / NS / "damage_type" / f"{t}_arrow{variant}.json", {"message_id": f"{NS}.arrow", "exhaustion": 0.1,
                                                                            "scaling": "when_caused_by_living_non_player"})
    # The reactor's large explosion (08 "Entity damage").
    write(DATA / NS / "damage_type" / "fusion_explosion.json", {"message_id": f"{NS}.fusion_explosion", "exhaustion": 0.0,
                                                                "scaling": "never"})
    # The Eclipse Warden's damage types (09 "Damage types"): the laser and the projectile burn on death.
    for name, burn in [("warden", False), ("warden_laser", True), ("warden_projectile", True)]:
        dt_json = {"message_id": f"{NS}.{name}", "exhaustion": 0.1, "scaling": "always"}
        if burn:
            dt_json["effects"] = "burning"
        write(DATA / NS / "damage_type" / f"{name}.json", dt_json)
    # Placing an eclipse crystal by hand in survival (09).
    write(DATA / NS / "damage_type" / "implosion.json", {"message_id": f"{NS}.implosion", "exhaustion": 0.0, "scaling": "never"})
    # The warden belongs in `c:bosses` (11 souls), but a data tag cannot name a code-declared entity type at the game's
    # load-time check (S56); the soul code counts it as a boss itself (game/souls.rs).
    reaper()


def vanilla_damage_tags():
    """Damage classification and vanilla reduction bypasses (07, 08 and 09)."""
    vt = DATA / "minecraft" / "tags" / "damage_type"
    bypass = ["fusion_explosion", "warden", "warden_laser", "warden_projectile", "implosion"]
    tags = {tag: bypass for tag in [
        "bypasses_armor", "bypasses_effects", "bypasses_resistance",
        "bypasses_enchantments", "bypasses_shield", "bypasses_cooldown",
    ]}
    tags["is_explosion"] = ["fusion_explosion", "warden_laser", "warden_projectile"]
    tags["is_projectile"] = [f"{tier}_arrow" for tier in TIERS] + ["warden_projectile"]
    for tag, damage_types in tags.items():
        write(vt / f"{tag}.json", {"replace": False, "values": [
            optional(f"{NS}:{damage}") for damage in damage_types
        ]})


def reaper():
    """The Reaper enchantment (11): 5 levels, weight 10, anvil cost 1, main hand, sharp weapons (swords first); costs
    min 1 + 10 (level - 1), max 51 + 10 (level - 1). It has no effect of its own: the soul drop code reads its level.
    It is offered by enchanting tables, librarians and random loot like other normal enchantments (S75)."""
    write(DATA / NS / "enchantment" / "reaper.json", {
        "anvil_cost": 1,
        "description": {"translate": f"enchantment.{NS}.reaper"},
        "max_cost": {"base": 51, "per_level_above_first": 10},
        "max_level": 5,
        "min_cost": {"base": 1, "per_level_above_first": 10},
        "primary_items": f"#{NS}:enchantable/reaper_primary",
        "slots": ["mainhand"],
        "supported_items": "#minecraft:enchantable/sharp_weapon",
        "weight": 10,
    })
    # Primary (offered at the table): vanilla swords and our swords and staffs.
    swords = [f"{NS}:{i}" for i in ITEMS if i.endswith("_sword") or i.endswith("_staff")]
    write(DATA / NS / "tags" / "item" / "enchantable" / "reaper_primary.json",
          {"replace": False, "values": ["#minecraft:swords"] + swords})
    et = DATA / "minecraft" / "tags" / "enchantment"
    # Vanilla's in_enchanting_table, tradeable, on_random_loot and the mob equipment tags all include non_treasure.
    # Optional: on ba1f24e several loaders bind enchantment tags against vanilla's enchantments only; a required
    # mod entry there drops non_treasure and the six vanilla tags built on it (enchanting tables, trades, loot),
    # "couldn't bind enchantment tag ...: missing required member" in the 2026-11-28 game test.
    write(et / "non_treasure.json", {"replace": False, "values": [optional(f"{NS}:reaper")]})


def loot():
    lt = DATA / NS / "loot_table" / "blocks"
    for b in BLOCKS:
        if b in ("formed_block", "displacer_portal", "eclipse_crystal", "eclipse_crystal_part"):
            write(lt / f"{b}.json", {"type": "minecraft:block", "pools": []})
            continue
        if b.endswith("_ore"):
            write(lt / f"{b}.json", {"type": "minecraft:block", "pools": [{"rolls": 1, "entries": [{"type": "minecraft:alternatives", "children": [
                # 26.3 loot: one "condition" (a predicate reference or a typed object), "modifier" lists, "type" keys.
                {"type": "minecraft:item", "name": f"{NS}:{b}", "condition": "minecraft:tool/can_silk_touch"},
                {"type": "minecraft:item", "name": f"{NS}:solarium_dust", "modifier": [
                    {"type": "minecraft:set_count", "count": {"type": "minecraft:uniform", "min": 2.0, "max": 4.0}},
                    {"type": "minecraft:apply_bonus", "enchantment": "minecraft:fortune", "formula": "minecraft:uniform_bonus_count", "parameters": {"bonusMultiplier": 1}},
                    {"type": "minecraft:explosion_decay"}]}]}]}]})
            continue
        # Nodes, the grinder: the block entity's saved state rides on the item (copied in code, src/game/drops.rs).
        write(lt / f"{b}.json", {"type": "minecraft:block", "pools": [{"rolls": 1, "entries": [{"type": "minecraft:item", "name": f"{NS}:{b}"}],
                                                                      "condition": {"type": "minecraft:survives_explosion"}}]})


def worldgen():
    wg = DATA / NS / "worldgen"
    ores = [
        ("solarium_ore", [("#minecraft:stone_ore_replaceables", "solarium_ore"), ("#minecraft:deepslate_ore_replaceables", "deepslate_solarium_ore")],
         8, [{"type": "minecraft:rarity_filter", "chance": 10}, {"type": "minecraft:in_square"},
             {"type": "minecraft:height_range", "height": {"type": "minecraft:uniform", "min_inclusive": {"absolute": -64}, "max_inclusive": {"absolute": -48}}},
             {"type": "minecraft:biome"}], "#minecraft:is_overworld"),
        ("nether_solarium_ore", [("#minecraft:base_stone_nether", "nether_solarium_ore")], 32,
         [{"type": "minecraft:rarity_filter", "chance": 30}, {"type": "minecraft:in_square"},
          {"type": "minecraft:height_range", "height": {"type": "minecraft:uniform", "min_inclusive": {"absolute": 4}, "max_inclusive": {"absolute": 16}}},
          {"type": "minecraft:biome"}], "#minecraft:is_nether"),
        ("end_solarium_ore", [(f"#{NS}:end_base_stone", "end_solarium_ore")], 8,
         [{"type": "minecraft:count", "count": 3}, {"type": "minecraft:in_square"},
          {"type": "minecraft:height_range", "height": {"type": "minecraft:uniform", "min_inclusive": {"absolute": 0}, "max_inclusive": {"absolute": 70}}},
          {"type": "minecraft:biome"}], "#minecraft:is_end"),
    ]
    for name, targets, size, placement, biomes in ores:
        tg = []
        for target, state in targets:
            if target.startswith("#"):
                tg.append({"target": {"predicate_type": "minecraft:tag_match", "tag": target[1:]}, "state": f"{NS}:{state}"})
            else:
                tg.append({"target": {"predicate_type": "minecraft:block_match", "block": target}, "state": f"{NS}:{state}"})
        # 26.3: `worldgen/feature`, the ore settings at the top level, the state as a block id.
        write(wg / "feature" / f"{name}.json", {"type": "minecraft:ore", "size": size, "discard_chance_on_air_exposure": 0.0, "targets": tg})
        write(wg / "placed_feature" / f"{name}.json", {"feature": f"{NS}:{name}", "placement": placement})
        # Sunrise reads NeoForge biome modifiers (`data/<ns>/neoforge/biome_modifier/`): the ore goes into its biomes'
        # underground ores step.
        write(DATA / NS / "neoforge" / "biome_modifier" / f"{name}.json",
              {"type": "neoforge:add_features", "biomes": biomes, "features": f"{NS}:{name}", "step": "underground_ores"})
    # The Eclipse Isle (09 "The isle"): our own feature types (src/game/isle.rs), once per End chunk. `isle_cell`
    # passes only chunks near an isle centre (and hands the world seed to the isle's noise). The isle is built at the
    # raw-generation step; the clean-up at the last step removes the chorus and gateways the vanilla End biomes
    # placed on it (the biome itself is not forced, MISSING-APIS).
    for name, step in [("eclipse_isle", "raw_generation"), ("eclipse_isle_cleanup", "top_layer_modification")]:
        write(wg / "feature" / f"{name}.json", {"type": f"{NS}:{name}"})
        write(wg / "placed_feature" / f"{name}.json", {"feature": f"{NS}:{name}", "placement": [{"type": f"{NS}:isle_cell"}]})
        write(DATA / NS / "neoforge" / "biome_modifier" / f"{name}.json",
              {"type": "neoforge:add_features", "biomes": "#minecraft:is_end", "features": f"{NS}:{name}", "step": step})
    # End comets (01 "World generation"; cfg endCometsEnabled): our own feature type (src/game/isle.rs), tried in 1 of
    # 60 End chunks; the feature itself keeps to the outer End, off the isles, in empty space (logic/comet.rs).
    write(wg / "feature" / "end_comet.json", {"type": f"{NS}:end_comet"})
    write(wg / "placed_feature" / "end_comet.json", {"feature": f"{NS}:end_comet", "placement": [
        {"type": "minecraft:rarity_filter", "chance": 60}, {"type": "minecraft:in_square"}, {"type": "minecraft:biome"}]})
    write(DATA / NS / "neoforge" / "biome_modifier" / "end_comet.json",
          {"type": "neoforge:add_features", "biomes": "#minecraft:is_end", "features": f"{NS}:end_comet", "step": "local_modifications"})


# ---------------------------------------------------------------------------------------------------------------
# Recipes from recipes.md
# ---------------------------------------------------------------------------------------------------------------
WORD_TAGS = {"solarium ingot": "#c:ingots/solarium", "radiant solarium ingot": "#c:ingots/radiant_solarium",
             "solarium nugget": "#c:nuggets/solarium", "radiant solarium nugget": "#c:nuggets/radiant_solarium",
             "solarium block": "#c:storage_blocks/solarium", "radiant solarium block": "#c:storage_blocks/radiant_solarium",
             "solarium dust": "#c:dusts/solarium", "radiant solarium dust": "#c:dusts/radiant_solarium",
             "any solarium ore": "#c:ores/solarium"}
SKIPPED = []
POTION_FALLBACKS = []


def ingredient(text):
    """One ingredient phrase -> (ingredient json value, ok). Records the c: tags it uses."""
    t = text.strip()
    m = re.match(r"(splash_potion|potion) \(([^)]*)\)", t)
    if m:
        kind, potion = m.groups()
        pid = potion.replace(" ", "_")
        POTION_FALLBACKS.append(f"minecraft:{kind} ({pid})")
        # The exact potion: NeoForge's component ingredient, which Sunrise reads.
        return {"type": "neoforge:components", "items": f"minecraft:{kind}",
                "components": {"minecraft:potion_contents": {"potion": f"minecraft:{pid}"}}}, True
    if t.startswith("tag #"):
        tag = t[5:]
        if tag.startswith("c:"):
            if tag[2:] not in C_TAGS:
                raise SystemExit(f"unknown c: tag {tag}")
            USED_C_TAGS.add(tag[2:])
        return "#" + tag, True
    m = re.fullmatch(r"`([a-z_]+:[a-z_]+)`", t)
    if m:
        i = m.group(1)
        if i.startswith(NS + ":") and i.split(":")[1] not in M1_IDS:
            return i, False
        return i, True
    if t in WORD_TAGS:
        return WORD_TAGS[t], True
    if re.fullmatch(r"[a-z_]+", t):
        return f"minecraft:{t}", True
    raise SystemExit(f"cannot read ingredient {t!r}")


def counted(text):
    m = re.match(r"(\d+)x (.*)", text.strip())
    return (int(m.group(1)), m.group(2)) if m else (1, text.strip())


def recipes():
    rd = DATA / NS / "recipe"
    section = None
    n = 0
    for line in (SPEC / "recipes.md").read_text(encoding="utf-8").splitlines():
        if line.startswith("#### "):
            section = line[5:].strip()
            continue
        if not line.startswith("| ") or line.startswith("| Result") or line.startswith("|---"):
            continue
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        count, res = counted(cells[0])
        m_res = re.fullmatch(r"`([a-z_]+:[a-z_]+)`", res)
        if not m_res:
            # A row described in words (the steady spawner made in world from a spawner and a core, 01/11): no
            # recipe file; the game code does it.
            SKIPPED.append(f"{section}: {res[:60]} (not a crafting recipe)")
            continue
        rid = m_res.group(1)
        name = rid.split(":")[1]
        if name not in M1_IDS:
            SKIPPED.append(f"{section}: {rid} (result not in M1)")
            continue
        ok = True
        if section.startswith("Fusion"):
            ccount, cat = counted(cells[1])
            cat_ing, good = ingredient(cat); ok &= good
            inj = re.sub(r"\s*\(\d+ total\)\s*$", "", cells[2])
            ings = []
            for part in [p.strip() for p in inj.split(", ")]:
                c, what = counted(part)
                ing, good = ingredient(what); ok &= good
                ings += [{"ingredient": ing}] * c
            tier = cells[3].lower()
            energy = int(cells[4].replace(",", ""))
            out = {"type": f"{NS}:fusion_crafting", "result": {"id": rid, "count": count},
                   "catalyst": {"ingredient": cat_ing, "count": ccount}, "ingredients": ings, "tier": tier, "energy": energy}
        elif section.startswith("Shaped"):
            grid = cells[1].strip("`").split(" / ")
            key = {}
            for part in cells[2].split("; "):
                k, v = part.split(" = ", 1)
                ing, good = ingredient(v); ok &= good
                key[k.strip()] = ing
            pattern = [row.replace(".", " ") for row in grid]
            # Trim empty rows/columns as vanilla patterns do.
            while pattern and not pattern[0].strip():
                pattern.pop(0)
            while pattern and not pattern[-1].strip():
                pattern.pop()
            left = min(len(r) - len(r.lstrip()) for r in pattern)
            right = max(len(r.rstrip()) for r in pattern)
            pattern = [r[left:right] for r in pattern]
            out = {"type": "minecraft:crafting_shaped", "category": "misc", "pattern": pattern, "key": key,
                   "result": {"id": rid, "count": count}}
        else:
            kind = cells[1]
            if kind == "smelting":
                m = re.match(r"(.*), (\d+) ticks, ([\d.]+) xp", cells[2])
                ing, good = ingredient(m.group(1)); ok &= good
                out = {"type": "minecraft:smelting", "category": "misc", "ingredient": ing, "cookingtime": int(m.group(2)),
                       "experience": float(m.group(3)), "result": {"id": rid, "count": count}}
            elif kind == "shapeless":
                ings = []
                for part in cells[2].split(" + "):
                    ing, good = ingredient(part); ok &= good
                    ings.append(ing)
                out = {"type": "minecraft:crafting_shapeless", "category": "misc", "ingredients": ings, "result": {"id": rid, "count": count}}
            else:
                raise SystemExit(f"unknown recipe kind {kind}")
        if not ok:
            SKIPPED.append(f"{section}: {rid} (an input is not in M1)")
            continue
        group = section.split("(")[-1].rstrip(")")
        base = name
        k = 1
        while (rd / group / f"{base}.json").exists():
            k += 1
            base = f"{name}_{k}"
        write(rd / group / f"{base}.json", out)
        n += 1
    return n


def vault_layouts():
    """The 8 shell layouts of 03-energy-vault.md as plain text the mod parses (src/logic/vault_layouts.txt)."""
    text = (SPEC / "03-energy-vault.md").read_text(encoding="utf-8")
    out = []
    for m in re.finditer(r"### Tier (\d)[^\n]*\n+```\n(.*?)```", text, re.S):
        out.append(f"tier {m.group(1)}\n{m.group(2).strip()}\n")
    assert len(out) == 8, len(out)
    body = "\n".join(out)
    rs = ("//! Generated by tools/make_content.py from spec/03-energy-vault.md: the 8 shell layouts. Do not edit.\n\n"
          f"pub const LAYOUTS: &str = r#\"\n{body}\"#;\n")
    (MOD / "src" / "logic" / "vault_layouts.rs").write_text(rs, encoding="utf-8", newline="\n")
    txt = MOD / "src" / "logic" / "vault_layouts.txt"
    if txt.exists():
        txt.unlink()


def sleep_blockstates():
    """Every variant of a sleeping block (`SLEEPERS`) names both `sleep` values with the same model: the property never
    changes the look."""
    for b in SLEEPERS:
        f = ASSETS / "blockstates" / f"{b}.json"
        d = json.loads(f.read_text(encoding="utf-8"))
        variants = d.get("variants")
        assert isinstance(variants, dict), b
        d["variants"] = {(f"{key},sleep={v}" if key else f"sleep={v}"): model for key, model in variants.items()
                         for v in ["false", "true"]}
        write(f, d)


def main():
    for d in [MOD / "assets", DATA]:
        if d.exists():
            shutil.rmtree(d)
    art = copy_art()
    # Our own shaders (vault_fx.rs), kept in tools/static/shaders.
    shutil.copytree(MOD / "tools" / "static" / "shaders", ASSETS / "shaders", dirs_exist_ok=True)
    shutil.copytree(MOD / "tools" / "static" / "particles", ASSETS / "particles", dirs_exist_ok=True)
    # The field guide (GuideME reads assets/<ns>/ae2guide; pages are hand-written in tools/static/ae2guide).
    shutil.copytree(MOD / "tools" / "static" / "ae2guide", ASSETS / "ae2guide", dirs_exist_ok=True)
    # Our own config-screen button icons (tools/make_config_icons.py; assets/ is rebuilt from scratch each run).
    import make_config_icons
    make_config_icons.main()
    models()
    m3_devices.after_models(ASSETS, write, MOD)
    m3_storage.after_models(ASSETS, write)
    declarations()
    lang()
    n = recipes()
    tags()
    loot()
    worldgen()
    vault_layouts()
    m3_storage.finish(ASSETS, DATA, write)
    sleep_blockstates()
    (MOD / "tools" / "skipped-recipes.txt").write_text("\n".join(SKIPPED) + "\n", encoding="utf-8")
    print(f"art files {art}, blocks {len(BLOCKS)}, items {len(ITEMS)}, recipes {n}, skipped {len(SKIPPED)}, "
          f"potion ingredients {len(POTION_FALLBACKS)}")


if __name__ == "__main__":
    main()
