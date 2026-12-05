#!/bin/bash
# M3 devices in the running sunnymain test game (spec 11 "Entity sensors", "Flow gates", "Rain sensor",
# "Signal dial"; STATUS.md "M3 devices" in-game checks). Built at x = 400..460.
#   bash tools/ingame/features_devices.sh
# No tests.md ids cover these; the ids are G-SEN-*, G-GATE-*, G-RAIN-*, G-DIAL-*.
# Not scripted: the filter editor's nodes (Item node ghost slot, tag mode) need many custom-drawn clicks; the
# fluid gate's pass-through needs a fluid store with a capability on both sides (no vanilla block has one), so only
# its screen is checked; Pulse mode's 2-tick hold is shorter than a ctl round trip.
cd "$(dirname "$0")"
. ./features_lib.sh

safe_world
arena 396 0 456 22 6
q "clear @s"
far() { q "tp @s 446.5 100 20.5"; w 4; }    # on the floor, 36+ blocks from the sensors: outside every range

echo "== entity sensors"
S1="400 100 10"; S2="410 100 10"; S3="404 100 14"
q "setblock $S1 sunnyevolution:entity_sensor"
q "setblock $S2 sunnyevolution:advanced_entity_sensor"
q "setblock $S3 sunnyevolution:entity_sensor"
# Energy by NBT (read every tick): enough for many scans (range 10 costs 3,952 E a scan). S3 stays empty.
q "data merge block $S1 {E:512000L}"
q "data merge block $S2 {E:512000L}"
far; w 45
check G-SEN-1 "basic sensor, nothing in range: power 0" "$(bs $S1)" 'power=0'
check G-SEN-1 "advanced sensor, nothing in range: power 0" "$(bs $S2)" 'power=0'
q "summon minecraft:pig 405.5 100 10.5 {NoAI:1b,PersistenceRequired:1b}"
w 120  # the rain level fades about 80 ticks after "weather clear" (raining = level > 0.2)
check G-SEN-2 "basic sensor, a pig 5 blocks away (empty filter, min 1 max 1): power 15" "$(bs $S1)" 'power=15'
check G-SEN-2 "advanced sensor, a pig 5 blocks away: power 15" "$(bs $S2)" 'power=15'
check G-SEN-3 "a sensor without energy does not scan: power 0" "$(bs $S3)" 'power=0'
e=$(num "$(nbt $S1 E)")
if fgt 512000 "$e" && fgt "$e" 0; then pass G-SEN-4 "scans cost energy (E $e < 512000)"; else fail G-SEN-4 "scans cost energy" "E $e"; fi
q "kill @e[type=minecraft:pig,x=396,y=99,z=0,dx=60,dy=10,dz=22]"
w 120  # the rain level fades about 80 ticks after "weather clear" (raining = level > 0.2)
check G-SEN-5 "the pig gone: basic sensor back to power 0" "$(bs $S1)" 'power=0'
# Screens: 2-pixel plates, so look at the plate and right-click (interact ... up aims at a full block's top).
for s in "$S1 entity_sensor" "$S2 advanced_entity_sensor"; do
  set -- $s
  q "tp @s $1.5 100 $(($3 - 3)).5 0 40"; w 4
  ctl look-at $1.5 100.07 $3.5 > /dev/null; w 2
  right_click; w 6
  check G-SEN-6 "the $4 screen opens" "$(screen)" '.'
  shotcheck G-SEN-6 "the $4 screen (filter editor, energy bar, Range/Min/Max/Rate/Mode row)" "devices-screen-$4" 1
  ctl close > /dev/null; w 2
done

echo "== rain sensor"
R1="430 100 10"; R2="434 100 10"
q "setblock 431 100 10 minecraft:redstone_lamp"
q "setblock $R1 sunnyevolution:rain_sensor"
q "setblock $R2 sunnyevolution:rain_sensor"
q "setblock 434 102 10 minecraft:stone"           # R2 under a roof: no sky
w 30
check G-RAIN-1 "clear weather: inactive" "$(bs $R1)" 'active=false'
q "weather rain"
w 120  # the rain level fades about 80 ticks after "weather clear" (raining = level > 0.2)
check G-RAIN-2 "rain with sky access: active" "$(bs $R1)" 'active=true'
check G-RAIN-3 "the lamp beside it is lit (signal 15)" "$(bs 431 100 10)" 'lit=true'
check G-RAIN-4 "rain under a roof: inactive" "$(bs $R2)" 'active=false'
q "tp @s 430.5 101 7.5 0 30"; w 4
shotcheck G-RAIN-5 "active rain sensor (active top, dust at a corner)" devices-rain-active 1
q "weather clear"
w 120  # the rain level fades about 80 ticks after "weather clear" (raining = level > 0.2)
check G-RAIN-6 "clear again: inactive" "$(bs $R1)" 'active=false'

