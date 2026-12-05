# Sunny Evolution: spec parity audit

Audited 2026-12-05 against the behaviour spec (clean room: no original code read)

Method: each spec section was split into its blocks, items, machines, screens, mechanics, phases, config keys and visuals, and each row was checked against the released code, the STATUS notes (unit tests and game tests), the in-game test logs, the release notes and the recorded spec-question rules.
**Same** needs a unit test (rules only), an in-game PASS or a screenshot noted in the STATUS notes; code alone counts as **Untested**. When unsure, the row is marked Untested.

**Parity: 58% (178 Same of 306 rows)**

Counts: Same 178, Differs 22, Missing 7, Engine-blocked 5, Untested 94.

Reading note: "Same (unit test)" means the rule is covered by logic-only tests; the in-game wiring may not have been run. Screens and visuals are only Same with a screenshot or in-game check. Unit-test IDs (T-...) and in-game checks (G-...) are the acceptance-test names used in the STATUS notes and test logs.

## Table

### 01 Materials and ores

| Spec | Item | Status | Evidence / note |
|---|---|---|---|
| 01 | solarium_ore (stone variant): hardness 3/3, iron pickaxe | **Same** | Unit test T-MAT-1; all blocks placed with textures in the smoke test |
| 01 | deepslate_solarium_ore, nether_solarium_ore, end_solarium_ore variants | **Same** | Unit test T-MAT-1 (identical rules); textures seen in the smoke test |
| 01 | Ore drops: 2-4 dust plus Fortune bonus; Silk Touch drops the ore | **Same** | Unit tests T-MAT-1/2 on the loot rules |
| 01 | Ore experience 5-12 without Silk Touch | **Same** | Unit test T-MAT-3 |
| 01 | Animated glow overlay on ore textures | **Untested** | Textures copied and validated; look never checked in game |
| 01 | Ore generation: overworld (blob 8, rarity 1/10, Y -64..-48) | **Untested** | Features and biome modifiers pass the data validator; no generation check in game |
| 01 | Ore generation: nether (blob 32, rarity 1/30, Y 4..16) | **Untested** | As above |
| 01 | Ore generation: end (blob 8, 3 per chunk, Y 0..70) | **Untested** | As above |
| 01 | solarium_block and radiant_solarium_block: 30/600, pickaxe | **Untested** | Data only; no test of hardness or tool |
| 01 | Mob and explosion immunity of solarium blocks (wither, dragon) | **Untested** | Block tags only; not tested |
| 01 | Enchanting power 4 from solarium blocks | **Untested** | Hook written; no enchanting-table test |
| 01 | charged_obsidian: 100/2400, mob and explosion proof | **Untested** | Placed by the isle generator (seen in T-ISL-4 log); hardness and immunity not tested |
| 01 | solarium_dust, ingot, nugget, block: smelting and compress/decompress recipes | **Same** | Recipe data test T-MAT-4 |
| 01 | radiant_solarium dust/ingot/nugget/block conversions | **Same** | Recipe data test T-MAT-4 |
| 01 | radiant_solarium_block fusion recipe (4 blocks + drake heart + 6 cores) | **Same** | Fusion data test T-FUS-1/9 |
| 01 | eclipse_shard and large/medium/small fragments (both directions) | **Same** | Recipe data test T-MAT-4; textures are our own generated ones (SPEC-QUESTIONS S2) |
| 01 | Stack sizes of materials (64) | **Same** | Data test T-TL-33 |
| 01 | drake_heart drop on Ender Dragon kill (no gravity, never despawns) | **Same** | Unit test T-MAT-5 on the rules; dragon watch fallback written for the pinned base |
| 01 | Dragon egg on every later dragon kill (`eggEveryDragonKill`) | **Same** | Unit test T-MAT-5 |
| 01 | Solarium dust shower on dragon kill (0.9M to 1.1M) | **Same** | Unit test T-MAT-5 |
| 01 | "Each dragon drops once" tracking | **Differs** | Kept in memory only; lost on restart, so a restart can let a dragon drop twice |
| 01 | Dust shower on Eclipse Warden death | **Untested** | Written; the defeat test did not report dust |
| 01 | Eclipse shards dropped when the crystal block is broken after the defeat | **Untested** | Written; not reported in the defeat test |
| 01 | solarium_core / corona_core / radiant_core / eclipse_core and energy cells (items) | **Same** | Recipe data tests; items present in the give-all-items smoke test |
| 01 | Crafting core on a vanilla spawner makes a steady spawner | **Same** | In-game test T-MAT-9 PASS (4 checks) |

### 02 Tiers

