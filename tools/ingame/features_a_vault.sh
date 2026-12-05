#!/bin/bash
# Energy vault, stabilizers and pylons in game (spec 03, 13 "Energy vault screen", 14 "Energy vault"; tests.md
# T-VLT-6/7/8/9/10/13, T-VIS-1/2/4). Built at x = 1000..1060.
#   bash tools/ingame/features_a_vault.sh
# A tier-3 vault (3x3x3 solarium shell) with four single stabilizers, a pylon on clear glass and one on red glass,
# activated, filled and drained through the screen and the pylons; then broken in three ways (a shell block, a
# stabilizer, the controller). A second vault shows the build guide and the colour dialogs.
# Ids: tests.md where one fits, else G-VLT-*.
cd "$(dirname "$0")"
. ./features_lib.sh

safe_world
arena 996 -2 1064 44 14
q "clear @s"

V="1010 101 20"                 # tier-3 controller; shell 1009..1011 x 100..102 x 19..21
VX=1010; VY=101; VZ=20
vnbt() { nbt $VX $VY $VZ "$1"; }
items_near() { res "execute if entity @e[type=minecraft:item,x=$1,y=$2,z=$3,dx=$4,dy=$5,dz=$6]"; }
# Open the vault screen by right-clicking block X Y Z on face F from where the player stands, then find its origin
# (slot-9 = the first main inventory slot at 10, 118).
OX=""; OY=""
vopen() {
  ctl close > /dev/null; ctl select 9 > /dev/null
  q "tp @s $4 0 0"; w 20
  ctl interact $1 $2 $3 $5 > /dev/null; w 8
  read OX OY < <(origin 10 118)
}
vbtn() { ctl click-at $((OX + $1)) $((OY + $2)) $3 > /dev/null; w 6; }
# A world view without chat: spectator, no command feedback, wait out the chat fade (200 ticks).
view_on() { q "gamemode spectator"; q "gamerule send_command_feedback false"; q "tp @s $1"; w 215; }
view_off() { q "gamerule send_command_feedback true"; q "gamemode creative"; }
# Activate on the open screen (button at y AY), then check the controller saved it. Where the saved flag is missing
# (the bug this checks for) it is put back by command so the later checks test their own feature.
activate() {
  vbtn 90 ${2:-85}
  local a; a=$(nbt $1 active)
  check G-VLT-ACT "Activate is saved in the controller's data (active = 1)" "$a" '^1b?$'
  [ "$a" = 1 ] || [ "$a" = 1b ] || { q "data merge block $1 {active:1}"; w 2; }
}

echo "== tier-3 vault with four single stabilizers"
q "fill 1009 100 19 1011 102 21 sunnyevolution:solarium_block"
q "setblock $V sunnyevolution:energy_vault"
for s in "1005 101 20" "1015 101 20" "1010 101 15" "1010 101 25"; do q "setblock $s sunnyevolution:vault_stabilizer"; done
q "tp @s 1010.5 100 28.5"; w 30
check G-VLT-1 "a new controller is tier 1 and inactive" "$(vnbt tier) $(bs $V)" '^1 .*active=false'
# The controller is inside its shell: open its screen through the south stabilizer (searches the 6 lines, Q: 03).
vopen 1010 101 25 "1010.5 100 28.5" south
checkn G-VLT-2 "right-clicking a stabilizer with no vault opens the inactive vault on its line" "[$(screen)]" '^\[(playing)?\]$' 
if [ -z "$OX" ]; then fail G-VLT-2 "found the vault screen's inventory (slot-9)" "$(ctl ui | head -c 300)"; summary; exit 1; fi
echo "  screen origin $OX $OY"
vbtn 130 71; vbtn 130 71       # Tier up x2
check G-VLT-3 "Tier up twice: tier 3" "$(vnbt tier)" '^3$'
check G-VLT-3 "the screen's checks: shell complete and stabilizers found" "$(vnbt ok_structure) $(vnbt ok_stabs)" '^1b? 1b?$'
shotcheck G-VLT-SCR "vault screen 180 x 200: title, stored, capacity, IO, bar, Tier/Activate/Build guide/Assemble buttons, icons" vault-screen-inactive 1
activate "$V"                  # Activate
check T-VLT-2 "Activate: the controller shows its active state (block state active=true)" "$(bs $V)" 'active=true'
check T-VLT-2 "the shell became formed blocks" "$(bs 1009 100 19) $(bs 1011 102 21) $(bs 1010 102 20)" '^[^ ]*formed_block.*formed_block.*formed_block'
check T-VLT-2 "a formed block remembers its original block" "$(nbt 1009 100 19 orig)" 'solarium_block'
check G-VLT-4 "the stabilizers belong to the vault" "$(nbt 1005 101 20 vault) $(nbt 1010 101 25 vault)" '1010, ?101, ?20.*1010, ?101, ?20'
shotcheck G-VLT-SCR "vault screen while active (Shut down button only)" vault-screen-active 1
ctl close > /dev/null; w 2

