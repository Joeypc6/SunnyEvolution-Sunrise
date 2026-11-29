"""M3 devices for make_content.py (11-misc-items.md, 14-visuals.md "M3 blocks"): the entity sensors, flow gates, rain
sensor, signal dial, sky controller, charging station and particle emitter / creative source updates. Block
declarations, our own models (built from the copied textures' layouts), generated face textures for the flow gates,
the menus and the en_us text (our own words)."""
from pathlib import Path

NS = "sunnyevolution"
ROT6 = {"down": (180, 0), "up": (0, 0), "north": (90, 0), "south": (90, 180), "west": (90, 270), "east": (90, 90)}
FACING6 = {"facing": {"type": "enum", "values": ["down", "up", "north", "south", "west", "east"]}}
POWER = {"power": {"type": "enum", "values": [str(i) for i in range(16)]}}
FACES = ["down", "up", "north", "south", "west", "east"]

NAMES = {
    "entity_sensor": "Entity Sensor", "advanced_entity_sensor": "Advanced Entity Sensor",
    "energy_flow_gate": "Energy Flow Gate", "fluid_flow_gate": "Fluid Flow Gate", "rain_sensor": "Rain Sensor",
    "signal_dial": "Signal Dial", "sky_controller": "Sky Controller", "charging_station": "Charging Station",
}

# (menu, container slots, data slots)
MENUS = [("entity_sensor", 0, 16), ("advanced_entity_sensor", 0, 16), ("energy_flow_gate", 0, 16),
         ("fluid_flow_gate", 0, 16), ("sky_controller", 0, 16), ("charging_station", 4, 48)]