| Spec | Item | Status | Evidence / note |
|---|---|---|---|
| 02 | Tier names, colours and rarity (Solarium, Corona, Radiant, Eclipse) | **Same** | Data test T-TL-33 |
| 02 | Per-tier harvest speed, damage and attack speed | **Same** | Unit tests T-TL-1/2/4 |
| 02 | Per-tier enchantability (config, minimum 1) | **Untested** | Config unit test passes; the table offering the tools was never checked in game |
| 02 | Module tier gate (host tier >= module tier) | **Same** | Unit tests T-TL-15..19 |
| 02 | Injector tier gate for fusion recipes | **Same** | Unit tests T-FUS-1..8 |
| 02 | Mining-level gates (`needs_*_tool` tags, empty by default) | **Untested** | Break-speed hook written; not tested |
| 02 | Reaper level by tier (sword, axe, bow = tier; staff = tier + 1) | **Same** | Unit tests T-SL-1..3 |
| 02 | Shield colour per tier | **Untested** | Value in code; bubble never seen in game |
| 02 | Tools, chestpieces and capacitors: stack 1, fire resistant, no durability | **Same** | Data test T-TL-33 |
| 02 | Dropped tools never despawn, only the void destroys them | **Untested** | `despawn.rs` written; not tested |
| 02 | Stack-size list (Q27) | **Same** | Data test T-TL-33 |

### 03 Energy vault, stabilizers and pylons

| Spec | Item | Status | Evidence / note |
|---|---|---|---|
| 03 | energy_vault controller block (20/600) | **Same** | Formed vault seen in the guide-scene screenshots (smoke test) |
| 03 | vault_stabilizer block | **Same** | Seen formed in the guide-scene screenshots |
| 03 | vault_pylon block | **Same** | Seen formed in the guide-scene screenshots |
| 03 | formed_block (invisible stand-in, never obtainable) | **Same** | Formed vault shown in the guide scenes |
| 03 | Capacity per tier and `vaultCapacity` (8 entries, -1 unlimited) | **Same** | Unit test T-VLT-12 |
| 03 | Tier 8 unlimited store (128-bit plus overflow) | **Same** | Unit tests T-VLT-11/19 |
| 03 | 32-bit clamping at the edges and 64 repeat calls | **Same** | Unit tests T-VLT-11/19 |
| 03 | Eight shell layouts and structure check | **Same** | Unit tests T-VLT-1..5; screenshots of a formed vault |
| 03 | Stabilizer search (planes, 1..15 distance, other-vault rule) | **Same** | Unit tests T-VLT-1..5 |
| 03 | Large 3x3 stabilizers | **Same** | Unit tests T-VLT-1..5 |
| 03 | Activation and deactivation | **Same** | Formed vault in screenshots; T-VLT-6/8/9/13/16 still need a game |
| 03 | Breaking a formed block or stabilizer deactivates | **Untested** | Written; game checks T-VLT-6/8/9 not run |
| 03 | Mining the controller (Q6) | **Untested** | Written; not tested |
| 03 | Auto-assemble builder | **Same** | Unit tests T-VLT-14/15 |
| 03 | Build guide (ghost blocks, red outlines) | **Untested** | Written; not seen in game |
| 03 | Pylon glass search, forming, 37-cube vault search, mode toggle | **Same** | Unit tests T-VLT-7/10 |
| 03 | Pylon energy push and input capability, comparator | **Untested** | Written; no in-game energy test of the vault |
| 03 | Server validation of screen actions and 20 packets/s limit | **Same** | Unit tests T-VLT-17/18 |
| 03 | Energy vault screen (180 x 200, build guide, assemble, IO meter) | **Untested** | Opens in the smoke test; layout never judged |
| 03 | Custom colours and picker dialogs | **Untested** | Written; not tested |

### 04 Energy nodes and linker

| Spec | Item | Status | Evidence / note |
|---|---|---|---|
| 04 | solarium/corona/radiant relay nodes (buffers, ranges, link caps) | **Same** | Unit tests T-NOD-1/2/3/11 |
| 04 | solarium/corona/radiant IO nodes (input/output, facing, push) | **Untested** | Logic exists; IO push in game never tested |
| 04 | solarium/corona/radiant wireless nodes (machine links, idle optimisation) | **Untested** | Logic exists; game check T-NOD-12 not run |
| 04 | Balancing formula and flow history | **Same** | Unit tests T-NOD-1/2/3/11 |
| 04 | node_linker: remember, link, unlink, clear, messages | **Same** | Unit tests T-NOD-4..10, 13..15 |
| 04 | Machine links, Q10 per-axis range, Q11 click order and rotation | **Same** | Unit tests T-NOD-4..10, 13..15 |
| 04 | Broken node keeps energy and mode, not links (Q9) | **Untested** | Drop data written; not tested |
| 04 | Node blown up by an explosion keeps its data | **Differs** | Explosions skip `block_drops`, so the node loses energy and mode |
| 04 | Look-at HUD (charge, links, machines, mode) | **Untested** | Written; not seen |
| 04 | Node beams, spark rings, end caps | **Untested** | Written; not seen (T-VIS items need a game) |

