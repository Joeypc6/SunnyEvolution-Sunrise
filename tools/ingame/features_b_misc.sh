#!/bin/bash
# Miscellaneous items and blocks, parity audit B (spec 11; 14 "Sky controller" and sensor visuals): magnet XP orbs
# and toggle key, bottled soul release, steady spawner persistence and the Eclipse fling, the solarium chest's
# furnace and auto-feed, sensor heads, the sky controller (redstone actions, show, screen), the particle emitter and
# the charging station. Built at x = 2200..2300, z = 40..80 (and z 150+ for the far spawner).
#   bash tools/ingame/features_b_misc.sh
# Ids G-B-MSC-*. Not scripted: the fluid flow gate's pass-through (no block with a fluid capability on both sides
# exists to feed and drain it), magnetSound (config + audio).
cd "$(dirname "$0")"
. ./features_lib.sh

safe_world
arena 2196 36 2250 82 10
arena 2250 36 2302 82 10
q "clear @s"
q "kill @e[type=!minecraft:player,x=2196,y=95,z=36,dx=106,dy=20,dz=46]"
q "tp @s 2200.5 100 40.5 0 20"; w 20
hand() { q "clear @s"; q "give @s $1"; ctl select 1 > /dev/null; w 2; }
hud() { ctl key f1 down > /dev/null; w 1; ctl key f1 up > /dev/null; w 2; }   # F1 hides / shows the HUD and chat
cnt() { res "execute if entity @e[type=minecraft:$1,x=$2,y=90,z=$3,dx=$4,dy=30,dz=$5]"; }

echo "== magnet: XP orbs (advanced magnet, survival)"
hand sunnyevolution:advanced_item_magnet
q "gamemode survival"
q "tp @s 2205.5 100 45.5 -90 -60"; w 4
sneak_click; w 4
q "xp set @s 0 points"; q "xp set @s 0 levels"; w 2
q "summon minecraft:experience_orb 2209.5 100 45.5 {Value:7s,Count:1}"
w 3
check G-B-MSC-1 "an orb 4 blocks away is absorbed at once" "$(cnt experience_orb 2208 44 2 2)" '^0$'
lv=$(res 'xp query @s levels'); pt=$(res 'xp query @s points')
check G-B-MSC-1 "its 7 XP are credited to the player (7 XP from 0 = level 1, 0 points; got level $lv, $pt points)" "$lv $pt" '^1 0$'
q "gamemode creative"

echo "== magnet toggle key (bound with options-set)"
k=$(ctl options-get | python -c "import sys,re; m=re.findall(r'key_key\.sunnyevolution\.toggle_magnet', sys.stdin.read()); print(m[0] if m else '')")
if [ -z "$k" ]; then echo "SKIP G-B-MSC-2 the magnet toggle key: its key option is not exposed to options-get/options-set (bind it in Controls by hand)"; else
  ctl options-set "$k" key.keyboard.m > /dev/null
  on() { ctl inventory | grep -o 'advanced_item_magnet.\{0,300\}' | grep -c 'se_on'; }
  b=$(on); ctl key m down > /dev/null; w 2; ctl key m up > /dev/null; w 5; a=$(on)
  check G-B-MSC-2 "the toggle key flips the magnet (on: $b -> $a)" "$b$a" '^10$|^01$'
  ctl options-set "$k" key.keyboard.unknown > /dev/null
fi

echo "== bottled soul: release"
q "gamemode survival"
hand 'sunnyevolution:bottled_soul[minecraft:custom_data={entity:"minecraft:cow"}] 2'
q "tp @s 2210.5 100 40.5 0 30"; w 4
ctl look-at 2210.5 100 43.5 > /dev/null; w 2
right_click; w 5
check G-B-MSC-3 "plain use does nothing" "$(cnt cow 2208 41 6 6)" '^0$'
ctl look-at 2210.5 100 43.5 > /dev/null
ctl key shift down > /dev/null; w 3; ctl look-at 2210.5 99.95 43.5 > /dev/null; w 2; right_click; w 3; ctl key shift up > /dev/null; w 5
check G-B-MSC-4 "sneak + use on the floor spawns the stored cow" "$(cnt cow 2208 41 6 6)" '^1$'
check G-B-MSC-4 "one soul used (survival; 2 -> 1)" "$(res 'data get entity @s Inventory[{Slot:0b}].count')" '^1$'
q "gamemode creative"
q "kill @e[type=minecraft:cow,x=2196,y=95,z=36,dx=106,dy=20,dz=46]"