LANG = {
    f"gui.{NS}.charger.balance_tip": "Sequential: energy coming in fills the holders in turn (N, E, S, W). Balanced: each holder takes at most a quarter of it.",
    f"gui.{NS}.charger.balanced": "Balanced",
    f"gui.{NS}.charger.sequential": "Sequential",
    f"gui.{NS}.charger.mode.charge": "Charge",
    f"gui.{NS}.charger.mode.discharge": "Discharge",
    f"gui.{NS}.charger.mode.buffer": "Buffer",
    f"gui.{NS}.charger.mode.disabled": "Disabled",
    f"gui.{NS}.charger.mode_tip.charge": "Fills the item with energy from the blocks above and below, and from discharging and buffer holders. Automation can take it out once full.",
    f"gui.{NS}.charger.mode_tip.discharge": "Empties the item into the blocks below and above, then into charging and buffer holders. Automation can take it out once empty.",
    f"gui.{NS}.charger.mode_tip.buffer": "Takes energy in and gives it out: from above and below and discharging holders, to below and above and charging holders.",
    f"gui.{NS}.charger.mode_tip.disabled": "Nothing moves in or out of this holder, and automation cannot reach it.",
    f"gui.{NS}.energy.shift": "Hold Shift for the exact numbers",
    f"gui.{NS}.energy.stored": "%1$s / %2$s E",
    f"gui.{NS}.flow_gate.apply": "Apply",
    f"gui.{NS}.flow_gate.e": "E/t",
    f"gui.{NS}.flow_gate.flow": "Flow: %1$s %2$s",
    f"gui.{NS}.flow_gate.flow_tip": "The flow moves between the low and high values as the redstone signal goes from 0 to 15",
    f"gui.{NS}.flow_gate.high": "Signal high",
    f"gui.{NS}.flow_gate.low": "Signal low",
    f"gui.{NS}.flow_gate.mb": "mB/t",
    f"gui.{NS}.grinder.kind.item": "Item",
    f"gui.{NS}.sensor.any_item": "Any item",
    f"gui.{NS}.sensor.blocks_only": "Blocks only",
    f"gui.{NS}.sensor.items_only": "Items only",
    f"gui.{NS}.sensor.constant": "Constant",
    f"gui.{NS}.sensor.count_tip": "On: the stack size must equal the sample's",
    f"gui.{NS}.sensor.ghost_tip": "Click with an item to match it; click with an empty hand to clear",
    f"gui.{NS}.sensor.ignore_components": "Ignore data",
    f"gui.{NS}.sensor.ignore_tip": "Off: the item's data (name, enchantments...) must match the sample",
    f"gui.{NS}.sensor.kind_tip": "With no sample and no tag: which dropped items count",
    f"gui.{NS}.sensor.match_count": "Match count",
    f"gui.{NS}.sensor.range": "Range",
    f"gui.{NS}.sensor.min": "Min",
    f"gui.{NS}.sensor.max": "Max",
    f"gui.{NS}.sensor.rate": "Rate",
    f"gui.{NS}.sensor.mode": "Mode",
    f"gui.{NS}.sensor.range_tip": "How far it looks, in blocks. A larger range costs more energy per scan.",
    f"gui.{NS}.sensor.min_tip": "Entities needed for a signal of 1",
    f"gui.{NS}.sensor.max_tip": "Entities needed for a signal of 15",
    f"gui.{NS}.sensor.rate_tip": "Ticks between scans",
    f"gui.{NS}.sensor.mode_tip": "Pulse: a 2-tick pulse after each scan. Constant: the signal stays until the next scan.",
    f"gui.{NS}.sensor.pulse": "Pulse",
    f"gui.{NS}.sensor.signal": "Signal: %1$s",
    f"gui.{NS}.sensor.tag_field_tip": "Item tag id, for example minecraft:logs",
    f"gui.{NS}.sensor.tag_mode": "Tag",
    f"gui.{NS}.sensor.tag_tip": "Match an item tag (typed below) instead of the sample",
    f"gui.{NS}.sky.redstone_action": "Redstone starts:",
    f"gui.{NS}.sky.redstone_tip": "Configure redstone: the action a redstone signal starts",
    f"gui.{NS}.sky.set_weather": "Set weather",
    f"gui.{NS}.sky.skip_to": "Skip to",
    f"gui.{NS}.sky.status.ready": "Ready",
    f"gui.{NS}.sky.status.skipping": "Skipping time...",
    f"gui.{NS}.sky.status.weather": "Changing the weather...",
    f"gui.{NS}.sky.status.winding_down": "Winding down...",
    f"gui.{NS}.sky.time": "Time",
    f"gui.{NS}.sky.weather": "Weather",
    f"gui.{NS}.sky.clear": "Clear skies",
    f"gui.{NS}.sky.rain": "Rain",
    f"gui.{NS}.sky.storm": "Storm",
    f"gui.{NS}.sky.sunrise": "Sunrise",
    f"gui.{NS}.sky.noon": "Noon",
    f"gui.{NS}.sky.sunset": "Sunset",
    f"gui.{NS}.sky.moonrise": "Moonrise",
    f"gui.{NS}.sky.midnight": "Midnight",
    f"gui.{NS}.sky.moonset": "Moonset",
    f"gui.{NS}.sky.skip24": "Skip 24 hours",
    f"gui.{NS}.sky.stop": "Stop",
    f"msg.{NS}.creative_source.rate": "Rate: %1$s E/t",
    f"msg.{NS}.creative_source.unlimited": "Rate: unlimited",
    f"msg.{NS}.signal_dial.strength": "Signal strength: %1$s",
    f"msg.{NS}.sky.already_raining": "It is already raining.",
    f"msg.{NS}.sky.already_storming": "It is already storming.",
    f"msg.{NS}.sky.busy": "The sky controller is busy, please wait.",
    f"msg.{NS}.sky.not_enough": "Not enough energy (%1$s E needed).",
    f"msg.{NS}.sky.not_skipping": "There is no time skip to stop.",
    f"msg.{NS}.sky.nothing_to_clear": "There is no rain to clear.",
}


def declare(block):
    """The blocks (11 "Common rules"): machine 3 / 8, hardened 20 / 600, rain sensor and dial 1.5 / 6 (stone sounds);
    all need a pickaxe for their drops and none but the creative source and the particle emitter cull neighbours."""
    plate = {"default": [[1 / 16, 0.0, 1 / 16, 15 / 16, 2 / 16, 15 / 16]]}
    for b in ["entity_sensor", "advanced_entity_sensor"]:
        block(b, "minecraft:iron_block", 3.0, 8.0, occludes=False, state_properties=POWER, default_state={"power": "0"},
              shapes=plate)
    for b in ["energy_flow_gate", "fluid_flow_gate"]:
        block(b, "minecraft:iron_block", 20.0, 600.0, occludes=False, state_properties=FACING6,
              default_state={"facing": "north"})
    block("rain_sensor", "minecraft:stone", 1.5, 6.0, sounds="minecraft:stone", occludes=False,
          state_properties={"active": {"type": "boolean"}}, default_state={"active": "false"},
          shapes={"default": [[0.0, 0.0, 0.0, 1.0, 1 / 16, 1.0]]})
    t = 1 / 16
    block("signal_dial", "minecraft:stone", 1.5, 6.0, sounds="minecraft:stone", occludes=False,
          state_properties={**FACING6, **POWER}, default_state={"facing": "up", "power": "0"},
          shapes={"properties": ["facing"], "values": {
              "up": [[t, 0.0, t, 1 - t, t, 1 - t]], "down": [[t, 1 - t, t, 1 - t, 1.0, 1 - t]],
              "north": [[t, t, 1 - t, 1 - t, 1 - t, 1.0]], "south": [[t, t, 0.0, 1 - t, 1 - t, t]],
              "west": [[1 - t, t, t, 1.0, 1 - t, 1 - t]], "east": [[0.0, t, t, t, 1 - t, 1 - t]]}},
          collision_shapes={"default": []})
    block("sky_controller", "minecraft:iron_block", 20.0, 600.0, occludes=False,
          shapes={"default": [[1 / 16, 0.0, 1 / 16, 15 / 16, 8.5 / 16, 15 / 16]]})
    i = 0.5 / 16
    block("charging_station", "minecraft:iron_block", 3.0, 8.0, occludes=False,
          shapes={"default": [[i, i, i, 1 - i, 1 - i, 1 - i]]})