### 05 Fusion crafting

| Spec | Item | Status | Evidence / note |
|---|---|---|---|
| 05 | fusion_core block | **Same** | Fusion loop with items shown in the guide-scene screenshot; unit tests T-FUS |
| 05 | solarium/corona/radiant/eclipse fusion injectors | **Same** | Seen placed with items in the guide scene |
| 05 | Injector placement rules (tubes, min distance, facing, line of sight) | **Same** | Unit tests T-FUS-1..8 |
| 05 | Recipe matching (multiset, tier check) | **Same** | Unit tests T-FUS-1..8 |
| 05 | Crafting cycle: targets, charge rate, craft time by lowest tier | **Same** | Unit tests T-FUS-13/14/15 |
| 05 | Cancel, kept charge (Q12), remainders on completion | **Same** | Unit tests T-FUS-13/14/15 |
| 05 | Upgrades keep enchantments, modules and energy (Q13) | **Same** | Unit test T-FUS-16 |
| 05 | Data-driven `fusion_crafting` recipes (34 M1 recipes) | **Same** | Data test T-FUS-1/9 |
| 05 | Fusion config: range, min distance, charge ticks, craft ticks | **Untested** | Keys read; no named test |
| 05 | Injector right-click insert/take, automation slots, comparator | **Untested** | Written; not tested |
| 05 | Fusion core screen (218 x 220, Fuse button) | **Untested** | Opens in the smoke test; layout not judged |

### 06 Machines

| Spec | Item | Status | Evidence / note |
|---|---|---|---|
| 06 | combustion_generator: modes, throttle, fuel units, push | **Same** | Unit tests T-GEN-1/2/3/5/6; made energy in the sleep test (G-SLP-4 PASS) |
| 06 | Combustion generator charge slot and redstone | **Untested** | Written; not tested |
| 06 | Combustion generator screen (176 x 166) | **Same** | Smoke-test screenshots after the slot fix |
| 06 | Idle generator goes to sleep (engine ticker saving) | **Differs** | G-SLP-1 FAIL: an empty generator did not fall asleep; chest and gate sleep checks also failed; wake-up and kept energy pass |
| 06 | mob_grinder zone, costs, partial damage, pacing | **Same** | Unit tests T-GRD-1..7 |
| 06 | Grinder fake-player kill with the weapon, weapon never breaks | **Untested** | Weapon-wear bug fixed after a failing displacer test; no rerun |
| 06 | Grinder XP collect and claim buttons | **Same** | Unit tests T-GRD-1..7 on the store rules |
| 06 | Grinder item collection into inventories | **Untested** | Written; not tested |
| 06 | Grinder entity filter tree (all node kinds, limits) | **Same** | Unit tests T-GRD-10..15 |
| 06 | Grinder screen (270 x 200, filter editor, large view) | **Same** | Smoke-test screenshots after the layout fix |
| 06 | Grinder show-area outline | **Untested** | Render bounds fixed; outline never seen |

### 07 Tools, armour, modules