echo "== steady spawner: Eclipse fling"
SP="2240 100 60"
q "setblock $SP sunnyevolution:steady_spawner"
q "tp @s 2240.5 100 57.5 0 25"; w 4
hand 'sunnyevolution:bottled_soul[minecraft:custom_data={entity:"minecraft:pig"}]'
ctl interact 2240 100 60 north > /dev/null; w 4
hand sunnyevolution:eclipse_core
ctl interact 2240 100 60 north > /dev/null; w 4
check G-B-MSC-5 "control: an Eclipse spawner with a pig soul" "$(num "$(nbt $SP tier)") $(nbt $SP soul)" '^3 .*pig'
q "tp @s 2240.5 112 48.5 0 40"; w 140          # start delay 100
n=$(cnt pig 2225 45 31 31)
check G-B-MSC-5 "it spawned pigs" "$n" '^[1-9]'
nfar=$(res "execute positioned 2240.5 100 60.5 if entity @e[type=minecraft:pig,distance=6..]")
check G-B-MSC-5 "Eclipse mobs are flung: some pigs landed more than 6 blocks out (spawn spread is +-4)" "$nfar" '^[1-9]'
q "setblock 2240 99 60 minecraft:redstone_block"; q "kill @e[type=minecraft:pig,x=2196,y=90,z=36,dx=106,dy=30,dz=46]"

echo "== steady spawner: 600-tick persistence (Radiant, zombies, player far away)"
q "difficulty easy"
q "forceload add 2280 150 2300 170"
q "fill 2280 99 150 2300 99 170 minecraft:stone"; q "fill 2280 100 150 2300 110 170 minecraft:air"
q "tp @s 2290.5 100 147.5 0 20"; w 20
q "setblock 2290 100 160 sunnyevolution:steady_spawner"
q "tp @s 2290.5 100 157.5 0 25"; w 4
hand 'sunnyevolution:bottled_soul[minecraft:custom_data={entity:"minecraft:zombie"}]'
ctl interact 2290 100 160 north > /dev/null; w 4
hand sunnyevolution:radiant_core
ctl interact 2290 100 160 north > /dev/null; w 4
check G-B-MSC-6 "control: a Radiant spawner with a zombie soul" "$(num "$(nbt 2290 100 160 tier)") $(nbt 2290 100 160 soul)" '^2 .*zombie'
q "tp @s 2290.5 100 147.5 0 20"; w 130
z0=$(cnt zombie 2280 150 21 21)
q "setblock 2290 99 160 minecraft:redstone_block"   # stop it: no new mobs
check G-B-MSC-6 "control: the Radiant spawner made zombies ($z0)" "$z0" '^[1-9]'
q "summon minecraft:zombie 2285.5 100 152.5"           # control: a plain zombie (no spawner)
q "tp @s 2290.5 100 20.5"; w 40                       # 140 blocks away: normal zombies would despawn at once
z1=$(cnt zombie 2280 150 21 21)
zc=$(res "execute if entity @e[type=minecraft:zombie,x=2285,y=99,z=152,dx=1,dy=2,dz=1]")
check G-B-MSC-6c "control: a plain zombie there despawns with the player 140 blocks away (left: $zc)" "$zc" '^0$'
check G-B-MSC-6 "within 600 ticks of spawning the zombies stay although the player is 140 blocks away ($z1)" "$z1" '^[1-9]'
w 600
z2=$(cnt zombie 2280 150 21 21)
check G-B-MSC-7 "after 600 ticks they are normal mobs again and despawn ($z2 left)" "$z2" '^0$'
q "kill @e[type=minecraft:zombie]"; q "forceload remove 2280 150 2300 170"; q "difficulty peaceful"
q "tp @s 2250.5 100 40.5 0 20"; w 20

