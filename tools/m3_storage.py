"""M3 storage and spawning blocks for make_content.py (11-misc-items.md, 13, 14-visuals.md "M3 blocks"): the steady
spawner, the solarium chest, the enchant extractor and the placed item. Block declarations, our own models (the chest
built to 14's sizes over the copied 64 x 64 chest texture), the menus, our own empty-slot icons and the en_us text
(our own words)."""
import json

NS = "sunnyevolution"
FACES = ["down", "up", "north", "south", "west", "east"]
DIRS6 = ["down", "up", "north", "south", "west", "east"]
ROT4 = {"north": 0, "east": 90, "south": 180, "west": 270}
CHEST_COLOUR = 0x640096
# The menu-owned chest window: 260 storage + 5 furnace + energy slot + 9 grid + result (src/logic/chest.rs).
CHEST_SLOTS = 276
CHEST_DATA = 7

NAMES = {
    "steady_spawner": "Steady Spawner", "solarium_chest": "Solarium Chest", "enchant_extractor": "Enchant Extractor",
    "placed_item": "Placed Item",
}

LANG = {
    f"tooltip.{NS}.spawner.tier": "Tier: %1$s",
    f"tooltip.{NS}.spawner.tier.solarium": "Solarium",
    f"tooltip.{NS}.spawner.tier.corona": "Corona",
    f"tooltip.{NS}.spawner.tier.radiant": "Radiant",
    f"tooltip.{NS}.spawner.tier.eclipse": "Eclipse",
    f"tooltip.{NS}.spawner.soul": "Soul: %1$s",
    f"msg.{NS}.extractor.levels": "Taking this enchantment costs %1$s levels",
    f"gui.{NS}.extractor.level": "Level: %1$s",
    f"gui.{NS}.extractor.cost": "Cost: %1$s levels",
    f"gui.{NS}.chest.crafting": "Crafting",
    f"gui.{NS}.chest.colour": "Colour",
    f"gui.{NS}.chest.energy": "Stored energy",
    f"gui.{NS}.chest.power": "Furnace power: %1$s%%",
    f"gui.{NS}.chest.progress": "Smelting: %1$s%%",
    f"gui.{NS}.chest.blocked": "Waiting for room in the storage",
    f"gui.{NS}.chest.feed.off": "Auto-feed: off",
    f"gui.{NS}.chest.feed.off.tip": "The furnace only smelts what you put in it.",
    f"gui.{NS}.chest.feed.all": "Auto-feed: everything",
    f"gui.{NS}.chest.feed.all.tip": "Anything smeltable in the storage is moved in, empty furnace slots included.",
    f"gui.{NS}.chest.feed.filtered": "Auto-feed: filtered",
    f"gui.{NS}.chest.feed.filtered.tip": "Only tops up furnace slots that already hold an item, with that same item.",
    f"gui.{NS}.chest.feed.sticky": "Auto-feed: filtered, keep one",
    f"gui.{NS}.chest.feed.sticky.tip": "As filtered, and the last item in each furnace slot stays there as its filter.",
    f"gui.{NS}.chest.redstone.always": "Always active",
    f"gui.{NS}.chest.redstone.with_signal": "Active with a redstone signal",
    f"gui.{NS}.chest.redstone.without_signal": "Active without a redstone signal",
    f"gui.{NS}.theme": "Dark / light theme",
    f"key.{NS}.place_item": "Place Held Item",
}


def declare(block):
    """The four blocks (11 "Common rules"): the spawner is a machine block (3 / 8), the chest and extractor hardened
    (20 / 600); all non-full. The placed item (5 / 12) has no item and no drops of its own; its block entity publishes
    its shapes."""
    block("steady_spawner", "minecraft:iron_block", 3.0, 8.0, occludes=False)
    block("solarium_chest", "minecraft:iron_block", 20.0, 600.0, occludes=False, render_shape="INVISIBLE",
          state_properties={"facing": {"type": "enum", "values": ["north", "south", "west", "east"]}},
          default_state={"facing": "north"},
          shapes={"default": [[0.0625, 0.0, 0.0625, 0.9375, 0.875, 0.9375]]})
    block("enchant_extractor", "minecraft:iron_block", 20.0, 600.0, occludes=False,
          shapes={"default": [[0.0, 0.0, 0.0, 1.0, 0.75, 1.0]]})
    block("placed_item", "minecraft:glass", 5.0, 12.0, False, sounds="minecraft:stone", occludes=False,
          render_shape="INVISIBLE", no_item=True,
          state_properties={"support": {"type": "enum", "values": DIRS6}}, default_state={"support": "down"},
          shapes={"default": [[0.4, 0.0, 0.4, 0.6, 0.00625, 0.6]]}, collision_shapes={"default": []})


def tex(path):
    return f"{NS}:{path}"


def chest_boxes():
    """The chest model (14): base 14 x 10 x 14 at (1, 0, 1), lid 14 x 5 x 14 on it (y 9), a 2 x 4 x 1 lock on the
    lid's front; UVs from the vanilla single-chest layout of the 64 x 64 sheet (sixteenths: pixels / 4)."""
    def uvs(u, v, w, h, d):
        s = lambda a, b, c, e: [a / 4, b / 4, c / 4, e / 4]
        return {"down": s(u + d + w, v, u + d + 2 * w, v + d), "up": s(u + d, v, u + d + w, v + d),
                "north": s(u + d, v + d, u + d + w, v + d + h), "south": s(u + 2 * d + w, v + d, u + 2 * d + 2 * w, v + d + h),
                "west": s(u, v + d, u + d, v + d + h), "east": s(u + d + w, v + d, u + 2 * d + w, v + d + h)}
    out = []
    for fr, to, uv in [([1, 0, 1], [15, 10, 15], uvs(0, 19, 14, 10, 14)), ([1, 9, 1], [15, 14, 15], uvs(0, 0, 14, 5, 14)),
                       ([7, 7, 0], [9, 11, 1], uvs(0, 0, 2, 4, 1))]:
        out.append({"from": fr, "to": to, "faces": {f: {"texture": "#t", "uv": uv[f], "tintindex": 0} for f in FACES}})
    return out