echo "== pylons (T-VLT-7, T-VLT-8, T-VLT-10)"
q "setblock 1010 100 29 minecraft:glass"
q "setblock 1010 100 30 sunnyevolution:vault_pylon"
q "setblock 1013 100 29 minecraft:red_stained_glass"
q "setblock 1013 100 30 sunnyevolution:vault_pylon"
w 45
check T-VLT-7 "pylon on clear glass: the glass is formed, the pylon faces it (north)" "$(bs 1010 100 29) $(bs 1010 100 30)" 'formed_block.*facing=north'
check T-VLT-7 "and it is linked to the active vault in front of the glass" "$(nbt 1010 100 30 vault)" '1010, ?101, ?20'
check T-VLT-7 "the pylon starts in Output mode" "$(bs 1010 100 30)" 'mode=output'
check T-VIS-4 "clear glass: beam colour cyan (0, 200, 255) = 51455" "$(nbt 1010 100 30 beam)" '^51455$'
rb=$(nbt 1013 100 30 beam)
check T-VIS-4 "red stained glass: a red beam colour (got $rb)" "$(python -c "v=int('${rb:-0}'); r,g,b=v>>16&255,v>>8&255,v&255; print('red' if r>150 and g<90 and b<90 else 'not red %d %d %d'%(r,g,b))")" '^red$'
# Comparator on the east side of the clear-glass pylon (facing points at its input).
q "setblock 1011 100 30 minecraft:comparator[facing=west]"
q "data merge block $V {E:\"820000000\"}"       # 50 % of tier 3 (1,640,000,000)
w 30
check T-VLT-10 "comparator by the pylon at 50 % fill reads 7" "$(num "$(nbt 1011 100 30 OutputSignal)")" '^7$'
q "data merge block $V {E:\"1640000000\"}"
w 30
check T-VLT-10 "full vault: the comparator reads 15" "$(num "$(nbt 1011 100 30 OutputSignal)")" '^15$'
q "data merge block $V {E:\"0\"}"
w 30
check T-VLT-10 "empty vault: the comparator reads 0" "$(num "$(nbt 1011 100 30 OutputSignal)")" '^0$'
view_on "1010.5 103.5 25.5 180 28"
shotcheck T-VIS-2 "empty tier-3 vault: pink-purple core, purple/cyan shell, stabilizer spheres and beams, pylon spheres (clear cyan, red)" vault-t3-empty 1
q "data merge block $V {E:\"1640000000\"}"; w 30
shotcheck T-VIS-2 "full tier-3 vault: red core" vault-t3-full 1
q "tp @s 1004.5 103 33.5 -150 15"; w 20
shot vault-t3-full-far 1
view_off
# Output: an energy store beside the pylon (west) is filled from the vault.
q "data merge block $V {E:\"820000000\"}"
q "setblock 1009 100 30 sunnyevolution:entity_sensor"
q "data merge block 1009 100 30 {range:1}"
w 20
se=$(num "$(nbt 1009 100 30 E)"); ve=$(num "$(vnbt E)")
if fgt "$se" 0; then pass G-VLT-5 "Output pylon pushes into a neighbour (sensor E $se)"; else fail G-VLT-5 "Output pylon pushes into a neighbour" "sensor E $se"; fi
if fgt 820000000 "$ve"; then pass G-VLT-5 "and the vault paid for it (E $ve < 820,000,000)"; else fail G-VLT-5 "the vault paid for it" "vault E $ve"; fi
q "setblock 1009 100 30 minecraft:air"
# Mode: right-click the pylon's formed glass (not the pylon).
q "tp @s 1007.5 100 29.5 -90 20"; w 6
ctl select 9 > /dev/null
ctl interact 1010 100 29 west > /dev/null; w 6
check G-VLT-6 "right-clicking the formed glass switches the pylon to Input" "$(bs 1010 100 30)" 'mode=input'
# (Where the toggle did not stick, Input is set by command so the input path is still checked.)
bs 1010 100 30 | grep -q mode=input || q "setblock 1010 100 30 sunnyevolution:vault_pylon[facing=north,mode=input]"
w 45
# Input: a creative source beside it pushes straight into the vault (T-VLT-8: no rate limit).
q "data merge block $V {E:\"0\"}"
q "setblock 1009 100 30 sunnyevolution:creative_energy_source"
w 20
ve=$(num "$(vnbt E)")
if fgt "$ve" 1000000; then pass T-VLT-8 "Input pylon: a source's energy goes straight into the vault (E $ve)"; else fail T-VLT-8 "Input pylon fills the vault" "vault E $ve"; fi
view_on "1005.5 101.5 34.5 -140 10"
shotcheck G-VLT-PYL "input pylon: transfer particles from the sphere to the vault" vault-pylon-input 1
view_off
q "setblock 1009 100 30 minecraft:air"
# Right-click the pylon itself: re-validates and (linked) counts a link beam.
l0=$(num "$(nbt 1010 100 30 link)")
q "tp @s 1010.5 100 33.5 180 20"; w 4
ctl interact 1010 100 30 south > /dev/null; w 3
l1=$(num "$(nbt 1010 100 30 link)")
if fgt "$l1" "$l0"; then pass G-VLT-7 "right-clicking a linked pylon sends a link beam (counter $l0 -> $l1)"; else fail G-VLT-7 "pylon link beam" "link $l0 -> $l1"; fi
shotcheck G-VLT-7 "link beam: violet orbs from the pylon sphere to the vault" vault-pylon-beam 0
# T-VLT-9: a pylon without glass neither inputs nor outputs.
q "setblock 1030 100 30 sunnyevolution:vault_pylon[mode=output]"
q "setblock 1029 100 30 sunnyevolution:entity_sensor"
w 30
check T-VLT-9 "a pylon without glass faces nothing" "$(bs 1030 100 30)" 'facing=none'
check T-VLT-9 "and links no vault" "[$(nbt 1030 100 30 vault)]" '^\[\]$'
check T-VLT-9 "and pushes nothing into its neighbour" "$(num "$(nbt 1029 100 30 E)")" '^0$'
q "setblock 1030 100 30 minecraft:air"; q "setblock 1029 100 30 minecraft:air"

