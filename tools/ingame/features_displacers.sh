#!/bin/bash
# Displacers, pedestal and portal in the running sunnymain test game (spec 10; tests.md T-DSP-1/2; STATUS.md
# "Displacers, portal, pedestal" in-game checks). Built at x = 196..220.
#   bash tools/ingame/features_displacers.sh
# Ids: T-DSP-1/2 from tests.md; the rest G-DSP-*, G-PED-*, G-PRT-* (no tests.md id).
# Not scripted: cross-dimension teleports with riders (needs a second dimension's chunks and a mount), the advanced
# displacer's list (its screen is custom-drawn: only the opening is checked), blink, paired/player displacers, the
# receptacle's camo and redstone, energy through a pair. Creative pays no health, so "2 health" is not checked.
cd "$(dirname "$0")"
. ./features_lib.sh

safe_world
arena 196 0 222 22 8
q "clear @s"
q "kill @e[type=minecraft:cow,x=196,y=95,z=0,dx=26,dy=15,dz=22]"
A="200.5 100 4.5"; B="210.5 100 16.5"
at() { q "tp @s $1 $2 $3 0 -60"; w 5; }       # stand there looking up (no block under the crosshair)
eid() { ctl entities 12 "$1" | python -c "import sys,json
d=json.load(sys.stdin); l=d if isinstance(d,list) else d.get('entities',[])
print(l[0].get('id','') if l else '')" | tr -d '\r'; }
target() { ctl inventory | grep -o 'se_target[^}]*}' | head -1; }

echo "== basic displacer, unset"
q "give @s sunnyevolution:displacer"
ctl select 1 > /dev/null
at $A
q "summon minecraft:cow 203.5 100 4.5 {NoAI:1b,PersistenceRequired:1b}"; w 5
cow=$(eid cow)
ctl look-at entity "$cow" > /dev/null; w 2
ctl attack > /dev/null; w 5
check T-DSP-2 "left-clicking a cow while unset says not set" "$(msgs 5)" 'Not set|not_set'
check T-DSP-2 "and the cow stays" "$(res 'execute if entity @e[type=minecraft:cow,x=202,y=99,z=3,dx=3,dy=3,dz=3]')" '^1$'
at $A
right_click; w 5
check G-DSP-1 "right-click while unset: not set, no teleport" "$(dist "$(pos)" "$A")" '^0\.[0-4]'

echo "== bind and teleport"
at $A
sneak_click; w 5
check G-DSP-2 "sneak + right-click binds it" "$(msgs 5)" 'Displacer bound to|displacer.bound'
t1=$(target)
check G-DSP-2 "the place is stored on the item (se_target)" "$t1" 'se_target'
at $B
sneak_click; w 5
check T-DSP-1 "sneak + right-click again: already bound" "$(msgs 5)" 'already bound|already_bound'
t2=$(target)
if [ -n "$t1" ] && [ "$t2" = "$t1" ]; then pass T-DSP-1 "and the stored place is unchanged"; else fail T-DSP-1 "and the stored place is unchanged" "before $t1 after $t2"; fi
at $B
q "gamemode survival"   # creative never spends item durability (G-DSP-4)
right_click; w 8
q "gamemode creative"
d=$(dist "$(pos)" "$A")
if fgt 1.0 "$d"; then pass G-DSP-3 "right-click teleports to the stored place ($d from it)"; else fail G-DSP-3 "right-click teleports to the stored place" "at $(pos), $d from $A"; fi
check G-DSP-4 "a use is spent (damage 1 of 31)" "$(ctl inventory | grep -o 'sunnyevolution:displacer.\{0,400\}')" 'damage"?:? ?1\b|Damage"?:? ?1\b'

echo "== send an entity"
q "kill @e[type=minecraft:cow,x=196,y=95,z=0,dx=26,dy=15,dz=22]"
at $B
q "summon minecraft:cow 213.5 100 16.5 {NoAI:1b,PersistenceRequired:1b}"; w 25   # past the 20-tick cooldown
cow=$(eid cow)
ctl look-at entity "$cow" > /dev/null; w 2
ctl attack > /dev/null; w 8
check G-DSP-5 "left-click sends the cow to the stored place" "$(res 'execute if entity @e[type=minecraft:cow,x=199,y=99,z=3,dx=3,dy=3,dz=3]')" '^1$'
check G-DSP-5 "with the entity sent message" "$(msgs 5)" 'Entity sent to|entity_sent'
q "kill @e[type=minecraft:cow,x=196,y=95,z=0,dx=26,dy=15,dz=22]"

echo "== pedestal"
P="205 100 10"
q "setblock $P sunnyevolution:displacer_pedestal"
q "tp @s 205.5 100 7.5 0 30"; w 5
ctl look-at 205.5 100.5 10.5 > /dev/null; w 2
sneak_click; w 5
check G-PED-1 "sneak + right-click puts the displacer on the pedestal" "$(nbt $P Items)" 'displacer'
shotcheck G-PED-2 "pedestal with the displacer (tilted) and its label" displacers-pedestal 1
ctl look-at 205.5 100.5 10.5 > /dev/null; w 2
right_click; w 8
d=$(dist "$(pos)" "$A")
if fgt 1.0 "$d"; then pass G-PED-3 "right-click on the filled pedestal teleports to its place ($d)"; else fail G-PED-3 "right-click on the filled pedestal teleports to its place" "at $(pos)"; fi
q "tp @s 205.5 100 7.5 0 30"; w 5
ctl select 9 > /dev/null                         # an empty hand
ctl look-at 205.5 100.5 10.5 > /dev/null; w 2
sneak_click; w 5
check G-PED-4 "sneak + right-click with an empty hand takes it back" "$(count_item sunnyevolution:displacer)" '^1$'
ctl select sunnyevolution:displacer > /dev/null

echo "== portal"
# A vertical frame in the x-y plane at z = 14: air x 214..215, y 101..103; charged obsidian around, the
# receptacle in the left column.
Z=14
for x in 214 215; do q "setblock $x 100 $Z sunnyevolution:charged_obsidian"; q "setblock $x 104 $Z sunnyevolution:charged_obsidian"; done
for y in 101 102 103; do q "setblock 213 $y $Z sunnyevolution:charged_obsidian"; q "setblock 216 $y $Z sunnyevolution:charged_obsidian"; done
q "setblock 213 101 $Z sunnyevolution:portal_receptacle"
q "tp @s 214.5 100 11.5 0 20"; w 5
ctl look-at 213.5 101.5 $Z.0 > /dev/null; w 2
right_click; w 60
check G-PRT-1 "the displacer goes into the receptacle" "$(nbt 213 101 $Z Items)" 'displacer'
check G-PRT-2 "the portal fills the frame (6 portal blocks)" "$(ctl blocks 214 101 $Z 215 103 $Z)" 'displacer_portal[^0-9]{1,30}6\b'
check G-PRT-3 "the receptacle is active" "$(bs 213 101 $Z)" 'active=true'
q "gamemode spectator"; q "tp @s 214.9 102 9.5 0 5"; w 8
shotcheck G-PRT-4 "the portal surface (swirl) in its frame" displacers-portal 2
q "gamemode creative"
q "tp @s 214.5 101 $Z.5"; w 15
d=$(dist "$(pos)" "$A")
if fgt 1.5 "$d"; then pass G-PRT-5 "walking into the portal sends the player to the displacer's place ($d)"; else fail G-PRT-5 "walking into the portal sends the player to the displacer's place" "at $(pos)"; fi
check G-PRT-6 "portal travel spends no use (still damage 1)" "$(ctl inventory | grep -o 'sunnyevolution:displacer.\{0,400\}')" 'damage"?:? ?1\b|Damage"?:? ?1\b'
q "tp @s 214.5 100 11.5 0 20"; w 5
ctl select 9 > /dev/null
ctl look-at 213.5 101.5 $Z.0 > /dev/null; w 2
right_click; w 10
checkn G-PRT-7 "taking the displacer out shuts the portal (no portal blocks)" "$(ctl blocks 214 101 $Z 215 103 $Z)" 'displacer_portal'
checkn G-PRT-7 "the receptacle is inactive" "$(bs 213 101 $Z)" 'active=true'

echo "== advanced displacer"
q "clear @s"; q "give @s sunnyevolution:advanced_displacer"; ctl select 1 > /dev/null
at $A
right_click; w 6
check G-DSP-6 "right-click with no place selected opens the advanced displacer screen" "$(screen)" '.'
shotcheck G-DSP-6 "advanced displacer screen 240 x 177 (list, buttons, fuel panel)" displacers-advanced-screen 1
ctl close > /dev/null
summary