def slot_icons(assets):
    """Our own empty-slot icons (GUI sprites): a book and an energy bolt, pale grey like vanilla's."""
    from PIL import Image, ImageDraw
    folder = assets / "textures" / "gui" / "sprites" / "container" / "slot"
    folder.mkdir(parents=True, exist_ok=True)
    grey, dark = (139, 139, 139, 255), (98, 98, 98, 255)
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0)); dr = ImageDraw.Draw(im)
    dr.rectangle([3, 2, 12, 13], fill=grey)
    dr.rectangle([4, 3, 4, 12], fill=dark)
    dr.line([6, 5, 10, 5], fill=dark); dr.line([6, 7, 10, 7], fill=dark)
    im.save(folder / "book.png")
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0)); dr = ImageDraw.Draw(im)
    dr.polygon([(9, 1), (4, 9), (8, 9), (6, 15), (12, 6), (8, 6), (10, 1)], fill=grey)
    im.save(folder / "energy.png")


def after_models(assets, write):
    """Block models, block states and item definitions of the four blocks (the plain loop in models() wrote the
    defaults first)."""
    m = assets / "models" / "block"
    bs = assets / "blockstates"
    items = assets / "items"
    # Steady spawner: a cage like a vanilla spawner (cutout); the block entity draws the mob and the core.
    write(m / "steady_spawner.json", {"parent": "minecraft:block/cube_all", "render_type": "minecraft:cutout",
                                      "textures": {"all": tex("block/steady_spawner")}})
    write(bs / "steady_spawner.json", {"variants": {"": {"model": f"{NS}:block/steady_spawner"}}})
    # Solarium chest: drawn by its block entity in the world; this model is the item and the break particles.
    t = tex("block/solarium_chest")
    write(m / "solarium_chest.json", {"parent": "minecraft:block/block", "textures": {"particle": t, "t": t},
                                      "elements": chest_boxes()})
    write(bs / "solarium_chest.json", {"variants": {
        f"facing={f}": {"model": f"{NS}:block/solarium_chest", "y": r} for f, r in ROT4.items()}})
    write(items / "solarium_chest.json", {"model": {"type": "minecraft:model", "model": f"{NS}:block/solarium_chest",
                                                    "tints": [{"type": "minecraft:dye", "default": -(0x1000000 - CHEST_COLOUR)}]}})
    # Enchant extractor: 12/16 tall, top / side / bottom textures.
    side = tex("block/enchant_extractor_side")
    write(m / "enchant_extractor.json", {"parent": "minecraft:block/block", "textures": {
        "particle": side, "top": tex("block/enchant_extractor_top"), "side": side, "bottom": tex("block/enchant_extractor_bottom")},
        "elements": [{"from": [0, 0, 0], "to": [16, 12, 16], "faces": {
            "down": {"texture": "#bottom", "cullface": "down"}, "up": {"texture": "#top"},
            **{f: {"texture": "#side", "uv": [0, 4, 16, 16], "cullface": f} for f in ["north", "south", "west", "east"]}}}]})
    write(bs / "enchant_extractor.json", {"variants": {"": {"model": f"{NS}:block/enchant_extractor"}}})
    # Placed item: drawn by its block entity; the model only names the break particles.
    write(m / "placed_item.json", {"textures": {"particle": "minecraft:block/glass"}, "elements": []})
    write(bs / "placed_item.json", {"variants": {f"support={d}": {"model": f"{NS}:block/placed_item"} for d in DIRS6}})
    slot_icons(assets)


def finish(assets, data, write):
    """After declarations, loot and tags: the menus, the placed item's published shapes and empty loot, and the
    spawner in the wither / dragon immune tags (mobs cannot break it)."""
    menus = data / NS / "sunrise" / "menu"
    # The last slot is the crafting result: take only (11; shift-clicks are routed by the chest's menu_clicked).
    write(menus / "solarium_chest.json", {"slots": CHEST_SLOTS, "data_slots": CHEST_DATA, "owned_slots": [64] * CHEST_SLOTS,
                                          "results": [CHEST_SLOTS - 1]})
    write(menus / "enchant_extractor.json", {"slots": 3, "data_slots": 0, "results": [2], "player_equipment": True})
    decl = data / NS / "sunrise" / "block" / "placed_item.json"
    d = json.loads(decl.read_text(encoding="utf-8"))
    d["shapes_from_block_entity"] = True
    write(decl, d)
    write(data / NS / "loot_table" / "blocks" / "placed_item.json", {"type": "minecraft:block", "pools": []})
    bt = data / "minecraft" / "tags" / "block"
    for tag in ["wither_immune", "dragon_immune"]:
        f = bt / f"{tag}.json"
        t = json.loads(f.read_text(encoding="utf-8"))
        if f"{NS}:steady_spawner" not in t["values"]:
            t["values"].append(f"{NS}:steady_spawner")
        write(f, t)