echo "== breaking a formed block (T-VLT-6)"
q "data merge block $V {E:\"5000000\"}"
q "kill @e[type=minecraft:item,x=996,y=95,z=-2,dx=68,dy=20,dz=46]"
q "setblock 1010 102 20 minecraft:air destroy"
w 10
check T-VLT-6 "one formed block broken: the vault is inactive" "$(vnbt active) $(bs $V)" '^0b? .*active=false'
check T-VLT-6 "the other formed blocks turned back into solarium blocks" "$(bs 1009 100 19) $(bs 1011 101 21)" 'solarium_block.*solarium_block'
n=$(items_near 1009 101 19 3 3 3)
check T-VLT-6 "the broken one dropped its original block ($n item entities)" "$n" '^[1-9]'
check T-VLT-6 "stored energy is kept in the controller" "$(vnbt E)" '^5000000$'
# Rebuild and re-activate through a stabilizer (it still belongs to the vault).
q "kill @e[type=minecraft:item,x=996,y=95,z=-2,dx=68,dy=20,dz=46]"
q "setblock 1010 102 20 sunnyevolution:solarium_block"
vopen 1010 101 25 "1010.5 100 28.5" south
activate "$V"
check G-VLT-8 "re-activated through the stabilizer's screen" "$(bs $V) $(bs 1009 100 19)" 'active=true.*formed_block'
ctl close > /dev/null; w 2