def tex(path):
    return f"{NS}:{path}"


def box(f, t, faces, cull=False):
    return {"from": f, "to": t, "faces": {d: dict(v, **({"cullface": d} if cull else {})) for d, v in faces.items()}}


def flow_gate_textures(assets):
    """Our own face textures for the gates from the copied sheets (`flow_gate.png` layout): a dark metal face with a
    lighter rim; the sides carry the sheet's arrow (red: energy, blue: fluid) pointing to the front; the front its
    orange output square, the back its blue input square."""
    from PIL import Image
    out = assets / "textures" / "block" / "generated"
    out.mkdir(parents=True, exist_ok=True)
    for kind in ["energy", "fluid"]:
        sheet = Image.open(assets / "textures" / "block" / f"{kind}_flow_gate.png").convert("RGBA")
        tile = sheet.crop((0, 26, 12, 32))
        base = Image.new("RGBA", (16, 16))
        for y in range(0, 16, 6):
            for x in range(0, 16, 12):
                base.paste(tile, (x, y))
        rim = sheet.getpixel((15, 20))
        dark = sheet.getpixel((23, 4))
        for k in range(16):
            for (x, y) in [(k, 0), (k, 15), (0, k), (15, k)]:
                base.putpixel((x, y), rim)
            for (x, y) in [(k, 1), (k, 14), (1, k), (14, k)]:
                if 1 <= k <= 14:
                    base.putpixel((x, y), dark)
        side = base.copy()
        arrow = sheet.crop((1, 12, 11, 26))
        side.paste(arrow, (3, 1), arrow)
        side.save(out / f"{kind}_flow_gate_side.png")
        for name, crop in [("front", (9, 1, 15, 7)), ("back", (1, 1, 7, 7))]:
            face = base.copy()
            sq = sheet.crop(crop).resize((8, 8), Image.NEAREST)
            face.paste(sq, (4, 4))
            face.save(out / f"{kind}_flow_gate_{name}.png")


