#!/bin/bash
# Machines (spec 06): the combustion generator's charge slot and redstone control, the mob grinder's fake-player kill
# with its weapon (wear without breaking, enchantments, player-kill XP), item collection and the show-area outline.
# Built at x = 2000..2060 (parity audit B).
#   bash tools/ingame/features_b_machines.sh
# Ids G-B-GEN-*, G-B-GRD-* (no tests.md ids cover these rows).
cd "$(dirname "$0")"
. ./features_lib.sh

safe_world
arena 1996 0 2062 22 10
q "clear @s"
q "kill @e[type=!minecraft:player,x=1996,y=95,z=0,dx=66,dy=20,dz=22]"
q "tp @s 2020.5 100 2.5 0 20"; w 20

energy_of() { echo "$1" | grep -oE 'se_energy"?: *-?[0-9]+' | grep -oE '\-?[0-9]+$' | head -1; }

echo "== combustion generator: charge slot"
G="2030 100 10"
q "setblock $G sunnyevolution:combustion_generator[facing=north]"
w 2
q 'item replace block 2030 100 10 container.3 with sunnyevolution:corona_capacitor[minecraft:custom_data={se_modules:[{id:"corona_energy_module",at:[I;0,0]}],se_energy:0L}]'
q "item replace block $G container.0 with minecraft:coal 4"
w 80
it=$(nbt $G Items)
e1=$(energy_of "$it")
if fgt "${e1:-0}" 0; then pass G-B-GEN-1 "the charge slot charges an energy item (capacitor se_energy $e1 after ~80 ticks)"; else fail G-B-GEN-1 "the charge slot charges an energy item" "$it"; fi
check G-B-GEN-1 "the generator is active while burning" "$(bs $G)" 'active=true'
# A plain item in the charge slot: refused (the slot accepts energy items only).
q "setblock 2031 100 10 minecraft:hopper[facing=west]"
q "item replace block 2031 100 10 container.0 with minecraft:dirt 1"
w 30
checkn G-B-GEN-2 "a hopper cannot put dirt (no burn time, not an energy item) into the generator" "$(nbt $G Items)" 'minecraft:dirt'
q "setblock 2031 100 10 minecraft:air"

echo "== combustion generator: redstone control"
R="2040 100 10"
q "setblock $R sunnyevolution:combustion_generator[facing=north]"
q "data merge block $R {redstone:1}"          # on with signal
q "item replace block $R container.0 with minecraft:coal 4"
w 30
check G-B-GEN-3 "mode 'on with signal', no signal: not producing (active=false)" "$(bs $R)" 'active=false'
check G-B-GEN-3 "and the fuel stays in the slot (4 coal)" "$(nbt $R Items)" 'count: *4'
q "setblock 2040 100 11 minecraft:redstone_block"
w 30
check G-B-GEN-4 "with a signal it produces (active=true)" "$(bs $R)" 'active=true'
e=$(num "$(nbt $R E)")
if fgt "$e" 0; then pass G-B-GEN-4 "and stores energy ($e)"; else fail G-B-GEN-4 "and stores energy" "E $e"; fi
q "data merge block $R {redstone:2}"          # on without signal
w 30
check G-B-GEN-5 "mode 'on without signal' with a signal: stops (active=false)" "$(bs $R)" 'active=false'
q "setblock 2040 100 11 minecraft:air"
w 30
check G-B-GEN-5 "and the signal removed: produces again" "$(bs $R)" 'active=true'
q "data merge block $R {redstone:0}"
w 10
check G-B-GEN-6 "mode 'always on' ignores the signal" "$(bs $R)" 'active=true'
q "tp @s 2040.5 101 6.5 0 30"; w 5
shotcheck G-B-GEN-7 "the active generator (fan, active face)" b-machines-generator-active 1