echo "== breaking a stabilizer"
q "setblock 1005 101 20 minecraft:air destroy"
w 10
check G-VLT-9 "a stabilizer broken: the vault is inactive" "$(vnbt active) $(bs $V)" '^0b? .*active=false'
check G-VLT-9 "the shell reverted" "$(bs 1009 100 19)" 'solarium_block'
check G-VLT-9 "the vault's screen now reports the stabilizers invalid" "$(vnbt ok_stabs)" '^0b?$'
q "setblock 1005 101 20 sunnyevolution:vault_stabilizer"
q "kill @e[type=minecraft:item,x=996,y=95,z=-2,dx=68,dy=20,dz=46]"
# Open through a formed block after re-activation: right-click the shell's south face.
vopen 1010 101 25 "1010.5 100 28.5" south
activate "$V"
check G-VLT-10 "re-activated with the stabilizer replaced" "$(bs $V) $(bs 1009 100 19)" 'active=true.*formed_block'
ctl close > /dev/null; w 2
q "tp @s 1012.5 100 23.5 180 0"; w 4
ctl interact 1011 101 21 south > /dev/null; w 8
checkn G-VLT-11 "right-clicking a formed shell block opens the vault's screen" "[$(screen)]" '^\[(playing)?\]$' 

echo "== colours and the legacy look (13, 14)"
read OX OY < <(origin 10 118)
vbtn 143 13                    # the colour icon: three dialogs
shotcheck G-VLT-COL "colour dialogs open (Frame, Inner, Effect: swatch, R/G/B sliders, reset)" vault-colour-dialogs 1
vbtn 57 85                     # Frame dialog, R slider at its right end: custom colours off -> turns them on first
check G-VLT-COL "the first slider click turns custom colours on" "$(vnbt custom)" '^1b?$'
vbtn 57 85                     # now sets R = 255: frame 0x191919 -> 0xFF1919
check G-VLT-COL "Frame R slider at 255: frame colour 0xFF1919 (16718105)" "$(vnbt colours)" '^\[I; ?16718105,'
vbtn 30 85 right               # right click on the dialog: reset to the tier default
check G-VLT-COL "right click resets the frame colour to 0x191919 (1644825)" "$(vnbt colours)" '^\[I; ?1644825,'
vbtn 57 85                     # red frame again for the picture
vbtn 143 13                    # close the dialogs
ctl close > /dev/null; w 2
view_on "1004.5 103 33.5 -150 15"
shotcheck G-VLT-COL "custom colours: red frame on the shell" vault-custom-frame 1
view_off
q "tp @s 1012.5 100 23.5 180 0"; w 4
ctl select 9 > /dev/null
ctl interact 1011 101 21 south > /dev/null; w 8
read OX OY < <(origin 10 118)
vbtn 155 13                    # legacy look
check G-VLT-LEG "the legacy-look icon turns the legacy look on" "$(vnbt legacy)" '^1b?$'
vbtn 167 13                    # custom colours off
check G-VLT-COL "the custom-colours icon turns them off again" "$(vnbt custom)" '^0b?$'
ctl close > /dev/null; w 2
view_on "1004.5 103 33.5 -150 15"
shotcheck G-VLT-LEG "legacy look: a translucent cyan textured shell" vault-legacy 1
view_off

