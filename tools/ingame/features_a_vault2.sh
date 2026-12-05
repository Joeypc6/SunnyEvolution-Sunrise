#!/bin/bash
# Large stabilizers, a tier-5 and a tier-8 vault in game (spec 03 "Large stabilizer", 14 "Energy vault"; tests.md
# T-VLT-3, T-VIS-1, T-VIS-3). Built at x = 1030..1100, z 0..100.
#   bash tools/ingame/features_a_vault2.sh
# Each large stabilizer: 8 blocks by command, the 9th placed by the player (forming runs on a player placement).
# The shells are built with the screen's Assemble button (creative: nothing taken).
# Ids: tests.md where one fits, else G-VLT-*.
cd "$(dirname "$0")"
. ./features_lib.sh

safe_world
arena 1060 2 1100 38 10
arena 1030 60 1072 100 16
q "clear @s"
view_on() { q "gamemode spectator"; q "gamerule send_command_feedback false"; q "tp @s $1"; w 215; }
view_off() { q "gamerule send_command_feedback true"; q "gamemode creative"; }
OX=""; OY=""
vbtn() { ctl click-at $((OX + $1)) $((OY + $2)) > /dev/null; w 6; }
# Activate (button at y AY), then check the controller saved it; where the saved flag is missing (the bug G-VLT-ACT
# checks) it is put back by command so the later checks test their own feature.
activate() {
  vbtn 90 $4
  local a; a=$(nbt $1 $2 $3 active)
  check G-VLT-ACT "Activate is saved in the controller's data (active = 1)" "$a" '^1b?$'
  [ "$a" = 1 ] || [ "$a" = 1b ] || { q "data merge block $1 $2 $3 {active:1}"; w 2; }
}
# large CX CY CZ AXIS SIDE: a 3x3 stabilizer centred at C in the plane normal to AXIS (x or z); SIDE (+1/-1) is
# away from the vault along AXIS, where the player stands on a stone block to place the last corner (sneaking, on
# top of the block below it).
large() {
  local cx=$1 cy=$2 cz=$3 ax=$4 sd=$5 a b px pz mx mz
  for a in -1 0 1; do for b in -1 0 1; do
    if [ $ax = x ]; then x=$cx; z=$((cz + b)); else x=$((cx + b)); z=$cz; fi
    y=$((cy + a))
    [ $a = 1 ] && [ $b = 1 ] && continue
    q "setblock $x $y $z sunnyevolution:vault_stabilizer"
  done; done
  if [ $ax = x ]; then mx=$cx; mz=$((cz + 1)); px=$((cx + 2 * sd)); pz=$((cz + 1)); else mx=$((cx + 1)); mz=$cz; px=$((cx + 1)); pz=$((cz + 2 * sd)); fi
  q "setblock $px $((cy - 1)) $pz minecraft:stone"
  q "clear @s"; q "give @s sunnyevolution:vault_stabilizer"; ctl select 1 > /dev/null
  q "tp @s $px.5 $cy $pz.5"; w 4
  # Sneaking: a held block is placed instead of the stabilizer's own right-click (its vault screen).
  ctl key shift down > /dev/null; w 3
  ctl look-at $mx.5 $((cy + 1)).0 $mz.5 > /dev/null; w 2
  right_click; w 3
  ctl key shift up > /dev/null; w 4
  q "clear @s"
}
# Open a screen by right-clicking block X Y Z on FACE, standing at PX PY PZ on a stone block.
vopen_at() {
  ctl close > /dev/null; ctl select 9 > /dev/null
  q "setblock $5 $(($6 - 1)) $7 minecraft:stone"
  q "tp @s $5.5 $6 $7.5"; w 6
  ctl interact $1 $2 $3 $4 > /dev/null; w 12
  read OX OY < <(origin 10 118)
  echo "  screen '$(screen)' origin '$OX $OY'"
}
# Open the vault screen through the large stabilizer centred at C (standing on its platform).
vopen_large() {
  local cx=$1 cy=$2 cz=$3 ax=$4 sd=$5 px pz face
  if [ $ax = x ]; then px=$((cx + 2 * sd)); pz=$((cz + 1)); face=$([ $sd = 1 ] && echo east || echo west)
  else px=$((cx + 1)); pz=$((cz + 2 * sd)); face=$([ $sd = 1 ] && echo south || echo north); fi
  ctl close > /dev/null; ctl select 9 > /dev/null
  q "tp @s $px.5 $cy $pz.5"; w 4
  ctl interact $cx $cy $cz $face > /dev/null; w 12
  read OX OY < <(origin 10 118)
  echo "  screen '$(screen)' origin '$OX $OY'"
}

