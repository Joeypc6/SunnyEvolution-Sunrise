#!/bin/bash
# Stellar reactor in the running sunnymain test game (spec 08, 13 "Stellar reactor screen", 14; tests.md T-RX-*,
# T-VIS-5). Builds a reactor at x = 100, checks the structure rules, puts fuel in through the screen, charges it from
# a creative energy source behind the field injector, runs it and shuts it down. It never melts down: the source
# keeps the field full the whole time and the core is removed (no blast) if anything goes wrong.
#   bash tools/ingame/features_reactor.sh
# Not scripted (would need a meltdown or a config change and a restart): T-RX-11 (Beyond hope and the four power-4
# blasts), T-RX-13 (reactorSmallBlastOnly), T-RX-25 (the large blast's rings and waves). T-RX-14's automatic stop
# needs temp < 2500 while Running, but one push of the 1e9 E/t source jumps the warm-up temperature to its 2500 cap,
# so only the fail-safe toggle is checked. T-RX-26's "20 blocks away" packet can't be sent (the screen closes beyond
# 16 blocks first, which is what is checked).
cd "$(dirname "$0")"
. ./features_lib.sh

# Layout: core C, four stabilizers in a "+" on the XZ plane 5 blocks out, each facing the core; one field injector
# 4 above facing down; the creative source first on the injector's core-facing side (T-RX-20), then on its back.
CX=100; CY=105; CZ=10
core="$CX $CY $CZ"
inj="$CX $((CY + 4)) $CZ"
plat="102.5 105 12.5"   # a glass block under the player, beside the core (on no scan line)

rstate() { nbt $CX $CY $CZ state; }
rnum() { num "$(nbt $CX $CY $CZ "$1")"; }
emergency() {
  local s; s=$(rstate)
  case "$s" in running|stopping|warming_up)
    echo "  safety: removing the core in state $s (no blast: the live state goes with the block)"
    q "setblock $CX $CY $CZ minecraft:air";;
  esac
}
trap emergency EXIT
stand() { q "gamemode creative"; q "tp @s $plat 135 20"; w 5; }
open_core() { ctl close > /dev/null; ctl select 9 > /dev/null; stand; ctl interact $CX $CY $CZ south > /dev/null; w 6; }
# The chat would cover the core: no command feedback while shooting, and look down 22 degrees so the core (12 degrees
# below the eye) sits above the middle of the picture.
view() { q "gamemode spectator"; q "gamerule send_command_feedback false"; q "tp @s 100.5 107.5 -1.5 0 22"; w 210; }  # chat lines fade after 200 ticks

safe_world
arena 88 -4 114 24 14
q "clear @s"

echo "== structure (T-RX-19)"
q "setblock $CX $CY $CZ sunnyevolution:stellar_reactor_core"
q "setblock 95 $CY $CZ sunnyevolution:reactor_stabilizer[facing=east]"
q "setblock $CX $CY 5 sunnyevolution:reactor_stabilizer[facing=south]"
q "setblock $CX $CY 15 sunnyevolution:reactor_stabilizer[facing=north]"
q "setblock $inj sunnyevolution:reactor_field_injector[facing=down]"
q "setblock 102 104 12 minecraft:glass"
# The fourth (east) stabilizer at each distance; the core scans every 10 ticks and on a nearby placement.
east=""
for d in 3 8 4 7 5; do
  [ -n "$east" ] && q "setblock $east minecraft:air"
  east="$((CX + d)) $CY $CZ"
  q "setblock $east sunnyevolution:reactor_stabilizer[facing=west]"
  w 25
  s=$(rstate)
  if [ $d -lt 4 ] || [ $d -gt 7 ]; then
    check T-RX-19 "a stabilizer at distance $d is ignored (core invalid)" "$s" '^invalid$'
  else
    check T-RX-19 "a stabilizer at distance $d counts (core cold)" "$s" '^cold$'
  fi
done
check G-RX-1 "the injector is bound to its core" "$(nbt $inj core)" "$CX.*$CY.*$CZ|-?[0-9]"
check G-RX-2 "the core lists 5 components" "$(nbt $CX $CY $CZ comps)" '([0-9-]+[, ]+){24}'
# A comparator behind the west stabilizer (comparator facing points at its input).
q "setblock 94 104 $CZ minecraft:stone"
q "setblock 94 $CY $CZ minecraft:comparator[facing=east]"