echo "== mining the controller (Q6, T-VLT-13)"
q "data merge block $V {E:\"10000000\"}"
q "kill @e[type=minecraft:item,x=996,y=95,z=-2,dx=68,dy=20,dz=46]"
q "setblock $V minecraft:air destroy"
w 10
check T-VLT-13 "the formed shell reverted to solarium blocks" "$(bs 1009 100 19) $(bs 1011 102 21)" 'solarium_block.*solarium_block'
check T-VLT-13 "the stabilizers are released" "$(nbt 1005 101 20 vault)|$(nbt 1010 101 25 vault)" '^\|$'
it=$(c "data get entity @e[type=minecraft:item,x=1008,y=99,z=18,dx=4,dy=5,dz=4,limit=1]")
check T-VLT-13 "the controller dropped as an energy_vault item" "$it" 'sunnyevolution:energy_vault'
checkn T-VLT-13 "the dropped item carries no data (no energy, tier, colours)" "$it" 'custom_data|"E"|E:|tier|block_entity_data'
# Pick it up and place it again: a fresh tier-1 vault with 0 E.
q "clear @s"
q "fill 1009 100 19 1011 102 21 minecraft:air"
q "tp @s 1010.5 100 20.5"; w 15
check T-VLT-13 "picked the controller item up" "$(count_item sunnyevolution:energy_vault)" '^[1-9]'
q "tp @s 1010.5 100 23.5 180 40"; w 4
ctl select 1 > /dev/null
ctl interact 1010 99 20 up > /dev/null; w 6
check T-VLT-13 "placed again: an energy_vault" "$(bs 1010 100 20)" 'energy_vault'
check T-VLT-13 "fresh: tier 1, no stored energy" "$(nbt 1010 100 20 tier) E=$(nbt 1010 100 20 E)" '^1 E=(0)?$'
q "clear @s"
q "fill 1004 100 14 1016 102 26 minecraft:air"

echo "== build guide and assemble (03, 14)"
G="1040 101 20"
q "setblock $G sunnyevolution:energy_vault"
q "setblock 1041 101 20 minecraft:dirt"                # a wrong block at a tier-2 shell position
vopen 1040 101 20 "1040.5 100 24.5" south
vbtn 130 71                    # tier 2
check G-VLT-12 "tier 2 selected" "$(nbt 1040 101 20 tier)" '^2$'
vbtn 49 99                     # Build guide on
check G-VLT-12 "Build guide on" "$(nbt 1040 101 20 guide)" '^1b?$'
shotcheck G-VLT-12 "screen shows Build guide: on" vault-screen-guide 1
ctl close > /dev/null; w 2
view_on "1046.5 104.5 13.5 40 20"
shotcheck G-VLT-GUIDE "build guide: 80 % ghost solarium blocks at the 5 empty tier-2 places, a red outline at the dirt" vault-build-guide 1
shot vault-build-guide-2 1
view_off
vopen 1040 101 20 "1040.5 100 24.5" south
vbtn 130 99                    # Assemble with dirt in the way
check G-VLT-13 "Assemble refuses a wrong block (\"found invalid block\")" "$(msgs 3)" 'Found minecraft:dirt in the way at \[X: 1041, Y: 101, Z: 20\]'
q "setblock 1041 101 20 minecraft:air"
vbtn 130 99                    # Assemble (creative: takes nothing)
w 20
n=0; for p in "1040 100 20" "1040 102 20" "1039 101 20" "1041 101 20" "1040 101 19" "1040 101 21"; do
  bs $p | grep -q solarium_block && n=$((n + 1)); done
check G-VLT-13 "Assemble built the 6 tier-2 shell blocks ($n/6)" "$n" '^6$'
ctl close > /dev/null
summary
