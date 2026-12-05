#!/bin/bash
# Stellar reactor, parity audit B (spec 08 "Energy output", "Blocks inside the core", "Beyond hope", "Large
# explosion"; 14 reactor injector emitters, meltdown look). Two reactors at x = 2300 (full core: output and burning
# blocks) and x = 2450 (one ingot: a deliberate meltdown and its radius-50 blast, far from everything else).
#   SE_TIMEOUT=900 bash tools/ingame/features_b_reactor.sh      (the meltdown alone takes up to ~5 minutes)
# Ids G-B-RX-* (no tests.md ids). Not scripted: the small blast and the reactor config keys (the config is read once
# at server start: they need a restart with an edited sunnyevolution.toml).
cd "$(dirname "$0")"
. ./features_lib.sh

safe_world
q "clear @s"

# build CX CY CZ: core, four stabilizers in a "+" on the XZ plane 5 out, an injector 4 above facing down, the
# creative source behind it (5 above), a glass block to stand on.
build() {
  local x=$1 y=$2 z=$3
  q "tp @s $x.5 120 $((z - 14)).5"; w 40               # load and generate the chunks first (a fresh world)
  arena $((x - 12)) $((z - 12)) $((x + 12)) $((z + 12)) 14
  q "setblock $x $y $z sunnyevolution:stellar_reactor_core"
  q "setblock $((x - 5)) $y $z sunnyevolution:reactor_stabilizer[facing=east]"
  q "setblock $((x + 5)) $y $z sunnyevolution:reactor_stabilizer[facing=west]"
  q "setblock $x $y $((z - 5)) sunnyevolution:reactor_stabilizer[facing=south]"
  q "setblock $x $y $((z + 5)) sunnyevolution:reactor_stabilizer[facing=north]"
  q "setblock $x $((y + 4)) $z sunnyevolution:reactor_field_injector[facing=down]"
  q "setblock $x $((y + 5)) $z sunnyevolution:creative_energy_source"
  q "setblock $((x + 2)) $((y - 1)) $((z + 2)) minecraft:glass"
}
rstate() { nbt $CX $CY $CZ state; }
rnum() { num "$(nbt $CX $CY $CZ "$1")"; }
open_core() {
  ctl close > /dev/null; ctl select 9 > /dev/null; q "gamemode creative"
  q "tp @s $((CX + 2)).5 $CY $((CZ + 2)).5 135 20"; w 5
  ctl interact $CX $CY $CZ south > /dev/null; w 6
  read ox oy < <(origin 12 138)
}
btn() { ctl click-at $((ox + 210)) $((oy + $1)) > /dev/null; w 5; }   # 207 Charge / Shut down, 191 Activate
fuel_in() {  # fuel_in SLOT: put the stack in hotbar slot 1 into fuel slot SLOT (0 blocks, 1 ingots)
  ctl click-slot 0 > /dev/null; w 3
  ctl click-at $((ox + 183 + $1 * 18 + 8)) $((oy + 158)) > /dev/null; w 5
}
start() {  # charge and activate the reactor at CX CY CZ; true when Running
  btn 207; w 60; btn 191; w 5
  [ "$(rstate)" = running ]
}
view() { q "gamemode spectator"; q "gamerule send_command_feedback false"; q "tp @s $1 $2 $3 $4 $5"; w 210; }
unview() { q "gamerule send_command_feedback true"; q "gamemode creative"; }

echo "== full core: energy output and blocks inside the core"
CX=2300; CY=105; CZ=10
emergency() { for p in "2300 105 10" "2450 105 10"; do set -- $p
  case "$(nbt $1 $2 $3 state)" in running|stopping|warming_up) [ "$1" = 2300 ] && q "setblock $1 $2 $3 minecraft:air";; esac; done; }
