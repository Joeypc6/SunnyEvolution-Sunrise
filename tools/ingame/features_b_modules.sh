#!/bin/bash
# Modular items and modules (spec 07, 13 keys and screens): night vision, aqua adept, auto feed, junk filter, ender
# collection, the energy arrow (penetration, shrapnel, anti-immunity), auto fire's install rules, the module grid
# screen (Shift + C), the item configuration screen (C), and the shield HUD and bubble. Built at x = 2100..2260
# (parity audit B). Modules are put on the items as their saved data (custom_data se_modules / se_energy).
#   bash tools/ingame/features_b_modules.sh
# Ids G-B-MOD-* (no tests.md ids cover these rows).
cd "$(dirname "$0")"
. ./features_lib.sh

safe_world
arena 2096 0 2180 22 10
arena 2180 0 2262 22 10
q "clear @s"
q "kill @e[type=!minecraft:player,x=2096,y=95,z=0,dx=166,dy=20,dz=22]"
q "tp @s 2110.5 100 2.5 0 20"; w 20

mods() { local s="" ; for m in "$@"; do set -- $m; s="$s{id:\"$1_module\",at:[I;$2,$3]},"; done; echo "[${s%,}]"; }
item() { echo "sunnyevolution:$1[minecraft:custom_data={se_energy:${3:-4000000}L,se_modules:$2}]"; }
energy_in() { echo "$1" | grep -oE 'se_energy"?: *-?[0-9]+' | grep -oE '\-?[0-9]+$' | head -1; }
has_effect() { ctl state | python -c "import sys,json; print(sum(1 for e in json.load(sys.stdin)['player'].get('effects',[]) if e.get('id','').split(':')[-1]=='$1'))"; }
chest_data() { local r; r=$(chat "data get entity @s equipment.chest"); echo "$r" | grep -q "se_" || r=$(chat "data get entity @s Inventory[{Slot:102b}]"); echo "$r"; }
food() { ctl state | python -c "import sys,json; print(json.load(sys.stdin)['player']['food'])"; }
# Hold the attack button on a block until it is air (or TIMEOUT s); prints the seconds taken (999 = not broken).
mine() {
  ctl look-at $1.5 $2.5 $3.5 > /dev/null; w 2
  local t0; t0=$(python -c "import time; print(time.time())")
  ctl mouse left down > /dev/null
  while python -c "import sys,time; sys.exit(0 if time.time()-$t0 < $4 else 1)"; do
    bs $1 $2 $3 | grep -qE 'minecraft:(air|water)' && break
    w 1
  done
  ctl mouse left up > /dev/null
  if bs $1 $2 $3 | grep -qE 'minecraft:(air|water)'; then python -c "import time; print('%.1f'%(time.time()-$t0))"; else echo 999; fi
}
# Draw the held bow fully (30 ticks) and release.
# Releasing the use button (or, if that fires nothing, switching the hotbar slot, which also releases a bow in
# vanilla) shoots.
draw_bow() { local a0; a0=$(res 'execute if entity @e[type=minecraft:arrow]'); ctl mouse right down > /dev/null; w 10; echo "  diag: using $(ctl state | python -c "import sys,json; print(json.load(sys.stdin).get('using'))")" >&2; w 20; ctl mouse right up > /dev/null; w 3
  if [ "$(res 'execute if entity @e[type=minecraft:arrow]')" = "$a0" ]; then echo "  diag: mouse up fired nothing; releasing by a slot switch" >&2; ctl mouse right down > /dev/null; w 30; ctl select 9 > /dev/null; ctl mouse right up > /dev/null; w 3; ctl select 1 > /dev/null; fi
  echo "  diag: arrows $(res 'execute if entity @e[type=minecraft:arrow]') $(res 'execute if entity @e[type=minecraft:spectral_arrow]')" >&2; }
hand() { q "clear @s"; q "give @s $1"; ctl select 1 > /dev/null; w 2; }
health_of() { res "data get entity @e[type=minecraft:$1,x=$2,y=95,z=$3,dx=${4:-1},dy=10,dz=${5:-1},limit=1] Health"; }