| Spec | Item | Status | Evidence / note |
|---|---|---|---|
| 07 | Host grid sizes per tier (tools, staff, chestpiece, capacitor) | **Same** | Unit tests T-TL-15..19 |
| 07 | Module grid on the item, energy capability, tooltips | **Untested** | Written; not tested in game |
| 07 | Module grid screen (Shift + C) | **Untested** | Not checked in game |
| 07 | Sword and staff damage, attack speed, energy per hit | **Same** | Unit tests T-TL-1/2/3/12 |
| 07 | Sweep attack | **Differs** | Treats every hit as a full swing (hook runs after the swing resets) |
| 07 | Mining speed, energy per block, mining level | **Same** | Unit tests T-TL-4..8 |
| 07 | Area mining (AoE) and safe mode | **Same** | Unit tests T-TL-9/10/11 |
| 07 | Tree harvest (tree and forest modes) | **Same** | Unit tests T-TL-27/29 |
| 07 | Hoe area tilling | **Same** | Unit test T-TL-22 |
| 07 | Bow: draw, energy gate, power, modules, critical, Infinity | **Same** | Unit tests T-TL-13/14/23/24/25 |
| 07 | Energy arrow as its own entity type | **Differs** | Uses vanilla arrow entities with our own hit rules |
| 07 | Energy arrow: piercing, shrapnel, shield breaking, anti-immunity | **Untested** | Written; not tested in game |
| 07 | Energy arrow knockback / Punch and team rule | **Missing** | Listed as not done in STATUS |
| 07 | Capacitors (charge groups) and creative_capacitor | **Same** | Unit test T-TL-20 |
| 07 | Chestpiece: walk/run speed, hill step, jump, fall reduction, mining stability | **Same** | Unit tests T-SH-9/10/15 |
| 07 | Chestpiece night vision and aqua adept | **Untested** | Not covered by a named test |
| 07 | Creative and elytra flight with energy | **Same** | Unit tests T-SH-13/14 |
| 07 | Shield: capacity, recharge, upkeep, blocking, cooldown | **Same** | Unit tests T-SH-1..8 |
| 07 | Shield HUD text and bubble | **Untested** | Not seen in game |
| 07 | Undying: saving from death | **Same** | Unit tests T-SH-11/12 |
| 07 | Auto feed (food storage) | **Untested** | Not covered by a named test |
| 07 | Junk filter and ender collection behaviour | **Untested** | Block and mob drops; written, not tested; filter set by right-click (SPEC-QUESTIONS S14) |
| 07 | One modular chestpiece only, and the extra chestpiece slot | **Engine-blocked** | Waits for Sunrise's extra equipment slot, sunrise#1033 (https://github.com/sunrise-org/sunrise/issues/1033); works in the armour slot meanwhile |
| 07 | Upgrading tier by fusion keeps modules | **Same** | Unit test T-FUS-16 |
| 07 | Reaper counts in soul chance for tools | **Same** | Unit tests T-SL-1..3 |
| 07 | Module: energy (4 tiers) | **Same** | Unit tests T-TL-15..19, 21 |
| 07 | Module: energy_link (corona/radiant/eclipse) | **Same** | Unit test T-TL-31 |
| 07 | Module: speed | **Same** | Unit tests T-TL-15..21 |
| 07 | Module: damage | **Same** | Unit tests T-TL-15..21 |
| 07 | Module: area (AoE) | **Same** | Unit tests T-TL-9..11 |
| 07 | Module: mining_stability | **Same** | Unit test T-SH-9/10/15 |
| 07 | Module: tree_harvest | **Same** | Unit tests T-TL-27/29 |
| 07 | Module: junk_filter | **Untested** | Values in unit tests; filtering untested |
| 07 | Module: ender_collection | **Untested** | Values in unit tests; collection untested |
| 07 | Module: proj_velocity | **Same** | Unit tests T-TL-23..25 |
| 07 | Module: proj_accuracy | **Same** | Unit tests T-TL-23..25 |
| 07 | Module: proj_grav_comp | **Same** | Unit tests T-TL-23..25 |
| 07 | Module: proj_penetration | **Same** | Unit tests T-TL-23..25 |
| 07 | Module: proj_damage | **Same** | Unit tests T-TL-23..25 |
| 07 | Module: auto_fire | **Untested** | No named test |
| 07 | Module: proj_anti_immune | **Untested** | Tier damage types validated; no game test |
| 07 | Module: shield_control | **Same** | Unit tests T-SH-1..8 |
| 07 | Module: shield_capacity | **Same** | Unit tests T-SH-1..8 |
| 07 | Module: large_shield_capacity | **Same** | Unit tests T-SH-1..8 |
| 07 | Module: shield_recovery | **Same** | Unit tests T-SH-1..8 |
| 07 | Module: flight | **Same** | Unit tests T-SH-13/14 |
| 07 | Module: undying (limits 1/2/3) | **Same** | Unit tests T-SH-11/12 |
| 07 | Module: auto_feed | **Untested** | No named test |
| 07 | Module: night_vision | **Untested** | No named test |
| 07 | Module: hill_step | **Same** | Unit tests T-SH-9/10/15 |
| 07 | Module: jump | **Same** | Unit tests T-SH-9/10/15 |
| 07 | Module: aqua_adept | **Same** | Unit tests T-SH-9/10/15 |
| 07 | Per-module value overrides in config | **Same** | Unit test `module_overrides_parse` |

### 08 Stellar reactor