trap emergency EXIT
build $CX $CY $CZ
# An energy store behind the east stabilizer (away from the core): an entity sensor (512,000 E).
q "setblock $((CX + 6)) $CY $CZ sunnyevolution:entity_sensor"
q "data merge block $((CX + 6)) $CY $CZ {range:1}"
w 25
check G-B-RX-0 "control: the structure is valid (cold)" "$(rstate)" '^cold$'
q "give @s sunnyevolution:radiant_solarium_block 8"
open_core
if [ -z "$ox" ]; then fail G-B-RX-0 "found the reactor screen" "$(ctl ui | head -c 200)"; summary; exit 1; fi
fuel_in 0
check G-B-RX-0 "8 blocks inserted (Ft 10,368)" "$(rnum fuel)" '^10368(\.0+)?$'
# Blocks 1 and 2 from the core (r = floor(1.05 d / 2) = 2 for Ft 10,368 at 2,500 degrees: distance - 0.5 < 2).
q "setblock $((CX - 1)) $CY $CZ minecraft:oak_planks"
q "setblock $CX $CY $((CZ - 2)) minecraft:oak_planks"
q "setblock $CX $((CY - 3)) $CZ minecraft:oak_planks"   # 3 away: outside the sphere
if start; then pass G-B-RX-1 "the full core runs"; else fail G-B-RX-1 "the full core runs" "state $(rstate)"; fi
ctl close > /dev/null
w 60
e=$(num "$(nbt $((CX + 6)) $CY $CZ E)")
if fgt "$e" 0; then pass G-B-RX-2 "a running stabilizer pushes energy into the block behind it (sensor E $e)"; else fail G-B-RX-2 "a running stabilizer pushes energy into the block behind it" "sensor E $e, state $(rstate)"; fi
view $((CX + 0)).5 $((CY + 1)).5 $((CZ - 4)).5 0 15
shotcheck G-B-RX-4 "blocks inside the core burning (flames) next to the running core" b-reactor-burning 1
shotcheck G-B-RX-5 "running full core: injector emitter beam/particles above the core" b-reactor-injector 1
unview
w 160
echo "  temp $(rnum temp) (r = 2 while temp < 11,250 for Ft 10,368)"
check G-B-RX-6 "a block 1 from the core is removed after burning" "$(bs $((CX - 1)) $CY $CZ)" 'air'
check G-B-RX-6 "a block 2 from the core is removed after burning" "$(bs $CX $CY $((CZ - 2)))" 'air'
check G-B-RX-6 "a block 3 away (outside the sphere) stays" "$(bs $CX $((CY - 3)) $CZ)" 'oak_planks'
# Shut down; if it is still hot when the time is up the trap removes the core.
open_core; btn 207; ctl close > /dev/null
q "setblock $((CX + 6)) $CY $CZ minecraft:air"