def models(m, assets, write):
    bs = assets / "blockstates"
    full = lambda uv, t="#t": {"texture": t, "uv": uv}
    # Entity sensors: the plate (the head is drawn by the block entity; the item model has it too).
    for b in ["entity_sensor", "advanced_entity_sensor"]:
        top = full([0, 0, 12, 12])
        side = full([0, 10, 12, 12])
        plate = box([1, 0, 1], [15, 2, 15], {"down": top, "up": top, "north": side, "south": side, "west": side, "east": side})
        write(m / f"{b}.json", {"parent": "minecraft:block/block", "textures": {"particle": tex(f"block/{b}"), "t": tex(f"block/{b}")},
                                "elements": [plate]})
        dark = full([1, 1, 11, 11])
        head = box([5.5, 9, 5.5], [10.5, 14, 10.5], {"down": dark, "up": dark, "north": dark, "south": full([4, 12, 8, 16]), "west": dark, "east": dark})
        lens = box([6.5, 10, 10.5], [9.5, 13, 11.1], {"south": full([8, 12, 12, 16]), "up": full([0, 12, 4, 16]), "down": full([0, 12, 4, 16]),
                                                      "west": full([0, 12, 4, 16]), "east": full([0, 12, 4, 16])})
        write(m / f"{b}_item.json", {"parent": "minecraft:block/block", "textures": {"particle": tex(f"block/{b}"), "t": tex(f"block/{b}")},
                                     "elements": [plate, head, lens],
                                     "display": {"gui": {"rotation": [30, 225, 0], "translation": [0, 2, 0], "scale": [0.8, 0.8, 0.8]}}})
        write(bs / f"{b}.json", {"variants": {f"power={i}": {"model": f"{NS}:block/{b}"} for i in range(16)}})
    # Flow gates: built facing up (front on top), turned by facing.
    for kind in ["energy", "fluid"]:
        b = f"{kind}_flow_gate"
        g = lambda n: tex(f"block/generated/{kind}_flow_gate_{n}")
        write(m / f"{b}.json", {"parent": "minecraft:block/block", "textures": {"particle": g("side"), "front": g("front"), "back": g("back"), "side": g("side")},
                                "elements": [box([0, 0, 0], [16, 16, 16], {"up": {"texture": "#front"}, "down": {"texture": "#back"},
                                                                           "north": {"texture": "#side"}, "south": {"texture": "#side"},
                                                                           "west": {"texture": "#side"}, "east": {"texture": "#side"}})]})
        write(bs / f"{b}.json", {"variants": {f"facing={f}": {"model": f"{NS}:block/{b}", "x": ROT6[f][0], "y": ROT6[f][1]} for f in ROT6}})
    # Rain sensor: a 1/16 plate, its top lit while active.
    for state in ["inactive", "active"]:
        write(m / f"rain_sensor_{state}.json", {"parent": "minecraft:block/block", "textures": {
            "particle": tex("block/rain_sensor_side"), "top": tex(f"block/rain_sensor_{state}"), "side": tex("block/rain_sensor_side")},
            "elements": [box([0, 0, 0], [16, 1, 16], {"up": {"texture": "#top"}, "down": {"texture": "#side", "cullface": "down"},
                                                      "north": {"texture": "#side", "uv": [0, 15, 16, 16]}, "south": {"texture": "#side", "uv": [0, 15, 16, 16]},
                                                      "west": {"texture": "#side", "uv": [0, 15, 16, 16]}, "east": {"texture": "#side", "uv": [0, 15, 16, 16]}})]})
    write(m / "rain_sensor.json", {"parent": f"{NS}:block/rain_sensor_inactive"})
    write(bs / "rain_sensor.json", {"variants": {"active=false": {"model": f"{NS}:block/rain_sensor_inactive"},
                                                 "active=true": {"model": f"{NS}:block/rain_sensor_active"}}})
    # Signal dial: the plate, and per state the knob turned to its strength (baked: no block entity renderer).
    face = full([0, 2, 14, 16])
    edge = full([0, 1, 14, 2])
    plate = box([1, 0, 1], [15, 1, 15], {"up": face, "down": face, "north": edge, "south": edge, "west": edge, "east": edge})
    write(m / "signal_dial.json", {"parent": "minecraft:block/block", "textures": {"particle": tex("block/signal_dial"), "t": tex("block/signal_dial")},
                                   "elements": [plate]})
    knob = full([2, 4, 6, 8])
    write(m / "signal_dial_item.json", {"parent": "minecraft:block/block", "textures": {"particle": tex("block/signal_dial"), "t": tex("block/signal_dial")},
                                        "elements": [plate, box([5, 1, 5], [11, 2.5, 11], {d: knob for d in FACES}),
                                                     box([7.5, 2.5, 5], [8.5, 2.8, 8], {d: full([0, 0, 1, 1]) for d in FACES})],
                                        "display": {"gui": {"rotation": [30, 225, 0], "translation": [0, 3, 0], "scale": [0.8, 0.8, 0.8]}}})
    for f in ROT6:
        for p in range(16):
            write(m / f"signal_dial_{f}_{p}.json", {"parent": "minecraft:block/block",
                                                    "textures": {"particle": tex("block/signal_dial"), "t": tex("block/signal_dial")},
                                                    "elements": [plate] + dial_knob(f, p, full)})
    write(bs / "signal_dial.json", {"variants": {f"facing={f},power={p}": {"model": f"{NS}:block/signal_dial_{f}_{p}", "x": ROT6[f][0], "y": ROT6[f][1]}
                                                 for f in ROT6 for p in range(16)}})
    # Sky controller: a navy base with a black top and a red centre plate (the copied sheet's three areas).
    navy = full([0, 8, 14, 15])
    write(m / "sky_controller.json", {"parent": "minecraft:block/block", "textures": {"particle": tex("block/sky_controller"), "t": tex("block/sky_controller")},
                                      "elements": [box([1, 0, 1], [15, 7, 15], {"down": full([0, 8, 14, 15]), "up": full([0, 0, 8, 8]),
                                                                                "north": navy, "south": navy, "west": navy, "east": navy}),
                                                   box([4, 7, 4], [12, 8.5, 12], {"up": full([8, 0, 16, 8]), "north": full([8, 0, 16, 1.5]), "south": full([8, 0, 16, 1.5]),
                                                                                  "west": full([8, 0, 16, 1.5]), "east": full([8, 0, 16, 1.5])})]})
    write(bs / "sky_controller.json", {"variants": {"": {"model": f"{NS}:block/sky_controller"}}})
    # Charging station: the cut-out frame (the sheet's top-left 16 x 16) around a core (its two 12 x 12 panels).
    frame = full([0, 0, 8, 8])
    write(m / "charging_station.json", {"parent": "minecraft:block/block", "render_type": "minecraft:cutout",
                                        "textures": {"particle": tex("block/charging_station"), "t": tex("block/charging_station")},
                                        "elements": [box([0.5, 0.5, 0.5], [15.5, 15.5, 15.5], {d: frame for d in FACES}),
                                                     box([2, 2, 2], [14, 14, 14], {"up": full([8, 0, 14, 6]), "down": full([8, 0, 14, 6]),
                                                                                   "north": full([0, 8, 6, 14]), "south": full([0, 8, 6, 14]),
                                                                                   "west": full([0, 8, 6, 14]), "east": full([0, 8, 6, 14])})]})
    write(bs / "charging_station.json", {"variants": {"": {"model": f"{NS}:block/charging_station"}}})