echo "== solarium chest: furnace and auto-feed"
CH="2250 100 45"
q "setblock $CH sunnyevolution:solarium_chest"
q "data merge block $CH {E:1000000L,feed:1}"      # feed mode All
q "setblock 2250 101 45 minecraft:hopper[facing=down]"
ctl container 2250 101 45 raw_iron 4 > /dev/null
w 260
it=$(nbt $CH Items)
check G-B-MSC-8 "auto-feed (All) pulled the raw iron into the furnace and it smelted into the storage" "$it" 'iron_ingot'
checkn G-B-MSC-8 "no raw iron left" "$it" 'raw_iron'
e=$(num "$(nbt $CH E)")
if fgt 1000000 "$e"; then pass G-B-MSC-9 "smelting used energy (E $e)"; else fail G-B-MSC-9 "smelting used energy" "E $e"; fi
q "data merge block $CH {feed:0}"
ctl container 2250 101 45 raw_gold 2 > /dev/null
w 100
check G-B-MSC-10 "feed mode Off: raw gold in the storage is not smelted" "$(nbt $CH Items)" 'raw_gold'

echo "== sensor heads (visual)"
S="2260 100 45"
q "setblock $S sunnyevolution:entity_sensor"; q "setblock 2263 100 45 sunnyevolution:advanced_entity_sensor"
q "data merge block $S {E:512000L}"; q "data merge block 2263 100 45 {E:512000L}"
q "summon minecraft:pig 2261.5 100 49.5 {NoAI:1b,PersistenceRequired:1b}"
q "gamemode spectator"; q "gamerule send_command_feedback false"
q "tp @s 2261.5 101.5 42.5 0 25"; w 210
shotcheck G-B-MSC-11 "sensor heads turned towards the pig, sparks" b-misc-sensor-heads 1
q "tp @s 2264.5 101.5 49.5 180 25"; w 30
shotcheck G-B-MSC-11 "the same seen from the pig's side" b-misc-sensor-heads-2 1
q "gamerule send_command_feedback true"; q "gamemode creative"
q "kill @e[type=minecraft:pig,x=2196,y=90,z=36,dx=106,dy=30,dz=46]"

echo "== sky controller: redstone actions, show, screen"
SK="2270 100 60"
q "setblock $SK sunnyevolution:sky_controller"
q "data merge block $SK {E:8000000L,rs_action:1}"   # redstone action: Rain
q "weather clear"; w 5
q "setblock 2271 100 60 minecraft:redstone_block"
q "gamemode spectator"; q "gamerule send_command_feedback false"
q "tp @s 2270.5 103 53.5 0 20"; w 120
hud; shotcheck G-B-MSC-12 "sky controller show running (weather change, ~120 of 230 ticks)" b-misc-sky-show 1; hud
q "gamerule send_command_feedback true"; q "gamemode creative"
w 130
r=$(ctl state | python -c "import sys,json; print(json.load(sys.stdin)['weather']['raining'])")
check G-B-MSC-13 "a rising redstone edge runs the chosen action (Rain) after its 230-tick show" "$r" 'True|true'
check G-B-MSC-13 "it cost 256,000 E (8,000,000 -> 7,744,000)" "$(num "$(nbt $SK E)")" '^7744000$'
q "setblock 2271 100 60 minecraft:air"; w 5
q "data merge block $SK {rs_action:4}"               # Skip to noon
q "time set 1000"; w 5
q "setblock 2271 100 60 minecraft:redstone_block"
w 260
t=$(ctl state | python -c "import sys,json; print(json.load(sys.stdin)['time']['time_of_day'])")
if python -c "import sys; sys.exit(0 if 5800 <= $t <= 6100 else 1)"; then pass G-B-MSC-14 "Skip to noon: the time ran fast to ~5900 ($t)"; else fail G-B-MSC-14 "Skip to noon: the time ran fast to ~5900" "time $t"; fi
e=$(num "$(nbt $SK E)")
if python -c "import sys; sys.exit(0 if 7744000 - 4900*320 - 20000 <= $e <= 7744000 - 4900*320 + 20000 else 1)"; then pass G-B-MSC-14 "320 E per skipped tick (E $e)"; else fail G-B-MSC-14 "320 E per skipped tick" "E $e, expected about $((7744000 - 4900 * 320))"; fi
q "setblock 2271 100 60 minecraft:air"; q "time set 1000"; q "weather clear"
q "tp @s 2270.5 100 57.5 0 30"; w 4
ctl select 9 > /dev/null
ctl interact 2270 100 60 north > /dev/null; w 6
check G-B-MSC-15 "the sky controller screen opens" "$(screen)" '.'
shotcheck G-B-MSC-15 "sky controller screen (energy bar, Weather/Time tabs, buttons, redstone)" b-misc-sky-screen 1
ctl close > /dev/null