| Spec | Item | Status | Evidence / note |
|---|---|---|---|
| 08 | stellar_reactor_core block | **Same** | In-game reactor test (reactor log: G-RX-1/2/3) |
| 08 | reactor_stabilizer block | **Same** | In-game reactor test (G-RX-1/8/9) |
| 08 | reactor_field_injector block | **Same** | In-game reactor test (G-RX-1/5, T-RX-20) |
| 08 | Reactor part items (frame, rotors, assembly, focus ring) and their recipes | **Untested** | Data validated; art is our own; no in-game check |
| 08 | Structure rule (components 4..7 away, others ignored) | **Same** | In-game T-RX-19 PASS (distances 3, 4, 5, 7, 8) |
| 08 | Reactor valid with 0..2 injectors, five-stabilizer invalid | **Differs** | Rule chosen where the spec was open (SPEC-QUESTIONS S19) |
| 08 | Fuel slots and unit conversion (nuggets, ingots, blocks) | **Same** | In-game T-RX-21 PASS (8 checks) |
| 08 | Warming up: charging, field and saturation targets | **Same** | In-game G-RX-5, T-RX-1, T-RX-2 PASS |
| 08 | Running state: field stays above 90 % | **Same** | In-game G-RX-6/7 PASS |
| 08 | Stopping to Cooling | **Same** | In-game G-RX-12, T-RX-15 PASS |
| 08 | Invalid and Cold states | **Same** | In-game T-RX-19 PASS; unit tests |
| 08 | Energy injection on the back face only | **Same** | In-game T-RX-20 PASS |
| 08 | Energy output (stabilizers push saturation, others pull) | **Untested** | Written; no in-game check |
| 08 | Comparator output per component and mode | **Same** | In-game G-RX-8/9 PASS |
| 08 | Fail-safe toggle | **Same** | In-game G-RX-10 PASS |
| 08 | Beyond hope: countdowns and ring calculation | **Same** | Unit tests T-RX; game checks T-RX-11/13 never run |
| 08 | Large explosion in the world (clearing, entity waves) | **Untested** | Written and unit tested as maths; never run in a game |
| 08 | Small explosion (power 8 and falling lava) | **Untested** | As above |
| 08 | Blocks inside the core burn and are removed | **Untested** | Written; not seen |
| 08 | Reactor screen (248 x 222, gauges, status, buttons) | **Same** | In-game G-RX-3/11 PASS with screenshot |
| 08 | Reactor screen closes beyond 16 blocks (Q26 server checks) | **Same** | In-game T-RX-26 PASS |
| 08 | Reactor config (output, fuel, blast scale, small blast only) | **Untested** | Keys read; no named test |

### 09 Eclipse Isle and Eclipse Warden

| Spec | Item | Status | Evidence / note |
|---|---|---|---|
| 09 | Isle placement on a 10,000-block grid | **Same** | In-game T-ISL-1 PASS (four isles, none at 0,0) |
| 09 | Isle shape: main island, core chamber, rings | **Same** | In-game T-ISL-4 PASS; isle-outside screenshot |
| 09 | Isle needs an End biome | **Engine-blocked** | No biome-source API, End cities may start inside 768 blocks (T-ISL-2 skipped; MISSING-APIS) |
| 09 | isleVoidMode | **Untested** | Parsed; T-ISL-3 skipped (needs restart) |
| 09 | eclipse_crystal block (parts, unbreakable before defeat) | **Same** | In-game G-ISL-1/2 PASS; crystal screenshots |
| 09 | Crystal puts itself back after a creative break; /setblock on the centre crystal | **Differs** | Known bug: /setblock of the centre crystal in a fight removes it and leaves an orphaned Warden; G-WD-17 FAIL |
| 09 | Crystal shatter after defeat (5 shards, power-10 blast) | **Untested** | Written; not seen |
| 09 | Summoning: Preparing, Raising 14 obelisks, Summoning | **Same** | Release test on Dev 814d486 (summoning completed); G-WD-2 Preparing PASS in the log |
| 09 | 14 obelisks (charged obsidian, fire, bars, roof) | **Same** | Release test saw all fourteen crystals; shape details not itemised |
| 09 | Warden crystals: 512 shield, eclipse tier 100 %, others only when unstable | **Same** | In-game G-WD-11 PASS; unit tests |
| 09 | Unstable crystal for about 200 ticks, flicker | **Same** | T-VIS-6 screenshots; unit tests |
| 09 | Crystal destroyed by a large hit | **Same** | In-game G-WD-14 PASS (crystal 1 gone) |
| 09 | Recharge pulses and healing beam to the warden | **Untested** | Written; not itemised in tests |
| 09 | eclipse_warden entity: health 1000, shield 16000 | **Same** | Release test saw shield changes and defeat; boss bar values PASS (G-WD-9) |
| 09 | Boss bar and shield strip | **Same** | In-game G-WD-9 PASS |
| 09 | Flight model and body parts | **Same** | Unit tests (`warden_ai`) |
| 09 | Contact effects (wing push, head damage, block eating) | **Same** | Unit tests; game wiring not itemised |
| 09 | Phase: Start (circling, weighted choice) | **Same** | Unit tests |
| 09 | Phase: Hover | **Untested** | No named test |
| 09 | Phase: Approach | **Same** | Unit tests |
| 09 | Phase: Cover fire | **Same** | Unit tests |
| 09 | Phase: Bombard | **Same** | Unit tests |
| 09 | Phase: Charge (bite attack, `wardenChargeAttack`) | **Same** | Unit tests; true by default as the owner chose (Q29) |
| 09 | Phase: Laser beam | **Same** | Unit tests |
| 09 | Phase: Ground effect (withers, fire rings) | **Same** | Unit tests; vanilla wither with our health values |
| 09 | Phase: Aerial bombard | **Same** | Unit tests |
| 09 | Phase: Dying | **Same** | Unit tests; defeat seen in the release test |
| 09 | Immune phases and damage pipeline | **Same** | Unit tests |
| 09 | Warden projectiles and bursts | **Same** | Unit tests |
| 09 | Damage types (warden, laser, projectile, implosion) | **Untested** | Validated as data; fallback tables still used until a game test shows the tags work |
| 09 | Fight sounds | **Untested** | Test skipped (no sound log) |
| 09 | Defeat: XP 24,000, drake heart, boss bar removed | **Same** | Release test (XP orbs and drake heart seen); unit tests |
| 09 | Fight saved and restored after reload | **Same** | Release test (defeated state persisted after reopening) |
| 09 | Lost-warden rescue (Q32) | **Differs** | Missing puppets are made again at once, not summoned fresh after 1200 ticks |
| 09 | End comets (`end_comet`, `endCometsEnabled`) | **Missing** | No code |