# The in-plane turn (degrees about the plate's normal, right-handed) that brings the blockstate's x/y rotation of the
# facing-up model to the turn the dial's old block entity renderer drew it with: up, down and north draw the same; the
# blockstate's y turn spins the plate of south, west and east by 180, -90 and 90 degrees against it.
DIAL_TURN = {"up": 0, "down": 0, "north": 0, "south": 8, "west": -4, "east": 4}


def dial_knob(facing, power, full):
    """The knob and its pointer, as the renderer drew them: a 6 x 1.5 x 6 knob turned -22.5 degrees per strength step
    about the plate normal, and a 1 x 0.3 x 3 pointer from the centre to the knob's edge in the strength's colour
    (the dial texture's top row), full bright. A turn of k x 22.5 degrees is a quarter-turn multiple q baked into the
    boxes (the knob is square, the pointer is moved) and an element rotation of -22.5 / 0 / 22.5 / 45 degrees."""
    k = (DIAL_TURN[facing] - power) % 16
    q = (k + 1) // 4
    r = k - 4 * q

    def quarter(lo, hi):
        """Turn a box q quarter turns (right-handed about y) about the plate centre (8, 8)."""
        pts = []
        for x in (lo[0], hi[0]):
            for z in (lo[2], hi[2]):
                dx, dz = x - 8, z - 8
                for _ in range(q % 4):
                    dx, dz = dz, -dx
                pts.append((8 + dx, 8 + dz))
        xs, zs = [a for a, _ in pts], [b for _, b in pts]
        return [min(xs), lo[1], min(zs)], [max(xs), hi[1], max(zs)]

    rot = {"origin": [8, 0, 8], "axis": "y", "angle": 22.5 * r}
    knob = full([2, 4, 6, 8])
    tip = full([power, 0, power + 1, 1])
    out = []
    for lo, hi, uv, extra in [([5, 1, 5], [11, 2.5, 11], knob, {}), ([7.5, 2.5, 5], [8.5, 2.8, 8], tip, {"light_emission": 15})]:
        a, b = quarter(lo, hi)
        e = box(a, b, {d: uv for d in FACES})
        if r:
            e["rotation"] = rot
        e.update(extra)
        out.append(e)
    return out


def after_models(assets, write, mod):
    """Item definitions that differ from the plain block model, and the credit for the generated textures."""
    items = assets / "items"
    for b, model in [("entity_sensor", "entity_sensor_item"), ("advanced_entity_sensor", "advanced_entity_sensor_item"),
                     ("signal_dial", "signal_dial_item")]:
        write(items / f"{b}.json", {"model": {"type": "minecraft:model", "model": f"{NS}:block/{model}"}})
    credits = mod / "CREDITS-ART.md"
    line = ("- Our own flow gate faces `textures/block/generated/*_flow_gate_{front,back,side}.png`, composed from the copied "
            "`energy_flow_gate.png` / `fluid_flow_gate.png` (their metal, arrow and indicator areas).\n")
    text = credits.read_text(encoding="utf-8")
    if line not in text:
        credits.write_text(text + line, encoding="utf-8", newline="\n")