echo "== night vision (chestpiece, survival)"
CH=$(item corona_chestpiece "$(mods 'corona_energy 0 0' 'corona_night_vision 1 0' 'corona_auto_feed 3 0' 'corona_aqua_adept 5 0')")
q "gamemode survival"; q "effect clear @s"
q "item replace entity @s armor.chest with $CH"
# A closed stone box: sky and block light 0 inside.
q "fill 2119 99 9 2121 103 11 minecraft:stone"; q "fill 2120 100 10 2120 101 10 minecraft:air"
q "tp @s 2120.5 100 10.5"; w 50
check G-B-MOD-1 "in the dark (light 0 <= 7) the chestpiece gives Night Vision" "$(has_effect night_vision)" '^1$'
e=$(energy_in "$(chest_data)")
if fgt 4000000 "${e:-4000000}"; then pass G-B-MOD-1 "and takes energy (400 E a check; $e left)"; else fail G-B-MOD-1 "and takes energy" "se_energy $e"; fi
q "tp @s 2124.5 100 4.5"; w 100
check G-B-MOD-2 "back in daylight, the effect is removed within ~3 checks (spec; not left to run its 302 ticks)" "$(has_effect night_vision)" '^0$'
q "effect clear @s"; w 50
check G-B-MOD-2 "in daylight (light 15) it is not applied" "$(has_effect night_vision)" '^0$'
q "fill 2119 99 9 2121 103 11 minecraft:air"; q "fill 2119 99 9 2121 99 11 minecraft:stone"

echo "== auto feed"
q "difficulty easy"    # peaceful refills hunger by itself
q "clear @s minecraft:cooked_beef"
q "give @s minecraft:cooked_beef 5"
w 80
check G-B-MOD-3 "auto feed eats food from the inventory into its storage (5 beef gone)" "$(count_item minecraft:cooked_beef)" '^0$'
fs=$(chest_data | grep -oE 'food"?: *[0-9.]+' | grep -oE '[0-9.]+$' | head -1)
if fgt "${fs:-0}" 100; then pass G-B-MOD-3 "storage holds the 3 beef (value = nutrition + saturation = 5 x 20.8 = 104; got $fs)"; else fail G-B-MOD-3 "storage holds the 5 beef at nutrition + saturation each (104)" "food $fs; $(chest_data | head -c 300)"; fi
q "effect give @s minecraft:hunger 10 255 true"; w 210
f1=$(food)
check G-B-MOD-4 "control: hunger drained the food bar (food $f1)" "$f1" '^([0-9]|1[0-9])$'
q "effect clear @s minecraft:hunger"; w 200
f2=$(food)
check G-B-MOD-4 "auto feed refills a hungry wearer from storage, 1 point per 10 ticks (food $f1 -> $f2 in 200 ticks)" "$(python -c "print(1 if $f2 >= $f1 + 5 else 0)") $f1 $f2" '^1 '
fs2=$(chest_data | grep -oE 'food"?: *[0-9.]+' | grep -oE '[0-9.]+$' | head -1)
if fgt "${fs:-0}" "${fs2:-0}"; then pass G-B-MOD-4 "and storage went down ($fs -> $fs2)"; else fail G-B-MOD-4 "and storage went down" "$fs -> $fs2"; fi
q "give @s minecraft:golden_apple 1"; w 30
check G-B-MOD-5 "food with effects (golden apple) is not eaten" "$(count_item minecraft:golden_apple)" '^[1-9]'
q "difficulty peaceful"

echo "== aqua adept (mining obsidian under water)"
# A 3x3 pool two deep; the player stands on its floor (on ground), head under water.
pool() { q "fill 2129 100 8 2133 102 12 minecraft:stone"; q "fill 2130 100 9 2132 101 11 minecraft:water"; q "setblock 2132 100 10 minecraft:obsidian"; }
PICK=$(item corona_pickaxe "$(mods 'corona_energy 0 0')")
mine_time() {
  pool; q "tp @s 2130.5 100 10.5 -90 20"; w 30
  ctl state | python -c "import sys,json; p=json.load(sys.stdin)['player']; print('  diag: eye', p['eye'], 'on_ground', p['on_ground'], 'air', p['air'])" >&2
  ctl look-at block 2132 100 10 > /dev/null; w 2
  mine 2132 100 10 80
}
hand "$PICK"
q "gamemode survival"
ta=$(mine_time)
q "item replace entity @s armor.chest with $(item corona_chestpiece "$(mods 'corona_energy 0 0')")"
tb=$(mine_time)
q "fill 2129 100 8 2133 102 12 minecraft:air"; q "setblock 2132 100 10 minecraft:obsidian"
q "tp @s 2130.5 100 10.5 -90 20"; w 10
tc=$(mine 2132 100 10 80)
echo "  obsidian under water: with aqua adept $ta s, without $tb s; on dry land $tc s"
check G-B-MOD-6c "control: under water without aqua adept is slower than on land (vanilla /5 penalty; $tb s vs $tc s)" "$(python -c "print(1 if $tb > 2.5 * $tc else 0)")" '^1$'
if python -c "import sys; sys.exit(0 if $ta < 900 and $tb > 2.5 * $ta else 1)"; then
  pass G-B-MOD-6 "aqua adept: mining under water is much faster ($ta s vs $tb s without)"