### 10 Displacers, portal, pedestal

| Spec | Item | Status | Evidence / note |
|---|---|---|---|
| 10 | displacer: bind by sneak-use, teleport, entity send | **Same** | In-game T-DSP-1/2, G-DSP-1/2/3/5 PASS |
| 10 | displacer: 31 uses, wear and repair | **Differs** | A use never spent a charge; fixed after the last run, not rerun (G-DSP-4 FAIL) |
| 10 | displacer: health cost, cooldown, cross-dimension and riders | **Untested** | Written; cross-dimension trips not tested |
| 10 | advanced_displacer: places, lock, rename, 256 places | **Untested** | Rules unit-tested; list actions never run |
| 10 | advanced_displacer: blink, fuel and pearls | **Untested** | Not tested |
| 10 | advanced_displacer screen (240 x 177) | **Same** | In-game G-DSP-6 PASS with screenshot |
| 10 | paired_displacer and unbound item | **Same** | Unit tests (`displacer.rs`); game lookup untested |
| 10 | player_displacer and unbound item | **Same** | Unit tests; game untested |
| 10 | displacer_pedestal: put in, take out, teleport | **Same** | In-game G-PED-1/3/4 PASS |
| 10 | Pedestal tilted item and name label | **Same** | G-PED-2 screenshot |
| 10 | portal_receptacle: put in, take out, activation | **Same** | In-game G-PRT-1/3/7 PASS |
| 10 | Portal frame scan and build | **Same** | In-game G-PRT-2 PASS (6 portal blocks) |
| 10 | displacer_portal: travel | **Same** | In-game G-PRT-5 PASS |
| 10 | Portal cascade removal and arrival hide | **Untested** | Written; not tested |
| 10 | Portal speed scaling with tick time | **Differs** | Fixed 384 scan / 125 build steps per tick; no per-level tick-time API |
| 10 | Portal surface look | **Differs** | Our animated swirl instead of the spec's shader (S66); screenshot G-PRT-4 |
| 10 | displacement_inhibitor | **Same** | In-game T-MAG-4 PASS |
| 10 | Energy through paired receptacles | **Untested** | Written; not tested |
| 10 | Displacer config keys | **Same** | Unit test `displacer_keys_parse` |
| 10 | Displacer keys (teleport, blink, screen, select) | **Untested** | Unbound by default; not tested |
| 10 | Chat readout of the selected place | **Differs** | Goes to the action bar (chat lines cannot be replaced) |

### 11 Misc items and blocks