echo "== mob grinder: weapon, kill, XP"
M="2001 100 10"
# Facing east: the kill zone (a = 4) is x 2002..2008, y 97..103, z 7..13.
q "setblock $M sunnyevolution:mob_grinder[facing=east]"
q "setblock 2000 100 10 minecraft:chest[facing=west]"   # behind it: the collected items land here
for z in 9 10 11; do q "summon minecraft:pig 2005.5 100 $z.5 {NoAI:1b,PersistenceRequired:1b}"; done
w 2
n0=$(res 'execute if entity @e[type=minecraft:pig,x=2002,y=97,z=7,dx=7,dy=7,dz=7]')
check G-B-GRD-0 "control: 3 pigs in the kill zone" "$n0" '^3$'
# Weapon: a diamond sword (1561) with 2 uses left and Fire Aspect; energy for many kills; collect items on.
ok=$(c 'item replace block 2001 100 10 container.1 with minecraft:diamond_sword[minecraft:damage=1559,minecraft:enchantments={fire_aspect:2}]')
echo "$ok" | grep -q '"success": *true' || q 'item replace block 2001 100 10 container.1 with minecraft:diamond_sword[minecraft:damage=1559,minecraft:enchantments={levels:{fire_aspect:2}}]'
q "data merge block $M {E:1000000L,collect_items:1b}"
w 160    # the first look may wait 100 ticks; then a kill every 5 ticks
n=$(res 'execute if entity @e[type=minecraft:pig,x=2002,y=97,z=7,dx=7,dy=7,dz=7]')
check G-B-GRD-1 "the grinder kills the 3 pigs in its zone" "$n" '^0$'
it=$(nbt $M Items)
check G-B-GRD-2 "the weapon is still there after 3 hits with 2 uses left" "$it" 'diamond_sword'
check G-B-GRD-2 "it wore down to 1 use left (damage 1560) and stopped there" "$it" 'damage"?: *1560'
e=$(num "$(nbt $M E)")
if fgt 1000000 "$e"; then pass G-B-GRD-3 "kills cost energy (E $e < 1,000,000)"; else fail G-B-GRD-3 "kills cost energy" "E $e"; fi
w 40
xp=$(num "$(nbt $M xp)")
if fgt "$xp" 0; then pass G-B-GRD-4 "pig XP orbs (dropped only on a player kill) went into the XP store ($xp)"; else fail G-B-GRD-4 "player-kill XP collected" "xp $xp"; fi
ch=$(nbt 2000 100 10 Items)
check G-B-GRD-5 "item collection: the drops went into the chest behind the grinder" "$ch" 'porkchop'
check G-B-GRD-6 "the held weapon's Fire Aspect applied (cooked porkchop dropped)" "$ch$(ctl entities 30 item)" 'cooked_porkchop'
left=$(res 'execute if entity @e[type=minecraft:item,x=2001,y=96,z=6,dx=9,dy=9,dz=9]')
check G-B-GRD-5 "no drops left lying in the zone" "$left" '^0$'

echo "== mob grinder: blocklist and players"
q "summon minecraft:armor_stand 2004.5 100 10.5"
q "gamemode survival"; q "tp @s 2003.5 100 12.5 -90 0"; w 120
q "gamemode creative"
check G-B-GRD-7 "an armour stand (cfg grinderBlocklist) is left alone" "$(res 'execute if entity @e[type=minecraft:armor_stand,x=2002,y=97,z=7,dx=7,dy=7,dz=7]')" '^1$'
h=$(ctl state | python -c "import sys,json; print(json.load(sys.stdin)['player']['health'])")
check G-B-GRD-7 "a survival player in the zone is not hit (grinderHitsPlayers false; health $h)" "$h" '^20'
q "kill @e[type=minecraft:armor_stand,x=1996,y=95,z=0,dx=66,dy=20,dz=22]"

echo "== mob grinder: show area"
q "data merge block $M {show:1b,aoe:4}"
q "gamemode spectator"; q "gamerule send_command_feedback false"
q "tp @s 2005.5 107 -1.5 0 30"; w 210
shotcheck G-B-GRD-8 "show-area on: the 7x7x7 kill zone outline in front of the grinder" b-machines-grinder-area 2
q "gamerule send_command_feedback true"; q "gamemode creative"
summary