echo "== signal dial"
D="440 100 10"
q "setblock 441 100 10 minecraft:redstone_lamp"
q "setblock $D sunnyevolution:signal_dial[facing=up]"
w 5
check G-DIAL-1 "placed dial: strength 0" "$(bs $D)" 'power=0'
q "tp @s 440.5 100 7.5 0 40"; w 4
ctl select 9 > /dev/null
ctl look-at 440.5 100.03 10.5 > /dev/null; w 2
for i in 1 2 3; do right_click; w 4; done
check G-DIAL-2 "three uses: strength 3" "$(bs $D)" 'power=3'
check G-DIAL-3 "the lamp beside it is lit" "$(bs 441 100 10)" 'lit=true'
check G-DIAL-4 "the strength is shown to the player" "$(msgs 5)" 'Signal strength: 3|signal_dial.strength'
# Vanilla skips the block's use on sneak + use while the player holds anything: empty both hands first. Crouching
# lowers the eye, so aim after crouching (an aim taken standing passes over the thin dial).
q "item replace entity @s weapon.mainhand with air"; q "item replace entity @s weapon.offhand with air"
dial_sneak() { ctl key shift down > /dev/null; w 3; ctl look-at 440.5 100.03 10.5 > /dev/null; w 2; right_click; w 2; ctl key shift up > /dev/null; w 2; }
dial_sneak; w 2
check G-DIAL-5 "sneak + use: strength 2" "$(bs $D)" 'power=2'
dial_sneak; dial_sneak; dial_sneak; w 2
check G-DIAL-6 "sneak + use at 0 wraps to 15" "$(bs $D)" 'power=15'
shotcheck G-DIAL-7 "dial at 15 (knob turned)" devices-dial 1
q "setblock 440 99 10 minecraft:air"
w 4
check G-DIAL-8 "the support removed: the dial breaks" "$(bs $D)" 'air'
q "setblock 440 99 10 minecraft:stone"

echo "== flow gates"
G="450 100 10"; T="451 100 10"
q "setblock 449 100 10 sunnyevolution:creative_energy_source"
q "setblock $G sunnyevolution:energy_flow_gate[facing=east]"   # back (input) west on the source, front east
q "setblock $T sunnyevolution:entity_sensor"                     # an energy store to fill (512,000 E)
q "data merge block $T {range:1}"
w 30
check G-GATE-1 "default 0/0: closed, nothing passes" "$(num "$(nbt $T E)")" '^0$'
q "data merge block $G {high:20000L,low:1000L}"
q "data merge block $T {E:0L}"
w 10
ea=$(num "$(nbt $T E)")
if fgt "$ea" 0 && fgt 60000 "$ea"; then pass G-GATE-2 "no signal: the low rate passes (1000 E/t; $ea in ~10 ticks)"; else fail G-GATE-2 "no signal: the low rate passes" "E $ea after ~10 ticks"; fi
q "setblock 450 100 11 minecraft:redstone_block"
w 4
q "data merge block $T {E:0L}"
w 10
eb=$(num "$(nbt $T E)")
if fgt "$eb" 100000; then pass G-GATE-3 "signal 15: the high rate passes (20000 E/t; $eb in ~10 ticks)"; else fail G-GATE-3 "signal 15: the high rate passes" "E $eb after ~10 ticks"; fi
check G-GATE-4 "the gate saved its signal 15" "$(num "$(nbt $G signal)")" '^15$'
q "setblock 450 100 11 minecraft:air"
q "setblock 455 100 10 sunnyevolution:fluid_flow_gate[facing=east]"
for g in "450 energy_flow_gate" "455 fluid_flow_gate"; do
  set -- $g
  q "tp @s $1.5 100 7.5 0 30"; w 4
  ctl select 9 > /dev/null
  ctl interact $1 100 10 north > /dev/null; w 6
  check G-GATE-5 "the $2 screen opens" "$(screen)" '.'
  # G-GATE-6 (the two number fields): our screens draw their fields themselves, so `ui` (engine widgets) can't list
  # them. The screenshot below shows them.
  shotcheck G-GATE-7 "the $2 screen (Signal high / low fields, Apply, Flow)" "devices-screen-$2" 1
  ctl close > /dev/null; w 2
done
summary