| Spec | Item | Status | Evidence / note |
|---|---|---|---|
| 11 | item_magnet (range 8) and advanced_item_magnet (32) | **Same** | In-game T-MAG-1..4, G-MAG-1..4 PASS |
| 11 | Magnet XP orb absorption (Mending first) | **Untested** | Orbs within 4 absorbed, but XP credit check failed (T-MAG-5); fix not rerun |
| 11 | Magnet toggle key and `magnetSound` | **Untested** | Key unbound; config unit-tested |
| 11 | reaper enchantment (levels, table offer) | **Same** | `/enchant` works in game; unit tests; table offer not seen |
| 11 | Soul drops (chance, animals, bosses, list) | **Same** | Unit tests T-SL-1..3 |
| 11 | bottled_soul: release the mob | **Untested** | Written; not run |
| 11 | Mob drawn inside the bottle | **Engine-blocked** | Special item models cannot draw entities (MISSING-APIS, no issue link) |
| 11 | steady_spawner: tiers, spawn cycle, redstone stop | **Same** | In-game G-SPN-1..7 PASS |
| 11 | Steady spawner spawn checks | **Differs** | Approximated by spawning then discarding (SPEC-QUESTIONS S100) |
| 11 | Spawner 600-tick persistence and Eclipse fling | **Untested** | Written; not tested |
| 11 | Steady spawner look (cage, soul mob, core) | **Same** | G-SPN-4 screenshot |
| 11 | Steady spawner item shows the cage only | **Engine-blocked** | Item renders cannot draw entity models (MISSING-APIS) |
| 11 | solarium_chest: storage, hoppers, blocked names | **Same** | In-game G-CHEST-1..3 PASS |
| 11 | Chest energy intake (128,000 E/t) | **Same** | In-game G-CHEST-4 PASS |
| 11 | Chest built-in furnace and auto-feed | **Untested** | Not tested in game |
| 11 | Chest 3x3 crafting grid and result slot | **Differs** | Result slot is a plain slot with one craft per shift-click (S94) |
| 11 | Chest shift-click routing | **Differs** | Chest to inventory only, no furnace/storage second choices (S95) |
| 11 | Chest screen (478 x 268) | **Same** | G-CHEST-5 screenshot; overflows the window at GUI scale 5 and up |
| 11 | Chest look (model, lid, colour) | **Same** | G-CHEST-6 screenshot |
| 11 | entity_sensor: scan, signal, energy | **Same** | In-game G-SEN-1..5 PASS |
| 11 | advanced_entity_sensor and Item filter node | **Same** | G-SEN-1/2 PASS; Item node unit-tested |
| 11 | Sensor screens (308 x 260) | **Same** | G-SEN-6 screenshots |
| 11 | Sensor heads tracking mobs, sparks | **Untested** | Not seen |
| 11 | energy_flow_gate pass-through | **Same** | In-game G-GATE-1..4 PASS |
| 11 | fluid_flow_gate pass-through | **Untested** | Screen opens (G-GATE-5); no fluid pass test |
| 11 | Flow gate screens (176 x 166) | **Same** | G-GATE-7 screenshots |
| 11 | rain_sensor | **Same** | In-game G-RAIN-1..6 PASS |
| 11 | signal_dial | **Same** | In-game G-DIAL-1..8 PASS |
| 11 | sky_controller weather and time rules | **Same** | Unit tests (`devices.rs`) |
| 11 | sky_controller in game: shows, sounds, screen | **Untested** | Not run |
| 11 | particle_emitter | **Untested** | Block placed in the smoke test; effect is inert by default |
| 11 | charging_station rules | **Same** | Unit tests (`devices.rs`) |
| 11 | charging_station in game (holders, hoppers, modes) | **Untested** | Not run |
| 11 | Discharge of items that refuse extraction | **Differs** | Only through the item's own energy handler (S81) |
| 11 | enchant_extractor: extract to a book | **Same** | In-game G-EXT-1..3 PASS |
| 11 | Enchant extractor armour slots in the screen | **Missing** | API landed later (sunrise#5823 / #7130); not adopted |
| 11 | creative_energy_source | **Same** | Unit tests (rate steps); not run in game |
| 11 | placed_item (key P, stacks, take back) | **Same** | In-game G-PLC-1..6 PASS |
| 11 | field_guide item and GuideME pages (en, es, de) | **Same** | Opens GuideME in the 2026-11-28 game test; 12 scene pages captured |
| 11 | Signal and rate readouts in chat | **Differs** | Shown on the action bar (S79) |

### 12 Config

| Spec | Item | Status | Evidence / note |
|---|---|---|---|
| 12 | serverId | **Missing** | Not implemented |
| 12 | armourSpeedCap, elytraFlight, creativeFlight | **Untested** | Read from the file; no named test |
| 12 | setDropOwner | **Missing** | Not implemented |
| 12 | magnetSound | **Same** | Unit test `magnet_and_soul_keys_parse` |
| 12 | chestBlockedNames | **Same** | Unit test `misc_block_keys_parse` |
| 12 | plainTierTags | **Missing** | Not implemented |
| 12 | bossDustDrops, eggEveryDragonKill | **Untested** | Read; unit test T-MAT-5 covers the rule |
| 12 | vaultCapacity | **Same** | Unit test T-VLT-12 |
| 12 | fusionRange, fusionMinDistance, fusionChargeTicks, fusionCraftTicks | **Untested** | Read; no named test |
| 12 | Displacer and portal keys | **Same** | Unit test `displacer_keys_parse` |
| 12 | Warden and isle keys | **Same** | Unit test `isle_and_warden_keys_parse` |
| 12 | antiImmuneTargets | **Differs** | Not configurable; fixed list in code |
| 12 | endCometsEnabled | **Missing** | No end comets exist |
| 12 | Reactor keys | **Untested** | Read; no named test |
| 12 | Grinder keys | **Untested** | Read; no named test |
| 12 | Soul keys and spawnerDelayTicks | **Same** | Unit tests `magnet_and_soul_keys_parse`, `misc_block_keys_parse` |
| 12 | extractorCostMultiplier, skyControllerQuietSound | **Same** | Unit tests `misc_block_keys_parse`, `device_keys_parse` |
| 12 | Equipment rows (harvest, damage, swing, energy, shield, flight, bow costs) | **Same** | Unit test `equipment_keys_parse` |
| 12 | dropUnsupportedModules | **Untested** | Read; no named test |
| 12 | Client-only options (warden shaders, displacer sound, config-screen options) | **Differs** | Warden shader and displacer sound toggles missing; the six config-screen options live in per-world UI state, not the client config file |

### 13 Screens and keys

| Spec | Item | Status | Evidence / note |
|---|---|---|---|
| 13 | Key P (place item) | **Same** | In-game placed-item test (G-PLC PASS) |
| 13 | Keys C and Shift + C | **Untested** | Not tested in game |
| 13 | Screens can be moved or scaled | **Engine-blocked** | No screen offset or scale API (MISSING-APIS, no issue link) |
| 13 | Item configuration screen: simple mode, presets, header buttons | **Untested** | Marked "not yet checked in game" in STATUS |
| 13 | Item configuration screen: advanced mode (windows, groups, drag-and-drop) | **Untested** | Written; not checked in game |
| 13 | Item configuration: owner identities of entries | **Differs** | Entries name their owner by slot and item type |

### 14 Visuals

| Spec | Item | Status | Evidence / note |
|---|---|---|---|
| 14 | Vault sphere (core and shell, tier sizes) | **Untested** | T-VIS-1..4 never run |
| 14 | Legacy shell look | **Untested** | Pipeline exists; not seen |
| 14 | Vault default shell overlay detail | **Differs** | Added by the owner's choice (S17) |
| 14 | Stabilizer spheres, beams and particle streams | **Untested** | Not seen |
| 14 | Large stabilizer ring (spin) | **Untested** | Not seen |
| 14 | Pylon sphere, beam and particles | **Untested** | Not seen |
| 14 | Build-guide ghost blocks | **Untested** | Not seen |
| 14 | Node beams and orb rings | **Untested** | Not seen |
| 14 | Reactor core star, shell and beams | **Same** | T-VIS-5 screenshots (cold, charging, running, cooling) |
| 14 | Reactor injector emitters | **Untested** | Not itemised |
| 14 | Reactor meltdown look and final explosion | **Untested** | Never run in a game |
| 14 | Reactor screen core render | **Same** | Screen screenshot (G-RX-11) |
| 14 | Warden model and eyes | **Same** | G-WD-7 screenshot |
| 14 | Warden shield ripple and beam gradient | **Differs** | Approximations: inflated faces, 4 grey steps per beam (S58) |
| 14 | Warden crystal entity (spin, ripple, beams) | **Same** | T-VIS-6 screenshots |
| 14 | Warden charge-up, laser and impact effects | **Untested** | Not seen |
| 14 | Warden death animation (dissolve, rays) | **Untested** | Not seen |
| 14 | Eclipse crystal block (starfield skin) | **Same** | T-VIS-7 screenshots, pattern fixed to the world |
| 14 | Devices: dial knob, rain sensor, sensors | **Same** | G-DIAL-7 and G-RAIN-5 screenshots |
| 14 | Sky controller show effects | **Untested** | Not run |
| 14 | Placed-item look | **Same** | Placed item screenshot (G-PLC-5) |

## Known issues

- Removing the centre Eclipse crystal with /setblock during a fight can disrupt the encounter and leave an orphaned Warden (release notes).
- Chestpiece extra slot: the chestpiece works only in the normal armour slot until Sunrise adds the slot, https://github.com/sunrise-org/sunrise/issues/1033.
- Client cost: each mod block entity costs the engine about 3 microseconds per frame, https://github.com/sunrise-org/sunrise/issues/7336. The idle rig of 46 blocks measured +0.91 ms per frame and +0.90 ms per server tick, above the 0.10 ms targets; hitches were not isolated.
- Displacer and mob-grinder wear: a use did not spend a charge in the last logged run; the fix has not been rerun.
- Dragon "drops once" tracking is lost on restart.
- Missing: end comets, `serverId`, `setDropOwner`, `plainTierTags`, `endCometsEnabled`, the warden-shader and displacer-sound client options, arrow knockback and the team rule, enchant extractor armour slots.
- The Eclipse Isle does not force an End biome (no biome-source API), so End cities may start near it.
- No screen can be moved or scaled (no API); the chest screen overflows the window at GUI scale 5 and up.
- Mob inside the bottled soul and on the steady spawner item cannot be drawn (no API).
- Not yet run in game: the reactor meltdown, sky controller shows, charging station, vault visuals, item configuration screen, cross-dimension displacer trips, the Warden attack phases beyond summoning and defeat.
- Idle blocks do not all fall asleep (generator, chest and gate sleep checks failed).
- Windows launcher builds omitted three bundled Dev folders; a workaround is in the release notes.