echo "== tier 5 with four large stabilizers (T-VLT-3, T-VIS-3)"
V5X=1080; V5Y=103; V5Z=20
q "setblock $V5X $V5Y $V5Z sunnyevolution:energy_vault"
large 1088 103 20 x 1
large 1072 103 20 x -1
large 1080 103 28 z 1
large 1080 103 12 z -1
check G-VLT-20 "a 3x3 of stabilizers formed a large one (centre large=true, axis x)" "$(bs 1088 103 20)" 'large=true'
check G-VLT-20 "its 8 outer blocks became formed blocks" "$(bs 1088 102 19) $(bs 1088 104 21)" 'formed_block.*formed_block'
check G-VLT-20 "all four formed (axes x, x, z, z)" "$(bs 1072 103 20) $(bs 1080 103 28) $(bs 1080 103 12)" 'large=true.*large=true.*large=true'
vopen_large 1088 103 20 x 1
checkn G-VLT-21 "right-clicking a large stabilizer opens the vault's screen" "[$(screen)]" '^\[(playing)?\]$' 
# The rest through the controller itself (open before the shell hides it).
vopen_at $V5X $V5Y $V5Z south $V5X $V5Y $((V5Z + 4))
for _ in 1 2 3 4; do vbtn 130 71; done
check G-VLT-21 "tier 5 selected" "$(nbt $V5X $V5Y $V5Z tier)" '^5$'
check T-VLT-3 "tier 5: the four large stabilizers facing the vault are valid" "$(nbt $V5X $V5Y $V5Z ok_stabs) $(nbt $V5X $V5Y $V5Z needs_large)" '^1b? 0b?$'
vbtn 130 99                    # Assemble
for _ in 1 2 3 4; do w 50; done
check G-VLT-22 "Assemble built the tier-5 shell" "$(nbt $V5X $V5Y $V5Z ok_structure)" '^1b?$'
activate $V5X $V5Y $V5Z 85
check T-VLT-3 "tier 5 with large stabilizers activates (block state active=true, shell formed)" "$(bs $V5X $V5Y $V5Z) $(bs 1080 103 23)" 'active=true.*formed_block'
ctl close > /dev/null
q "data merge block $V5X $V5Y $V5Z {E:\"29650000000\"}"
view_on "1097.5 108 35.5 135 18"
shotcheck T-VIS-3 "tier-5 vault: large stabilizer rings (cone beams, particle swirls)" vault-t5-a 0
shot vault-t5-b 1
view_off
# Breaking one block of a large stabilizer: the whole 3x3 reverts and the vault deactivates.
q "setblock 1088 102 19 minecraft:air destroy"
w 10
check G-VLT-23 "one block of a large stabilizer broken: its centre is single again" "$(bs 1088 103 20)" 'large=false'
check G-VLT-23 "its other parts are stabilizers again" "$(bs 1088 104 21)" 'vault_stabilizer'
check G-VLT-23 "the vault deactivated" "$(nbt $V5X $V5Y $V5Z active)" '^0b?$'
q "kill @e[type=minecraft:item,x=1060,y=95,z=2,dx=40,dy=20,dz=36]"
# Single stabilizers on a tier-5 vault: "needs large stabilizers".
q "fill 1071 102 19 1073 104 21 minecraft:air"; q "fill 1087 102 19 1089 104 21 minecraft:air"
q "fill 1079 102 27 1081 104 29 minecraft:air"; q "fill 1079 102 11 1081 104 13 minecraft:air"
for s in "1088 103 20" "1072 103 20" "1080 103 28" "1080 103 12"; do q "setblock $s sunnyevolution:vault_stabilizer"; done
w 30
ctl close > /dev/null; ctl select 9 > /dev/null
q "setblock 1090 101 20 minecraft:stone"
q "tp @s 1090.5 102 20.5"; w 4
ctl look-at 1088.5 103.5 20.5 > /dev/null; w 2; right_click; w 8
check T-VLT-3 "tier 5 with single stabilizers: needs large stabilizers" "$(nbt $V5X $V5Y $V5Z needs_large) $(nbt $V5X $V5Y $V5Z ok_stabs)" '^1b? 0b?$'
shotcheck T-VLT-3 "screen: \"Tier 5 and up need large stabilizers\"" vault-screen-needs-large 1
ctl close > /dev/null

echo "== tier 8 (T-VIS-1)"
V8X=1050; V8Y=108; V8Z=80
q "setblock $V8X $V8Y $V8Z sunnyevolution:energy_vault"
large 1060 108 80 x 1
large 1040 108 80 x -1
large 1050 108 90 z 1
large 1050 108 70 z -1
# Through the controller, standing on a stone block inside the future shell (removed before Assemble).
vopen_at $V8X $V8Y $V8Z south $V8X $V8Y $((V8Z + 3))
checkn G-VLT-24 "tier-8 vault screen open" "[$(screen)]" '^\[(playing)?\]$' 
for _ in 1 2 3 4 5 6 7; do vbtn 130 71; done
check G-VLT-24 "tier 8 selected" "$(nbt $V8X $V8Y $V8Z tier)" '^8$'
shotcheck G-VLT-SCR "tier-8 screen: capacity unlimited, energy target field" vault-screen-t8 1
q "setblock $V8X $((V8Y - 1)) $((V8Z + 3)) minecraft:air"; w 20
vbtn 130 113                   # Assemble (tier 8 rows start at y 78)
for _ in $(seq 1 25); do w 50; done
check G-VLT-24 "Assemble built the 1,164-block tier-8 shell" "$(nbt $V8X $V8Y $V8Z ok_structure)" '^1b?$'
activate $V8X $V8Y $V8Z 99
check G-VLT-24 "tier 8 activates (block state active=true)" "$(bs $V8X $V8Y $V8Z)" 'active=true'
ctl close > /dev/null
view_on "1074.5 114 104.5 135 15"
shotcheck T-VIS-1 "tier-8 vault: orange shell 14.3 blocks across, orange core, large rings" vault-t8 0
view_off
summary
