#!/bin/bash
# Item magnets in the running sunnymain test game (spec 11 "Item magnets", Q24; tests.md T-MAG-1..5). Built at
# x = 290..340. The player stands at P; items are summoned on the floor at set distances.
#   bash tools/ingame/features_magnets.sh
# Not scripted: T-MAG-4's second half (another player nearer than 4 blocks) needs a second client; the toggle key
# (unbound by default); Mending's share of absorbed XP; the pull sound.
cd "$(dirname "$0")"
. ./features_lib.sh

safe_world
arena 290 0 342 22 6
q "clear @s"
q "gamemode survival"      # creative never shows the pickup counts the same way; the world is peaceful
PX=300; PZ=10
stand() { q "tp @s $PX.5 100 $PZ.5 -90 -60"; w 4; }   # looking up, so a use never hits a block
items_at() { res "execute if entity @e[type=minecraft:item,x=$1,y=99,z=$2,dx=1,dy=3,dz=1]"; }
drop_at() { q "summon minecraft:item $1.5 100 $2.5 {Item:{id:\"minecraft:$3\",count:1},PickupDelay:${4:-0}s,Motion:[0.0,0.0,0.0]}"; }
kill_items() { q "kill @e[type=minecraft:item,x=290,y=95,z=0,dx=52,dy=15,dz=22]"; }
glint() { ctl inventory | grep -o 'item_magnet.\{0,300\}'; }

stand
q "give @s sunnyevolution:item_magnet"
ctl select 1 > /dev/null; w 2

echo "== T-MAG-1 toggle"
right_click; w 4
checkn T-MAG-1 "plain use does not turn it on" "$(glint)" 'se_on|glint_override'
sneak_click; w 4
check T-MAG-1 "sneak + use turns it on (se_on, glint)" "$(glint)" 'se_on'
check T-MAG-1 "and it glows" "$(glint)" 'enchantment_glint_override'

echo "== T-MAG-2 range and timing (basic magnet, range 8)"
kill_items; stand
ctl select 2 > /dev/null    # the magnet works from any slot
drop_at $((PX + 7)) $PZ diamond 100
w 12
check T-MAG-2 "an item 7 blocks away is gone from its spot within 10 ticks (+ctl lag)" "$(items_at $((PX + 7)) $PZ)" '^0$'
w 10
check T-MAG-2 "and picked up (pickup delay set to 0 at the feet)" "$(count_item diamond)" '^[1-9]'
drop_at $((PX + 4)) $PZ emerald 100
w 2
check T-MAG-2 "an item 4 blocks away moves on the next tick" "$(items_at $((PX + 4)) $PZ)" '^0$'
drop_at $((PX + 12)) $PZ gold_ingot
w 40
check G-MAG-1 "an item 12 blocks away (outside range 8) stays" "$(items_at $((PX + 12)) $PZ)" '^1$'
kill_items

echo "== sneaking pauses it"
stand
ctl key shift down > /dev/null
drop_at $((PX + 5)) $PZ iron_ingot
w 30
check G-MAG-2 "while sneaking nothing is pulled" "$(items_at $((PX + 5)) $PZ)" '^1$'
ctl key shift up > /dev/null
w 15
check G-MAG-2 "standing up again pulls it" "$(items_at $((PX + 5)) $PZ)" '^0$'

echo "== T-MAG-3 own drops"
kill_items; stand
q "give @s minecraft:redstone 1"
ctl select redstone > /dev/null
q "tp @s $PX.5 100 $PZ.5 -90 0"; w 3      # face +x and throw it
ctl drop > /dev/null
w 15
n=$(res "execute if entity @e[type=minecraft:item,x=$PX,y=99,z=$((PZ - 2)),dx=6,dy=3,dz=4,distance=1.5..]")
check T-MAG-3 "an item the player dropped is not pulled back during its 40-tick delay" "$n" '^1$'
w 50
check T-MAG-3 "after the delay it is pulled and picked up" "$(count_item redstone)" '^[1-9]'

echo "== T-MAG-4 inhibitor"
kill_items; stand
q "setblock $((PX + 6)) 100 $((PZ + 4)) sunnyevolution:displacement_inhibitor"
drop_at $((PX + 6)) $PZ lapis_lazuli
w 40
check T-MAG-4 "an item 4 blocks from an inhibitor is never pulled" "$(items_at $((PX + 6)) $PZ)" '^1$'
q "setblock $((PX + 6)) 100 $((PZ + 4)) minecraft:air"
w 25
check T-MAG-4 "with the inhibitor gone it is pulled" "$(items_at $((PX + 6)) $PZ)" '^0$'

echo "== advanced magnet (range 32) and T-MAG-5 orbs"
kill_items; stand
q "clear @s"
q "give @s sunnyevolution:advanced_item_magnet"
ctl select 1 > /dev/null; w 2
sneak_click; w 4
check G-MAG-3 "the advanced magnet turns on" "$(glint)" 'se_on'
drop_at $((PX + 20)) $PZ diamond 100
w 25
check G-MAG-3 "an item 20 blocks away is pulled (range 32, full scan every 10 ticks)" "$(items_at $((PX + 20)) $PZ)" '^0$'
q "xp set @s 0 points"; w 2
q "summon minecraft:experience_orb $((PX + 6)).5 100 $PZ.5 {Value:7s,Count:1}"
w 2
v=$(res "data get entity @e[type=minecraft:experience_orb,limit=1,sort=nearest] Value")
check T-MAG-5c "control: the summoned orb holds 7 XP (else the summon NBT, not the magnet, is wrong) (got $v)" "$v" '^7$'
check T-MAG-5 "orbs 6 blocks away are not absorbed by the magnet (still there after 2 ticks)" "$(res "execute if entity @e[type=minecraft:experience_orb,x=$((PX + 5)),y=99,z=$((PZ - 1)),dx=2,dy=3,dz=2]")" '^[1-9]'
q "kill @e[type=minecraft:experience_orb,x=290,y=95,z=0,dx=52,dy=15,dz=22]"
q "xp set @s 0 points"; w 2
q "summon minecraft:experience_orb $((PX + 4)).5 100 $PZ.5 {Value:7s,Count:1}"
w 2
check T-MAG-5 "orbs 4 blocks away are absorbed at once" "$(res "execute if entity @e[type=minecraft:experience_orb,x=$((PX + 3)),y=99,z=$((PZ - 1)),dx=2,dy=3,dz=2]")" '^0$'
check T-MAG-5 "and their XP goes to the player" "$(res 'xp query @s points')" '^[1-9]'
shotcheck G-MAG-4 "the glowing magnet in the hotbar" magnets-hotbar 1
kill_items
q "gamemode creative"
summary