echo "== particle emitter"
PE="2275 100 45"
q "setblock $PE sunnyevolution:particle_emitter"
check G-B-MSC-16 "it places as a block" "$(res "execute if block $PE sunnyevolution:particle_emitter")" '^1$'
check G-B-MSC-16 "with no block entity (no function, spec 11)" "$(chat "data get block $PE")" 'not a block entity|is not|no block entity'
q "tp @s 2275.5 101 42.5 0 25"; w 30
hud; shotcheck G-B-MSC-16 "particle emitter block (texture, no particles)" b-misc-particle-emitter 1; hud

echo "== charging station"
CS="2285 101 45"
q "setblock 2285 100 45 sunnyevolution:creative_energy_source"   # energy from below
q "setblock $CS sunnyevolution:charging_station"
CAP='sunnyevolution:corona_capacitor[minecraft:custom_data={se_modules:[{id:"corona_energy_module",at:[I;0,0]}],se_energy:0L}]'
FULL='sunnyevolution:corona_capacitor[minecraft:custom_data={se_modules:[{id:"corona_energy_module",at:[I;0,0]}],se_energy:4000000L}]'
q "item replace block $CS container.0 with $CAP"
w 20
e=$(nbt $CS Items | grep -oE 'se_energy"?: *[0-9]+' | head -1 | grep -oE '[0-9]+$')
if fgt "${e:-0}" 0; then pass G-B-MSC-17 "a Charge holder charges its item from the block below (se_energy $e)"; else fail G-B-MSC-17 "a Charge holder charges its item from the block below" "$(nbt $CS Items | head -c 300)"; fi
# A second station: holder N discharges into an entity sensor below.
CS2="2290 101 45"
q "setblock 2290 100 45 sunnyevolution:entity_sensor"; q "data merge block 2290 100 45 {range:1}"
q "setblock $CS2 sunnyevolution:charging_station"
q "data merge block $CS2 {modes:[I;1,0,0,0]}"
q "item replace block $CS2 container.0 with $FULL"
w 20
s=$(num "$(nbt 2290 100 45 E)")
if fgt "$s" 0; then pass G-B-MSC-18 "a Discharge holder pushes its item's energy into the block below (sensor E $s)"; else fail G-B-MSC-18 "a Discharge holder pushes into the block below" "sensor E $s; modes $(nbt $CS2 modes)"; fi
q "item replace block $CS2 container.1 with $CAP"     # holder E: Charge, fed by the Discharge holder
w 20
e=$(nbt $CS2 Items | grep -oE 'se_energy"?: *[0-9]+' | sed -n 2p | grep -oE '[0-9]+$')
if fgt "${e:-0}" 0; then pass G-B-MSC-18 "and into the station's Charge holder (se_energy $e)"; else fail G-B-MSC-18 "and into the station's Charge holder" "$(nbt $CS2 Items | head -c 300)"; fi
q "data merge block $CS2 {redstone:1}"                  # with signal; none: nothing moves
it_e() { nbt $CS2 Items | grep -oE 'se_energy"?: *[0-9]+' | head -1 | grep -oE '[0-9]+$'; }
w 2; s1=$(it_e); w 20; s2=$(it_e)
check G-B-MSC-19 "redstone 'with signal' and no signal: the Discharge holder's item keeps its energy ($s1 -> $s2)" "$s2" "^$s1\$"
q "item replace block $CS container.1 with minecraft:dirt"
checkn G-B-MSC-20 "a non-energy item is refused by a holder" "$(nbt $CS Items)" 'dirt'
q "setblock 2286 101 45 minecraft:hopper[facing=west]"
q "item replace block 2286 101 45 container.0 with $CAP"
w 30
check G-B-MSC-20 "a hopper at the east face fills the east holder (slot 1)" "$(nbt $CS Items)" 'Slot: *1b'
q "tp @s 2285.5 102 43.5 0 45"; w 4
ctl select 9 > /dev/null
ctl interact 2285 101 45 up > /dev/null; w 6      # the top face: no holder there, so the screen opens
check G-B-MSC-21 "the charging station screen opens" "$(screen)" '.'
shotcheck G-B-MSC-21 "charging station screen (4 holders, mode buttons, bars, balance)" b-misc-charging-screen 1
ctl close > /dev/null
q "tp @s 2287.5 102 41.5 20 25"; w 20
hud; shotcheck G-B-MSC-22 "charging station with its items shown on the faces" b-misc-charging-station 1; hud
summary