view; shotcheck T-VIS-5 "cold reactor: a dark, still sphere" reactor-cold 2; q "gamerule send_command_feedback true"

echo "== fuel through the screen (T-RX-2, T-RX-21)"
q "give @s sunnyevolution:radiant_solarium_nugget 8"
q "give @s sunnyevolution:radiant_solarium_ingot 3"
open_core
check G-RX-3 "the core's screen opens" "$(screen)" '.'
read ox oy < <(origin 12 138)
if [ -z "$ox" ]; then
  fail T-RX-21 "found the reactor screen's player inventory (slot-9)" "$(ctl ui | head -c 300)"
  summary; exit 1
fi
echo "  screen origin $ox $oy"
fx() { echo $((ox + 183 + $1 * 18 + 8)); }       # fuel slot k (0 blocks, 1 ingots, 2 nuggets) x centre
FY=$((oy + 158))                                  # "Fuel (in)" row y centre
btn() { ctl click-at $((ox + 210)) $((oy + $1)) > /dev/null; w 5; }   # button column: 207 Charge/Shut down, 191 Activate, 175 Fail-safe
carried() { ctl menu | python -c "import sys,json; d=json.load(sys.stdin); print(d.get('carried'))"; }
ctl click-slot 0 > /dev/null; w 3           # 8 nuggets on the cursor
ctl click-at $(fx 2) $FY > /dev/null; w 5
check T-RX-21 "left click with 8 nuggets inserts 8 x 16 units" "$(rnum fuel)" '^128(\.0+)?$'
btn 207
check T-RX-2 "Charge is refused with Ft = 128 < 144" "$(rstate)" '^cold$'
ctl click-slot 1 > /dev/null; w 3           # 3 ingots on the cursor
ctl click-at $(fx 0) $FY right > /dev/null; w 5
check T-RX-21 "right click inserts 1 ingot (128 + 144)" "$(rnum fuel)" '^272(\.0+)?$'
ctl click-at $(fx 0) $FY > /dev/null; w 5
check T-RX-21 "left click inserts the other 2 ingots (560 units)" "$(rnum fuel)" '^560(\.0+)?$'
check T-RX-21 "the cursor is empty after inserting" "$(carried)" '^None$|^null$|^$'
ctl click-at $(fx 1) $FY > /dev/null; w 5
check T-RX-21 "an empty hand on the ingot slot takes floor(432/144) = 3 ingots" "$(rnum fuel)" '^128(\.0+)?$'
check T-RX-21 "the 3 ingots are on the cursor" "$(carried)" 'radiant_solarium_ingot'
ctl click-at $(fx 1) $FY > /dev/null; w 5
check T-RX-21 "and go back in" "$(rnum fuel)" '^560(\.0+)?$'
ctl key shift down > /dev/null; ctl click-at $(fx 1) $FY > /dev/null; ctl key shift up > /dev/null; w 5
check T-RX-21 "a shift-click on a fuel slot does nothing" "$(rnum fuel)" '^560(\.0+)?$'