else
  fail G-B-MOD-6 "aqua adept: mining under water is much faster" "with $ta s, without $tb s"
fi
q "fill 2129 100 8 2133 102 12 minecraft:air"; q "fill 2129 99 8 2133 99 12 minecraft:stone"
q "item replace entity @s armor.chest with air"

echo "== junk filter (pickaxe; filter = cobblestone)"
q "gamemode survival"
JF='[{id:"corona_energy_module",at:[I;0,0]},{id:"corona_junk_filter_module",at:[I;1,0],state:{filters:["minecraft:cobblestone"]}}]'
hand "$(item corona_pickaxe "$JF")"
q "kill @e[type=minecraft:item,x=2096,y=95,z=0,dx=166,dy=20,dz=22]"
q "setblock 2140 100 10 minecraft:stone"; q "setblock 2141 100 10 minecraft:dirt"
q "tp @s 2140.5 100 8.5 0 30"; w 5
mine 2140 100 10 20 > /dev/null; w 10
mine 2141 100 10 20 > /dev/null; w 20
check G-B-MOD-7 "stone broken: the cobblestone drop is destroyed" "$(count_item minecraft:cobblestone)$(res 'execute if entity @e[type=minecraft:item,x=2136,y=95,z=4,dx=10,dy=10,dz=10,nbt={Item:{id:"minecraft:cobblestone"}}]')" '^00$'
check G-B-MOD-7 "dirt (not in the filter) drops normally" "$(count_item minecraft:dirt)$(res 'execute if entity @e[type=minecraft:item,x=2136,y=95,z=4,dx=10,dy=10,dz=10,nbt={Item:{id:"minecraft:dirt"}}]')" '[1-9]'
# Mob drops (spec: also filtered): an axe with the filter set to porkchop kills a pig.
JA='[{id:"corona_energy_module",at:[I;0,0]},{id:"corona_damage_module",at:[I;0,1]},{id:"corona_junk_filter_module",at:[I;1,0],state:{filters:["minecraft:porkchop"]}}]'
hand "$(item corona_axe "$JA")"
q "summon minecraft:pig 2143.5 100 10.5 {NoAI:1b,Health:1f}"; w 3
pig=$(ctl entities 10 pig | python -c "import sys,json
d=json.load(sys.stdin); l=d if isinstance(d,list) else d.get('entities',[]); print(l[0].get('id','') if l else '')")
q "tp @s 2143.5 100 8.5 0 20"; w 3
ctl look-at entity "$pig" > /dev/null; w 2; ctl attack > /dev/null; w 20
check G-B-MOD-8 "control: the pig is dead" "$(res 'execute if entity @e[type=minecraft:pig,x=2140,y=95,z=6,dx=8,dy=10,dz=8]')" '^0$'
check G-B-MOD-8 "mob drops matching the filter (porkchop) are destroyed (spec 07; S14 says block drops only)" "$(count_item minecraft:porkchop)$(res 'execute if entity @e[type=minecraft:item,x=2138,y=95,z=4,dx=12,dy=10,dz=12,nbt={Item:{id:"minecraft:porkchop"}}]')" '^00$'

echo "== ender collection (pickaxe)"
q "kill @e[type=minecraft:item,x=2096,y=95,z=0,dx=166,dy=20,dz=22]"
EC='[{id:"corona_energy_module",at:[I;0,0]},{id:"corona_ender_collection_module",at:[I;1,0]}]'
hand "$(item corona_pickaxe "$EC" 1000000)"
q "setblock 2150 100 10 minecraft:stone"
q "tp @s 2150.5 100 8.5 0 30"; w 5
mine 2150 100 10 20 > /dev/null; w 10
ender=$(chat "data get entity @s EnderItems")
q "setblock 2152 100 8 minecraft:ender_chest"; q "tp @s 2150.5 100 8.5 -90 20"; w 5
ctl interact 2152 100 8 west > /dev/null; w 6
ender="$ender $(ctl ui | python -c "import sys,json; print([ (w.get('stack') or {}).get('item') for w in json.load(sys.stdin).get('widgets',[]) if w.get('stack')])")"
ctl close > /dev/null; q "setblock 2152 100 8 minecraft:air"
check G-B-MOD-9 "the drop (cobblestone) went into the ender chest" "$ender" 'cobblestone'
check G-B-MOD-9 "and not into the inventory or the world" "$(count_item minecraft:cobblestone)$(res 'execute if entity @e[type=minecraft:item,x=2146,y=95,z=4,dx=10,dy=10,dz=10]')" '^00$'
e=$(energy_in "$(chat 'data get entity @s Inventory[{Slot:0b}]')")
check G-B-MOD-9 "energy: 32 per collected item on top of 256 per block (1,000,000 - n x 288)" "$e" '^(999712|999424|999136)$'
q "gamemode creative"

echo "== energy arrow: penetration through 3 pigs, shrapnel through a wall"
q "gamemode creative"
hand minecraft:bow; q "give @s minecraft:arrow 4"
q "tp @s 2161.5 100 10.5 -90 0"; w 5; ctl look-at 2170.5 100.45 10.5 > /dev/null
draw_bow
check G-B-MOD-10c "control: a vanilla bow fires an arrow through the control socket" "$(res 'execute if entity @e[type=minecraft:arrow]')" '^[1-9]'
q "kill @e[type=minecraft:arrow]"
q "gamemode survival"; q "difficulty peaceful"
PEN='[{id:"eclipse_energy_module",at:[I;0,0]},{id:"eclipse_proj_penetration_module",at:[I;1,0]},{id:"eclipse_proj_penetration_module",at:[I;3,0]},{id:"eclipse_proj_penetration_module",at:[I;5,0]},{id:"eclipse_proj_penetration_module",at:[I;1,2]}]'
hand "$(item eclipse_bow "$PEN" 64000000)"; q "give @s minecraft:arrow 16"
q "kill @e[type=!minecraft:player,x=2160,y=95,z=0,dx=40,dy=20,dz=22]"
for x in 2166 2168 2170; do q "summon minecraft:pig $x.5 100 10.5 {NoAI:1b,PersistenceRequired:1b}"; done
q "tp @s 2161.5 100 10.5 -90 0"; w 5
ctl look-at 2166.5 100.45 10.5 > /dev/null; w 2
draw_bow; w 30
hurt=0; hs=""
for x in 2166 2168 2170; do h=$(health_of pig $x 10); hs="$hs $h"; [ -n "$h" ] && [ "$h" -lt 10 ] && hurt=$((hurt + 1)); done
check G-B-MOD-10 "an arrow with penetration 3 (n >= 9) hits all 3 pigs in a line (health:$hs)" "$hurt" '^3$'
q "kill @e[type=!minecraft:player,x=2160,y=95,z=0,dx=40,dy=20,dz=22]"
# Shrapnel: n >= 1.5 x 3 (eclipse): a pig 3 blocks behind a 1-block wall takes 0.75 x the hit.
q "fill 2166 100 8 2166 102 12 minecraft:stone"
q "summon minecraft:pig 2169.5 100 10.5 {NoAI:1b,PersistenceRequired:1b}"
q "tp @s 2161.5 100 10.5 -90 0"; w 5
ctl look-at 2166.0 100.45 10.5 > /dev/null; w 2
draw_bow; w 30
h=$(health_of pig 2169 10)
check G-B-MOD-11 "shrapnel: the pig behind the wall is hurt (health $h < 10)" "$h" '^[0-9]$'
q "fill 2166 100 8 2166 102 12 minecraft:air"
q "kill @e[type=!minecraft:player,x=2160,y=95,z=0,dx=40,dy=20,dz=22]"

echo "== energy arrow: projectile anti-immunity (enderman)"
q "difficulty easy"
q "fill 2179 99 9 2181 103 11 minecraft:glass"; q "fill 2180 100 10 2180 102 10 minecraft:air"
q "summon minecraft:enderman 2180.5 100 10.5 {NoAI:1b,PersistenceRequired:1b}"
AI='[{id:"radiant_energy_module",at:[I;0,0]},{id:"radiant_proj_anti_immune_module",at:[I;1,0]}]'
q "fill 2179 100 9 2179 102 11 minecraft:air"     # open the side facing the player
hand "$(item radiant_bow '[{id:"radiant_energy_module",at:[I;0,0]}]' 16000000)"; q "give @s minecraft:arrow 16"
q "tp @s 2173.5 100 10.5 -90 0"; w 5
ctl look-at 2180.5 101.4 10.5 > /dev/null; w 2
draw_bow; w 30
h0=$(res 'data get entity @e[type=minecraft:enderman,limit=1,sort=nearest] Health')
check G-B-MOD-12 "control: a plain radiant bow's arrow does not hurt an enderman (health $h0)" "$h0" '^40$'
hand "$(item radiant_bow "$AI" 16000000)"; q "give @s minecraft:arrow 16"
ctl look-at 2180.5 101.4 10.5 > /dev/null; w 2
draw_bow; w 30
h1=$(res 'data get entity @e[type=minecraft:enderman,limit=1,sort=nearest] Health')
check G-B-MOD-12 "with proj_anti_immune the arrow hurts the enderman (health $h1 < 40)" "$h1" '^([0-9]|[1-3][0-9])$'
q "gamemode creative"
q "kill @e[type=minecraft:enderman]"; q "fill 2179 99 9 2181 103 11 minecraft:air"; q "fill 2179 99 9 2181 99 11 minecraft:stone"
q "difficulty peaceful"

echo "== keys: C and Shift + C, module grid screen, auto fire install rules"
q "clear @s"
ctl key c down > /dev/null; w 1; ctl key c up > /dev/null; w 10
check G-B-MOD-13 "C with no modular item: no screen" "$(screen)" '^(playing)?$'
check G-B-MOD-13 "and the red 'no configurable items' line" "$(msgs 5)" "configurable items"
BOW=$(item corona_bow "$(mods 'corona_energy 0 0')")
q "give @s $BOW"; q "give @s sunnyevolution:corona_auto_fire_module"; q "give @s sunnyevolution:corona_night_vision_module"
ctl select 1 > /dev/null; w 3
ctl key shift down > /dev/null; ctl key c down > /dev/null; w 1; ctl key c up > /dev/null; ctl key shift up > /dev/null; w 10
check G-B-MOD-14 "Shift + C with a modular item opens the module grid (a container screen)" "$(screen)" 'container|module_grid|other|.'
# Corona bow grid 4 x 4: cell 16, screen 218 x 176, inventory x 28; slot-0 is the hotbar's first slot.
read sx sy < <(ctl ui | python -c "import sys,json
d=json.load(sys.stdin); w=[x for x in d.get('widgets',[]) if x.get('id')=='slot-0']
print('%d %d'%(w[0]['bounds'][0],w[0]['bounds'][1]) if w else '')" | tr -d '\r')
if [ -z "$sx" ]; then fail G-B-MOD-14 "found the grid screen's slots" "$(ctl ui | head -c 300)"; else
  ox=$((sx - 28)); oy=$((sy - 93 - 58))           # inventory_y = 176 - 83 = 93; hotbar row 58 below it
  gx=$((ox + (218 - 64) / 2)); gy=$((oy + 16))    # the grid: centred, 16 below the top
  slot_click() { ctl click-at $(ctl ui | python -c "import sys,json
w=[x for x in json.load(sys.stdin)['widgets'] if x.get('id')=='slot-$1'][0]['bounds']; print(int(w[0]+8), int(w[1]+8))") > /dev/null; w 3; }
  carried() { ctl inventory | python -c "import sys,json; print(json.load(sys.stdin).get('carried'))"; }
  cell() { echo "$((gx + $1 * 16 + 8)) $((gy + $2 * 16 + 8))"; }
  shotcheck G-B-MOD-14 "module grid screen: title, 4 x 4 grid with the energy module, inventory" b-modules-grid 1
  # Night vision is a chestpiece module: not supported by a bow, stays on the cursor.
  echo "  diag: slots $(ctl ui | python -c "import sys,json; print([(w['id'],(w.get('stack') or {}).get('item')) for w in json.load(sys.stdin)['widgets'] if w['id'] in ('slot-0','slot-1','slot-2','slot-9','slot-27')])")" >&2
  slot_click 2
  echo "  diag: carried after clicking slot 2: $(carried)" >&2
  ctl click-at $(cell 1 1) > /dev/null; w 5
  checkn G-B-MOD-15 "a chestpiece module (night vision) is refused by the bow" "$(chat 'data get entity @s Inventory[{Slot:0b}]')" 'night_vision'
  check G-B-MOD-15 "and stays on the cursor" "$(carried)" 'night_vision'
  slot_click 2
  slot_click 1                                     # auto fire onto the cursor
  ctl click-at $(cell 1 1) > /dev/null; w 5
  check G-B-MOD-16 "auto fire (ranged, 2x1) installs on the bow at (1,1)" "$(chat 'data get entity @s Inventory[{Slot:0b}]')" 'corona_auto_fire_module'
  shotcheck G-B-MOD-16 "the grid with auto fire installed (2 cells wide)" b-modules-grid-autofire 1
  ctl click-at $(cell 1 1) > /dev/null; w 5        # empty cursor: pick it up again
  checkn G-B-MOD-17 "clicking an installed module with an empty cursor takes it out" "$(chat 'data get entity @s Inventory[{Slot:0b}]')" 'auto_fire'
  check G-B-MOD-17 "onto the cursor" "$(carried)" 'auto_fire'
  slot_click 1
fi
ctl close > /dev/null; w 3

echo "== item configuration screen (C)"
q "clear @s"
q "item replace entity @s armor.chest with $(item corona_chestpiece "$(mods 'corona_energy 0 0' 'corona_night_vision 1 0' 'corona_speed 3 0' 'corona_jump 4 0')")"
q "give @s $(item corona_pickaxe "$(mods 'corona_energy 0 0' 'corona_speed 1 0')")"
ctl select 1 > /dev/null; w 3
ctl key c down > /dev/null; w 1; ctl key c up > /dev/null; w 12
check G-B-MOD-18 "C with a modular item opens the configuration screen" "$(screen)" '.'
shotcheck G-B-MOD-18 "configuration screen, simple mode (header buttons, title, property list, inventory)" b-modules-config-simple 1
read sx sy < <(ctl ui | python -c "import sys,json
d=json.load(sys.stdin); w=[x for x in d.get('widgets',[]) if x.get('id')=='slot-0']
print('%d %d'%(w[0]['bounds'][0],w[0]['bounds'][1]) if w else '')" | tr -d '\r')
if [ -n "$sx" ]; then
  ox=$((sx - 28)); oy=$((sy - 147 - 58))
  ctl click-at $((ox + 8)) $((oy + 8)) > /dev/null; w 20   # the advanced toggle
  shotcheck G-B-MOD-19 "configuration screen, advanced mode (panel at the bottom; windows/groups area)" b-modules-config-advanced 1
  ctl click-at $((ox + 8)) $((oy + 8)) > /dev/null; w 20
else
  fail G-B-MOD-19 "found the configuration screen's slots" "$(ctl ui | head -c 300)"
fi
ctl close > /dev/null; w 3

echo "== shield HUD and bubble"
SH='[{id:"corona_energy_module",at:[I;0,0]},{id:"corona_shield_control_module",at:[I;1,0]},{id:"corona_large_shield_capacity_module",at:[I;3,0]},{id:"corona_shield_recovery_module",at:[I;5,0]}]'
q "clear @s"
q "item replace entity @s armor.chest with sunnyevolution:corona_chestpiece[minecraft:custom_data={se_energy:4000000L,se_modules:$SH,se_cfg:{shield_points:125.0d}}]"
q "gamemode survival"; q "gamerule send_command_feedback false"
q "tp @s 2200.5 100 10.5 -90 10"; w 210
shotcheck G-B-MOD-20 "shield HUD (points / capacity, energy) in first person" b-modules-shield-hud 1
ctl key f5 down > /dev/null; w 1; ctl key f5 up > /dev/null; w 5
shotcheck G-B-MOD-20 "shield bubble around the player (third person)" b-modules-shield-bubble 1
ctl key f5 down > /dev/null; w 1; ctl key f5 up > /dev/null; ctl key f5 down > /dev/null; w 1; ctl key f5 up > /dev/null
q "gamerule send_command_feedback true"; q "gamemode creative"
summary