echo "== one ingot: meltdown and the large blast (R = 50)"
CX=2450; CY=105; CZ=10
build $CX $CY $CZ
q "forceload add 2390 -50 2510 70"
for x in 2410 2430 2470 2490; do q "setblock $x 100 10 minecraft:stone_bricks"; done   # markers 20 and 40 out
q "setblock 2450 105 -60 minecraft:gold_block"   # 70 out: beyond R
q "summon minecraft:pig 2470.5 100 20.5 {NoAI:1b,PersistenceRequired:1b}"
w 25
q "give @s sunnyevolution:radiant_solarium_ingot 1"
open_core
fuel_in 1
check G-B-RX-7 "1 ingot inserted (Ft 144)" "$(rnum fuel)" '^144(\.0+)?$'
if start; then pass G-B-RX-7 "it runs"; else fail G-B-RX-7 "it runs" "state $(rstate)"; fi
ctl close > /dev/null
# Starve the field: no source behind the injector, a sink behind a stabilizer (low saturation = fast drain, heat).
q "setblock $CX $((CY + 5)) $CZ minecraft:air"
s1=$(rnum sat)
q "setblock $((CX + 6)) $CY $CZ sunnyevolution:creative_energy_source"
w 10; s2=$(rnum sat)
if fgt "$s1" "$s2"; then pass G-B-RX-3 "a sink (creative source) behind a stabilizer drains the saturation ($s1 -> $s2)"; else fail G-B-RX-3 "a sink behind a stabilizer drains the saturation" "$s1 -> $s2"; fi
st=""; for i in $(seq 40); do st=$(rstate); [ "$st" = beyond_hope ] && break; sleep 3; done
check G-B-RX-8 "the field fails while hot: Beyond hope" "$st" '^beyond_hope$'
q "tp @s 2450.5 140 -60 0 25"; w 5
view 2450.5 108 -2.5 0 12
shotcheck G-B-RX-9 "meltdown look (bright unstable core)" b-reactor-meltdown 1
unview
q "tp @s 2450.5 140 -120 0 0"; w 5      # far out of the blast and its waves (R 50, waves to 1.2 x 50)
melt=$(nbt $CX $CY $CZ melt); echo "  melt: $melt"
check G-B-RX-10 "a large blast was planned with radius 50 (Ft 144 -> 50 x reactorBlastScale 1)" "$melt" 'radius: *50'
# Items lying around before the blast (other tests' leftovers) must not count as its drops.
q "kill @e[type=minecraft:item,x=2390,y=40,z=-50,dx=120,dy=120,dz=120]"
q "kill @e[type=!minecraft:player,type=!minecraft:pig,x=2390,y=40,z=-50,dx=120,dy=120,dz=120]"   # other mobs' drops (squid ink...) are not block drops
gone=""; for i in $(seq 120); do
  [ -z "$(bs $CX $CY $CZ | grep stellar_reactor_core)" ] && { gone=1; break; }
  sleep 3
done
check G-B-RX-11 "the core detonates within the countdown (<= 1200 + 2399 + 1200 ticks)" "${gone:-0}" '^1$'
w 100
q "tp @s 2450.5 140 -70 0 30"; w 40
check G-B-RX-11 "the core block is gone" "$(bs $CX $CY $CZ)" 'air'
checkn G-B-RX-12 "the crater: the stone-brick markers 20 blocks out are destroyed" "$(bs 2430 100 10)$(bs 2470 100 10)" 'stone_bricks'
check G-B-RX-12 "a block 70 out (beyond R 50) stays" "$(res 'execute if block 2450 105 -60 minecraft:gold_block')" '^1$'
check G-B-RX-13 "entity waves: the pig 22 blocks away is dead" "$(res 'execute if entity @e[type=minecraft:pig,x=2440,y=60,z=0,dx=60,dy=80,dz=40]')" '^0$'
BOX='x=2390,y=40,z=-50,dx=120,dy=120,dz=120'
# Block drops only: mobs killed by the entity waves drop their loot as usual.
items=0; seen=""
for id in stone cobblestone dirt grass_block stone_bricks gold_block glass sand gravel andesite diorite granite \
          deepslate cobbled_deepslate tuff snow_block snowball ice packed_ice blue_ice oak_log birch_log spruce_log \
          cherry_log coal iron_ore raw_iron copper_ore raw_copper flint clay_ball \
          sunnyevolution:reactor_stabilizer sunnyevolution:reactor_field_injector sunnyevolution:stellar_reactor_core \
          sunnyevolution:creative_energy_source; do
  case $id in *:*) full=$id;; *) full=minecraft:$id;; esac
  n=$(res "execute if entity @e[type=minecraft:item,$BOX,nbt={Item:{id:\"$full\"}}]")
  [ "${n:-0}" -gt 0 ] 2>/dev/null && { items=$((items + n)); seen="$seen $full x$n"; }
done
check G-B-RX-13 "no drops from destroyed blocks (block items found:${seen:- none})" "$items" '^0$'
view 2450.5 150 -50.5 0 35
shotcheck G-B-RX-14 "the crater after the large blast" b-reactor-crater 1
unview
q "forceload remove 2390 -50 2510 70"
trap - EXIT
summary
