#!/bin/bash
# Fusion crafting in game (spec 05, 12 "fusion*" keys at their defaults, 13 "Fusion core screen"; tests.md T-FUS-2,
# T-FUS-6, T-FUS-13). Built at x = 1400..1500.
#   bash tools/ingame/features_a_fusion.sh
# One full craft: corona_fusion_injector from a solarium_fusion_injector catalyst and 8 ingredients (solarium tier,
# 32,000 E) on 8 eclipse injectors fed by creative sources, started from the core screen's Fuse button.
# Config: only the defaults can be checked here (fusionRange 16, fusionMinDistance 2, fusionChargeTicks /
# fusionCraftTicks eclipse 60); another value needs a config change and a restart.
# Ids: tests.md where one fits, else G-FUS-*.
cd "$(dirname "$0")"
. ./features_lib.sh

safe_world
arena 1396 -2 1500 50 10
q "clear @s"
view_on() { q "gamemode spectator"; q "gamerule send_command_feedback false"; q "tp @s $1"; w 215; }
view_off() { q "gamerule send_command_feedback true"; q "gamemode creative"; }
hand() { q "clear @s"; [ -n "$1" ] && q "give @s $1"; ctl select 1 > /dev/null; w 2; }
items_of() { nbt $1 $2 $3 Items; }
# The count of an item in the player's inventory, from the inventory's own totals (cnt also counts the held stack).
cnt() { ctl inventory | python -c "import sys,json
d=json.load(sys.stdin); c=d.get('counts') or {}
print(c.get('$1', c.get('minecraft:$1', 0)))"; }
# Right-click the injector at I (facing up: a 6-pixel slab, so aim at its top, not the full block's).
inj_use() { ctl look-at 1402.5 100.3 10.5 > /dev/null; w 2; right_click; w 5; }

echo "== injector right-click (05 \"Injector interaction\")"
I="1402 100 10"
q "setblock $I sunnyevolution:eclipse_fusion_injector[facing=up]"
q "tp @s 1402.5 100 13.5 180 35"; w 4
hand "minecraft:diamond 5"
inj_use
echo "  after the click: injector [$(items_of $I)], main hand $(ctl inventory | python -c "import sys,json; d=json.load(sys.stdin); print(json.dumps(d.get('hotbar',[{}])[0])[:120], 'offhand', json.dumps(d.get('offhand'))[:160])")"
check G-FUS-1 "right-click with 5 diamonds, injector empty: all 5 go in" "$(items_of $I)" 'count: 5.*diamond|diamond.*count: 5'
check G-FUS-1 "the hand is empty" "$(cnt minecraft:diamond)" '^0$'
ctl select 1 > /dev/null
inj_use
check G-FUS-2 "empty hand on a full injector takes the stack into the hand" "$(cnt minecraft:diamond)" '^5$'
check G-FUS-2 "the injector is empty" "[$(items_of $I)]" '^\[(\[\])?\]$'
inj_use      # put the 5 back
q "give @s minecraft:stick"
ctl select 1 > /dev/null
q "kill @e[type=minecraft:item,x=1396,y=95,z=0,dx=20,dy=10,dz=20]"
inj_use      # holding a stick (slot 1 now holds the stick)
n=$(res "execute if entity @e[type=minecraft:item,x=1400,y=99,z=11,dx=5,dy=3,dz=5]")
check G-FUS-3 "holding another item on a full injector: the stack drops at the player's feet" "$n" '^[1-9]'
check G-FUS-3 "and the injector is empty" "[$(items_of $I)]" '^\[(\[\])?\]$'
q "kill @e[type=minecraft:item,x=1396,y=95,z=0,dx=20,dy=10,dz=20]"
hand ""
q "item replace entity @s weapon.offhand with air"
ctl key shift down > /dev/null; w 3; ctl look-at 1402.5 100.3 10.5 > /dev/null; w 2; right_click; w 3; ctl key shift up > /dev/null; w 3
m4=$(msgs 4 | python -c "import sys,json; print(' / '.join(json.load(sys.stdin).get('chat',[])))")
check G-FUS-4 "sneak + right-click: single-item mode on" "$(nbt $I single)" '^1b?$'
echo "  messages after one sneak click (newest first): $m4"
check G-FUS-4 "chat shows the new mode" "$m4" '^Single item mode: on'
checkn G-FUS-4 "one click toggles once (not on and then off again)" "$m4" 'Single item mode: off.*Single item mode: on|Single item mode: on.*Single item mode: off'
hand "minecraft:diamond 5"
inj_use
check G-FUS-4 "single-item mode: only 1 goes in" "$(items_of $I)" 'count: 1[^0-9].*diamond|diamond.*count: 1[^0-9]|^\[\{[^}]*id: "minecraft:diamond"[^}]*\}\]$'
check G-FUS-4 "4 stay in the hand" "$(cnt minecraft:diamond)" '^4$'
hand ""

echo "== automation (hoppers)"
I2="1406 100 10"
q "setblock $I2 sunnyevolution:eclipse_fusion_injector[facing=up]"
q "setblock 1406 101 10 minecraft:hopper[facing=down]"
q "item replace block 1406 101 10 container.0 with minecraft:diamond 3"
w 40
check G-FUS-5 "a hopper above puts items into the injector" "$(items_of $I2)" 'diamond'
q "setblock 1406 101 10 minecraft:air"
q "setblock 1406 99 10 minecraft:hopper[facing=east]"
q "setblock 1407 99 10 minecraft:chest"
w 80
check G-FUS-5 "a hopper below takes them out" "$(nbt 1407 99 10 Items)" 'diamond'
q "setblock 1406 99 10 minecraft:stone"; q "setblock 1407 99 10 minecraft:stone"
# The core: catalyst insert-only, output extract-only.
FC2="1412 100 10"
q "setblock $FC2 sunnyevolution:fusion_core"
q "setblock 1412 101 10 minecraft:hopper[facing=down]"
q "item replace block 1412 101 10 container.0 with sunnyevolution:solarium_fusion_injector 1"
w 30
check G-FUS-6 "a hopper above fills the core's catalyst slot" "$(items_of $FC2)" 'solarium_fusion_injector'
q "setblock 1412 101 10 minecraft:air"
q "setblock 1412 99 10 minecraft:hopper[facing=east]"
q "setblock 1413 99 10 minecraft:chest"
w 60
check G-FUS-6 "a hopper below can't take the catalyst (insert-only)" "$(items_of $FC2)" 'solarium_fusion_injector'
checkn G-FUS-6 "the chest under it stays empty" "$(nbt 1413 99 10 Items)" 'solarium_fusion_injector'

echo "== a full craft (05 crafting cycle, T-FUS-6, T-FUS-13)"
CX=1450; CZ=30; FC="$CX 100 $CZ"
q "setblock $FC sunnyevolution:fusion_core"
q "setblock $CX 100 $((CZ + 1)) minecraft:comparator[facing=north]"
# 6 injectors in the x tube (distance 4, rows z-1, z, z+1), 2 in the y tube (y+4, x and x+1), each with a source behind.
INJ=""
for dz in -1 0 1; do
  INJ="$INJ $((CX + 4)),100,$((CZ + dz)),west $((CX - 4)),100,$((CZ + dz)),east"
  q "setblock $((CX + 5)) 100 $((CZ + dz)) sunnyevolution:creative_energy_source"
  q "setblock $((CX - 5)) 100 $((CZ + dz)) sunnyevolution:creative_energy_source"
done
INJ="$INJ $CX,104,$CZ,down $((CX + 1)),104,$CZ,down"
q "setblock $CX 105 $CZ sunnyevolution:creative_energy_source"
q "setblock $((CX + 1)) 105 $CZ sunnyevolution:creative_energy_source"
ING=(sunnyevolution:corona_core minecraft:diamond minecraft:diamond minecraft:diamond minecraft:diamond
     sunnyevolution:solarium_core sunnyevolution:solarium_core sunnyevolution:solarium_block)
k=0
for s in $INJ; do
  IFS=, read x y z f <<< "$s"
  q "setblock $x $y $z sunnyevolution:eclipse_fusion_injector[facing=$f]"
  q "item replace block $x $y $z container.0 with ${ING[$k]} 1"
  k=$((k + 1))
done
q "item replace block $FC container.0 with sunnyevolution:solarium_fusion_injector 1"
w 30
check G-FUS-7 "the core found its 8 injectors" "$(nbt $FC inj)" '^\[I;( ?-?[0-9]+,){23} ?-?[0-9]+\]$'
check G-FUS-7 "status ready (4)" "$(nbt $FC status)" '^4$'
check T-FUS-13 "comparator: idle with a recipe that can start reads 1" "$(num "$(nbt $CX 100 $((CZ + 1)) OutputSignal)")" '^1$'
q "tp @s $((CX + 2)).5 100 $((CZ + 4)).5 160 20"; w 4
ctl select 9 > /dev/null
ctl interact $CX 100 $CZ south > /dev/null; w 8
checkn G-FUS-SCR "the fusion core screen opens" "[$(screen)]" '^\[(playing)?\]$' 
read OX OY < <(origin 29 138)
shotcheck G-FUS-SCR "fusion core screen 218 x 220: catalyst -> output slots, injector items, status ready, Fuse button" fusion-screen-ready 1
if [ -n "$OX" ]; then ctl click-at $((OX + 109)) $((OY + 119)) > /dev/null; fi
w 5
st=$(nbt $FC status)
check G-FUS-8 "Fuse pressed: charging (5)" "$st" '^5$'
c2=$(num "$(nbt $CX 100 $((CZ + 1)) OutputSignal)")
shotcheck G-FUS-SCR "fusion core screen while charging (progress)" fusion-screen-charging 0
ctl close > /dev/null
check T-FUS-13 "comparator while charging reads 2" "$c2" '^2$'
check G-FUS-9 "each loaded injector's target e = floor(32000 / 8) + 8 = 4008" "$(nbt $((CX + 4)) 100 $CZ target)" '^4008L?$'
check G-FUS-9 "eclipse charge time (fusionChargeTicks default 60): rate floor(4008 / 60) = 66" "$(nbt $((CX + 4)) 100 $CZ rate)" '^66L?$'
q "gamemode spectator"; q "tp @s $((CX + 2)).5 103 $((CZ + 6)).5 162 22"
shotcheck G-FUS-FX "fusion charging (chat may show): injector charge glow" fusion-charging 1
# Wait for crafting (charge ~61 ticks).
for _ in $(seq 1 20); do [ "$(nbt $FC status)" = 6 ] && break; w 5; done
check G-FUS-10 "charged: crafting (6)" "$(nbt $FC status)" '^6$'
check T-FUS-6 "eclipse craft time (fusionCraftTicks default 60)" "$(nbt $FC time)" '^60$'
check T-FUS-13 "comparator while crafting reads 3" "$(num "$(nbt $CX 100 $((CZ + 1)) OutputSignal)")" '^3$'
shotcheck G-FUS-FX "fusion crafting (chat may show): items spiralling into the core, sparks" fusion-crafting 0
q "gamemode creative"
for _ in $(seq 1 30); do items_of $FC | grep -q corona_fusion_injector && break; w 5; done
check G-FUS-11 "the craft completes: corona_fusion_injector in the output" "$(items_of $FC)" 'corona_fusion_injector'
checkn G-FUS-11 "the catalyst is used up" "$(items_of $FC)" 'solarium_fusion_injector'
check G-FUS-11 "an injector's item was consumed" "[$(items_of $((CX + 4)) 100 $CZ)]" '^\[(\[\])?\]$'
check G-FUS-11 "and its charge reset to 0" "$(num "$(nbt $((CX + 4)) 100 $CZ E)")" '^0$'
w 12
check T-FUS-13 "comparator with the output present reads 15" "$(num "$(nbt $CX 100 $((CZ + 1)) OutputSignal)")" '^15$'

echo "== range and minimum distance (fusionRange 16, fusionMinDistance 2)"
RC="1450 100 45"
q "setblock $RC sunnyevolution:fusion_core"
q "setblock 1466 100 45 sunnyevolution:eclipse_fusion_injector[facing=west]"   # distance 16: used
q "setblock 1433 100 45 sunnyevolution:eclipse_fusion_injector[facing=east]"   # distance 17: not used
w 25
il=$(nbt $RC inj)
check G-FUS-12 "an injector 16 blocks away is used" "$il" '1466, ?100, ?45'
checkn G-FUS-12 "one 17 blocks away is not" "$il" '1433, ?100, ?45'
q "setblock 1453 100 45 sunnyevolution:eclipse_fusion_injector[facing=west]"   # distance 3: fine
w 25
check G-FUS-13 "distance 3 (> min distance 2) is used" "$(nbt $RC inj) status=$(nbt $RC status)" '1453, ?100, ?45.*status=0'
q "setblock 1452 100 45 sunnyevolution:eclipse_fusion_injector[facing=west]"   # distance 2: too close
w 25
check T-FUS-2 "an injector at distance 2: status \"injector too close\" (1), no injectors used" "$(nbt $RC status) [$(nbt $RC inj)]" '^1 \[(\[I;\])?\]$'
summary