echo "== charge (T-RX-20, T-RX-1, T-RX-26)"
# The source on the injector's front (core side, distance 3 from the core: not scanned, so the structure holds).
q "setblock $CX $((CY + 3)) $CZ sunnyevolution:creative_energy_source"
w 15
check G-RX-4 "the reactor stays valid with the source between core and injector" "$(rstate)" '^cold$'
btn 207
check T-RX-26 "Charge from the open screen 3 blocks away: Warming up" "$(rstate)" '^warming_up$'
w 40
check T-RX-20 "energy on the injector's core-facing side is not accepted (field 0)" "$(rnum field)" '^0(\.0+)?$'
mf=$(rnum max_field); ms=$(rnum max_sat)
check T-RX-1 "maxField = Ft x 96.4506 x 100 (Ft 560: 5,401,234.57)" "$mf" '^5401234\.5'
check T-RX-1 "maxSat = floor(Ft x 96.4506 x 1000) = 54,012,345" "$ms" '^54012345$'
ctl close > /dev/null
q "setblock $CX $((CY + 3)) $CZ minecraft:air"
q "setblock $CX $((CY + 5)) $CZ sunnyevolution:creative_energy_source"
w 30
f=$(rnum field); sat=$(rnum sat); t=$(rnum temp)
if fge "$f" "$(python -c "print($mf/2)")"; then pass G-RX-5 "the back face takes energy: field reached half ($f)"; else fail G-RX-5 "the back face takes energy: field reached half" "field $f of $mf"; fi
if fge "$sat" "$(python -c "print($ms//2)")"; then pass G-RX-5 "saturation reached half ($sat)"; else fail G-RX-5 "saturation reached half" "sat $sat of $ms"; fi
if fge "$t" 2000; then pass G-RX-5 "warm-up heat reached 2000 ($t)"; else fail G-RX-5 "warm-up heat reached 2000" "temp $t"; fi
view; shotcheck T-VIS-5 "warming up (charging)" reactor-charging 2; q "gamerule send_command_feedback true"

echo "== run (T-VIS-5, comparator, T-RX-24)"
open_core
btn 191
check G-RX-6 "Activate: Running" "$(rstate)" '^running$'
w 60
f=$(rnum field)
if fge "$f" "$(python -c "print($mf*0.9)")"; then
  pass G-RX-7 "the field stays above 90 % while Running ($f of $mf)"
else
  fail G-RX-7 "the field stays above 90 % while Running" "field $f of $mf"
  emergency; summary; exit 1
fi
t=$(rnum temp)
want=$(python -c "print(max(0,min(15,int($t/10000*15))))")
got=$(num "$(nbt 94 $CY $CZ OutputSignal)")
check G-RX-8 "a comparator behind a stabilizer reads Temperature mode (floor($t/10000 x 15) = $want, +-1)" "$got" "^($((want - 1))|$want|$((want + 1)))$"
# Comparator mode from a component's screen: open from the south stabilizer, open the panel, pick "Field" (row 2).
ctl close > /dev/null; stand
ctl interact $CX $CY 15 north > /dev/null; w 6
ctl click-at $((ox + 210)) $((oy + 152)) > /dev/null; w 4
ctl click-at $((ox + 136)) $((oy + 134)) > /dev/null; w 5
check G-RX-9 "mode set from the stabilizer's screen: Field (mode 2)" "$(num "$(nbt $CX $CY 15 mode)")" '^2$'
# From the core the mode button is disabled: the same clicks change nothing.
open_core
ctl click-at $((ox + 210)) $((oy + 152)) > /dev/null; w 4
ctl click-at $((ox + 136)) $((oy + 162)) > /dev/null; w 5
check T-RX-24 "opened from the core, the mode panel changes nothing" "$(num "$(nbt $CX $CY 15 mode)")" '^2$'
btn 175
check G-RX-10 "the fail-safe button turns fail_safe on" "$(nbt $CX $CY $CZ fail_safe)" '^(1b|true|1)$'
shotcheck G-RX-11 "the reactor screen while Running (gauges, status, buttons)" reactor-screen-running 1
ctl close > /dev/null
view; shotcheck T-VIS-5 "running: orange core in a blue shell, three stabilizer beams at full field" reactor-running 2; q "gamerule send_command_feedback true"

echo "== access distance (T-RX-26)"
open_core
q "tp @s 100.5 100 32"; w 10
check T-RX-26 "the screen closes 20+ blocks from the core (no packet from there)" "$(screen)" '^(playing)?$'

echo "== shut down"
open_core
btn 207
check G-RX-12 "Shut down: Stopping" "$(rstate)" '^stopping$'
ctl close > /dev/null
# Stopping first fills the saturation (generation (1 - s) x maxGen: about 30 s from half to 99 %), then cools 1.3
# a tick (1 - c, c = -0.3). Wait as long as the 4-minute budget allows; if it is still Stopping, the trap removes the
# core (no blast) and T-RX-15 fails with the temperatures seen.
t1=$(rnum temp); temps="$t1"
while [ $(( $(date +%s) - T0 )) -lt 215 ]; do
  s=$(rstate); { [ "$s" = cooling ] || [ "$s" = cold ]; } && break
  sleep 5; temps="$temps $(rnum temp | cut -d. -f1)"
done
check T-RX-15 "Stopping at temp <= 2001 becomes Cooling (temps seen: $(echo $temps | tr ' ' '\n' | tail -4 | tr '\n' ' '))" "$(rstate) $temps" '^(cooling|cold) '
view; shotcheck T-VIS-5 "cooling reactor" reactor-cooling 2; q "gamerule send_command_feedback true"
q "gamemode creative"
summary
