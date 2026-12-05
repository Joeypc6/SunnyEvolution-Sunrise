#!/bin/bash
# Energy nodes and the node linker in game (spec 04, 14 "Energy node beams"; tests.md T-NOD-7/8/12). Built at
# x = 1200..1300.
#   bash tools/ingame/features_a_nodes.sh
# Machines used: entity_sensor and mob_grinder (energy stores that take energy), combustion_generator (gives
# energy, takes none), creative_energy_source (pushes into its neighbours).
# Ids: tests.md where one fits, else G-NOD-*.
cd "$(dirname "$0")"
. ./features_lib.sh

safe_world
arena 1196 -2 1300 40 10
q "clear @s"
view_on() { q "gamemode spectator"; q "gamerule send_command_feedback false"; q "tp @s $1"; w 215; }
view_off() { q "gamerule send_command_feedback true"; q "gamemode creative"; }
# The count of an item in the player's inventory, from the inventory's own totals (cnt also counts the held stack).
cnt() { ctl inventory | python -c "import sys,json
d=json.load(sys.stdin); c=d.get('counts') or {}
print(c.get('$1', c.get('minecraft:$1', 0)))"; }
E() { num "$(nbt $1 $2 $3 E)"; }
# Aim at a point (a node's centre, or inside an IO node's offset shape) (nodes are small: aim after crouching) and right-click, sneaking or not.
use_at() { ctl look-at $1.${4:-5} $2.5 $3.5 > /dev/null; w 2; right_click; w 4; }
sneak_use_at() { ctl key shift down > /dev/null; w 3; ctl look-at $1.${4:-5} $2.5 $3.5 > /dev/null; w 2; right_click; w 3; ctl key shift up > /dev/null; w 3; }
last() { msgs 2; }
linker() { q "clear @s"; q "give @s sunnyevolution:node_linker"; ctl select 1 > /dev/null; w 2; }
clear_linker() { ctl key shift down > /dev/null; w 3; ctl look 0 -90 > /dev/null; w 2; right_click; w 3; ctl key shift up > /dev/null; w 2; }

echo "== IO node, output (T-NOD-7)"
q "setblock 1202 100 10 sunnyevolution:entity_sensor"
q "data merge block 1202 100 10 {range:1}"
q "setblock 1201 100 10 sunnyevolution:solarium_io_node[facing=east,mode=output]"
q "data merge block 1201 100 10 {E:1000000L}"
w 20
s=$(E 1202 100 10); n=$(E 1201 100 10)
if fgt "$s" 0 && fgt 1000000 "$n"; then pass T-NOD-7 "an output IO node pushes into the machine it faces (machine $s E, node 1,000,000 -> $n)"
else fail T-NOD-7 "output IO node pushes into its machine" "machine $s node $n"; fi
q "setblock 1203 100 10 sunnyevolution:entity_sensor"      # behind the machine, not faced: gets nothing from the node
q "setblock 1201 100 12 sunnyevolution:entity_sensor"      # beside the node (not faced)
q "data merge block 1201 100 10 {E:1000000L}"
w 20
check G-NOD-1 "the IO node's store is only on its facing side: a store beside it gets nothing" "$(E 1201 100 12)" '^0$'

echo "== IO node, input"
q "setblock 1210 100 10 sunnyevolution:creative_energy_source"
q "setblock 1209 100 10 sunnyevolution:solarium_io_node[facing=east,mode=input]"
w 20
n=$(E 1209 100 10)
if fgt "$n" 0; then pass G-NOD-2 "an input IO node takes what the machine it faces pushes (E $n)"; else fail G-NOD-2 "input IO node fills from a pushing machine" "E $n"; fi
q "setblock 1212 100 10 sunnyevolution:combustion_generator"
q "data merge block 1212 100 10 {E:20000L}"
q "setblock 1213 100 10 sunnyevolution:solarium_io_node[facing=west,mode=input]"
w 20
echo "  input IO node beside a generator: node $(E 1213 100 10), generator $(E 1212 100 10) (the generator pushes on its own, 06)"

echo "== mode toggle: sneak + right-click"
q "item replace entity @s weapon.mainhand with air"
q "tp @s 1209.5 100 13.5 180 20"; w 4
sneak_use_at 1209 100 10 8
check G-NOD-4 "sneak + right-click (empty hand) toggles input -> output" "$(bs 1209 100 10)" 'mode=output'
if bs 1209 100 10 | grep -q mode=output; then
  sneak_use_at 1209 100 10 8
  check G-NOD-4 "and back to input" "$(bs 1209 100 10)" 'mode=input'
fi

echo "== linker: remember a node (sneak + right-click)"
WN="1225 102 10"
q "setblock $WN sunnyevolution:corona_wireless_node"
q "data merge block $WN {E:4000000L}"
linker
q "tp @s 1225.5 100 12.5 180 10"; w 6
sneak_use_at 1225 102 10
ml=$(msgs 3)
check G-NOD-5 "sneak + right-click a node with the linker: \"Node position saved\"" "$ml" 'Node position saved'
checkn G-NOD-5 "and the linker stays bound (not \"Linker cleared\" by the same click)" "$ml" 'Linker cleared'
echo "  linker after the click: $(ctl inventory | python -c "import sys,json; d=json.load(sys.stdin); print(json.dumps(d.get('hotbar',[{}])[0])[:200])")"
# The rest uses a linker bound by its item data (what a working sneak + right-click leaves in it), so the link rules
# are checked even while the binding click fails.
bound() { q "clear @s"; q "give @s sunnyevolution:node_linker[minecraft:custom_data={node:[I;$1,$2,$3],dim:\"minecraft:overworld\"}]"; ctl select 1 > /dev/null; w 2; }

echo "== wireless node: machine links (T-NOD-8)"
# Machines: mob grinders (full blocks that take energy). Sneak + click a machine: the block's own screen is skipped and
# the bound linker's link logic runs (04 Q11 rule 4).
q "setblock 1222 100 13 sunnyevolution:mob_grinder"
q "setblock 1228 100 13 sunnyevolution:mob_grinder"
bound 1225 102 10
sneak_use_at 1222 100 13
check G-NOD-6 "bound linker on a machine: \"Machine linked\"" "$(msgs 3)" 'Machine linked'
bound 1225 102 10
sneak_use_at 1228 100 13
m=$(nbt $WN machines)
check G-NOD-6 "the wireless node lists 2 machine links" "$m" '^\[I;( ?-?[0-9]+,){13} ?-?[0-9]+\]$'
w 20
a=$(E 1222 100 13); b=$(E 1228 100 13); wn=$(E $WN)
if fgt "$a" 0 && fgt "$b" 0 && fgt 4000000 "$wn"; then pass T-NOD-8 "output wireless node feeds both linked machines ($a, $b; node $wn)"
else fail T-NOD-8 "wireless node feeds its machines" "machines $a $b node $wn"; fi
bound 1225 102 10
sneak_use_at 1228 100 13
check G-NOD-6 "clicking a linked machine again: \"Link removed\"" "$(msgs 3)" 'Link removed'
check G-NOD-6 "1 machine link left" "$(nbt $WN machines)" '^\[I;( ?-?[0-9]+,){6} ?-?[0-9]+\]$'
# Input mode: pulls from a machine that gives energy (a generator holding 20,000 E).
WI="1235 102 10"
q "setblock $WI sunnyevolution:corona_wireless_node[mode=input]"
q "setblock 1235 100 13 sunnyevolution:combustion_generator"
q "data merge block 1235 100 13 {E:20000L}"
q "tp @s 1235.5 100 11.5 180 10"; w 6
bound 1235 102 10
sneak_use_at 1235 100 13
echo "  msg: $(msgs 2 | head -c 200)"
w 30
wi=$(E $WI)
if fgt "$wi" 0; then pass G-NOD-7 "an input wireless node pulls from its linked machine (node E $wi, generator $(E 1235 100 13))"
else fail G-NOD-7 "input wireless node pulls from a machine" "node $wi gen $(E 1235 100 13) machines $(nbt $WI machines)"; fi

echo "== node links, balancing, beams"
R1="1245 102 10"; R2="1251 102 10"; R3="1248 102 16"
q "setblock $R1 sunnyevolution:solarium_relay_node"
q "setblock $R2 sunnyevolution:corona_relay_node"
q "setblock $R3 sunnyevolution:radiant_relay_node"
q "data merge block $R1 {E:4000000L}"
q "tp @s 1250.5 100 13.5 180 10"; w 6
bound 1245 102 10
use_at 1251 102 10
check G-NOD-8 "bound linker on a second node: \"Nodes linked\"" "$(msgs 3)" 'Nodes linked'
check G-NOD-8 "R1 and R2 linked both ways" "$(nbt $R1 links)|$(nbt $R2 links)" '1251, ?102, ?10.*\|.*1245, ?102, ?10'
q "tp @s 1248.5 100 13.5 0 10"; w 4
bound 1251 102 10
use_at 1248 102 16
w 60
f1=$(python -c "print(round($(E $R1)/4e6,3))"); f2=$(python -c "print(round($(E $R2)/16e6,3))")
echo "  fills after 60 ticks: solarium $f1, corona $f2, radiant $(E $R3)"
if fgt "$f2" 0 && fgt "$(E $R3)" 0; then pass G-NOD-9 "energy flows from the full node into the linked ones"; else fail G-NOD-9 "energy flows along links" "R1 $(E $R1) R2 $(E $R2) R3 $(E $R3)"; fi
q "clear @s"
w 10
q "tp @s 1248.5 102.2 12.6 -90 0"; w 4
ctl look-at 1251.5 102.5 10.5 > /dev/null; w 10
shotcheck G-NOD-HUD "look-at HUD on the corona relay: Charge: x / 16,000,000 E [p%], Links: n / 16" nodes-hud 1
# Beams show while energy flows (they fade out once the network is balanced): refill R1 just before each picture,
# with command feedback off so no chat covers the view.
q "setblock 1244 103 17 minecraft:glass"
q "gamerule send_command_feedback false"
q "tp @s 1244.5 104 17.5 -142 18"; w 215
q "data merge block $R1 {E:4000000L}"; q "data merge block $R2 {E:0L}"; q "data merge block $R3 {E:0L}"; w 12
shotcheck G-NOD-BEAM "node beams while energy flows (4 crossed additive quads, end caps), spark rings in tier colours" nodes-beams 0
q "give @s sunnyevolution:node_linker"; ctl select 1 > /dev/null
q "data merge block $R1 {E:4000000L}"; q "data merge block $R2 {E:0L}"; q "data merge block $R3 {E:0L}"; w 12
shotcheck G-NOD-BEAM "beams with the linker held: blue highlight texture on every link" nodes-beams-linker 0
q "clear @s"
view_off
view_on "1225.5 104 15.5 180 20"
shotcheck G-NOD-BEAM "wireless node: red orb ring, small sprites travelling to the linked machine" nodes-wireless 1
view_off

echo "== broken node keeps energy and mode, not links (Q9, T-NOD-12)"
IO="1260 100 10"
q "setblock 1261 100 10 sunnyevolution:combustion_generator"       # takes nothing: the node keeps its energy
q "setblock $IO sunnyevolution:solarium_io_node[facing=east,mode=output]"
q "data merge block $IO {E:1000000L}"
q "setblock 1260 102 10 sunnyevolution:solarium_relay_node"
q "tp @s 1260.5 100 12.5 180 10"; w 6
bound 1260 102 10
use_at 1260 100 10 8
check T-NOD-12 "the IO node has a link" "$(nbt $IO links)" '1260, ?102, ?10'
q "clear @s"
q "kill @e[type=minecraft:item,x=1255,y=95,z=5,dx=10,dy=10,dz=10]"
e0=$(E $IO)
q "setblock $IO minecraft:air destroy"
w 10
it=$(c "data get entity @e[type=minecraft:item,x=1258,y=98,z=8,dx=4,dy=4,dz=4,limit=1] Item")
check T-NOD-12 "the dropped node item keeps its energy ($e0)" "$it" "E: ?${e0}L"
check T-NOD-12 "and its mode (output)" "$it" 'output'
check T-NOD-12 "the partner drops its half of the link" "[$(nbt 1260 102 10 links)]" '^\[(\[I;\])?\]$'
q "tp @s 1260.5 100 10.5"; w 15
check T-NOD-12 "picked the node item up" "$(cnt sunnyevolution:solarium_io_node)" '^1$'
IO="1258 100 13"
q "tp @s 1258.5 100 16.5 180 40"; w 4
ctl select 1 > /dev/null
ctl interact 1258 99 13 up > /dev/null; w 6
check T-NOD-12 "placed again (on the floor): an IO node in output mode" "$(bs $IO)" 'solarium_io_node.*mode=output'
check T-NOD-12 "with its energy back" "$(E $IO)" "^$e0$"
check T-NOD-12 "and no links" "[$(nbt $IO links)]" '^\[(\[I;\])?\]$'
q "clear @s"
summary
