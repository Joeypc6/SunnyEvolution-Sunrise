#!/bin/bash
# Materials, ores and tier item rules in game (spec 01 "Blocks", "World generation", 02 "Tier-wide item rules",
# 09 "Eclipse crystal block" shards; tests.md T-MAT-8). Built at x = 1500..1600; ore generation is counted in fresh
# chunks at x 1000..1127 (overworld z 2000.., nether z 2000.., End main island).
#   bash tools/ingame/features_a_materials.sh
# Ids: tests.md where one fits, else G-MAT-*, G-GEN-*, G-TIER-*.
# Not scripted: the Eclipse Warden's dust shower (no kill path for the warden puppets, see features_warden.sh G-WD-16);
# the shield colour per tier (needs a chestpiece with shield modules taking a hit).
cd "$(dirname "$0")"
. ./features_lib.sh

safe_world
arena 1496 -2 1600 40 12
q "clear @s"
items_in() { res "execute if entity @e[type=minecraft:item,$1]"; }
view_on() { q "gamemode spectator"; q "gamerule send_command_feedback false"; q "tp @s $1"; w 215; }
view_off() { q "gamerule send_command_feedback true"; q "gamemode creative"; }

echo "== ore look: base texture with the animated glow overlay"
x=1510; for o in solarium_ore deepslate_solarium_ore nether_solarium_ore end_solarium_ore; do
  q "setblock $x 100 10 sunnyevolution:$o"; x=$((x + 2)); done
view_on "1513.5 101.2 6.5 0 15"
shotcheck G-MAT-ORE "four ores (stone, deepslate, nether, end) with the glow overlay" mat-ores-1 1
shot mat-ores-2 2
view_off

echo "== explosion and mob immunity (01)"
# A ring of the three blocks and stone around a TNT on a stone pad: stone goes, ours stay.
q "fill 1528 99 8 1534 99 14 minecraft:stone"
q "setblock 1530 100 11 sunnyevolution:solarium_block"
q "setblock 1532 100 11 sunnyevolution:radiant_solarium_block"
q "setblock 1531 100 10 sunnyevolution:charged_obsidian"
q "setblock 1531 100 12 minecraft:stone"
q "summon minecraft:tnt 1531.5 100 11.5 {fuse:1}"
w 20
check G-MAT-1 "TNT beside it: solarium_block stays" "$(bs 1530 100 11)" 'solarium_block'
check G-MAT-1 "radiant_solarium_block stays" "$(bs 1532 100 11)" 'radiant_solarium_block'
check G-MAT-1 "charged_obsidian stays" "$(bs 1531 100 10)" 'charged_obsidian'
check G-MAT-1 "(control) the stone beside it is blown away" "$(bs 1531 100 12)" 'air'
for b in "1530 100 11" "1532 100 11" "1531 100 10"; do
  check G-MAT-2 "($b) is in #minecraft:wither_immune and #minecraft:dragon_immune in game" \
    "$(res "execute if block $b #minecraft:wither_immune")$(res "execute if block $b #minecraft:dragon_immune")" '^11$'
done

echo "== enchanting power 4 (T-MAT-8) and the table offering our tools (02)"
T="1550 100 10"
q "setblock $T minecraft:enchanting_table"
# Four solarium blocks at bookshelf places (2 out, air between): 4 x 4 = 16 -> capped 15 -> third cost 30.
for p in "1548 100 10" "1552 100 10" "1550 100 8" "1550 100 12"; do q "setblock $p sunnyevolution:solarium_block"; done
ench() {   # put ITEM in the table, print the costs and bookcases the menu reports
  q "clear @s"; q "give @s $1"; q "give @s minecraft:lapis_lazuli 10"
  q "tp @s 1550.5 100 13.5 180 30"; w 4
  ctl select 9 > /dev/null
  ctl interact 1550 100 10 south > /dev/null; w 6
  local o; o=$(origin 8 84)
  if [ -n "$o" ]; then
    set -- $o
    ctl click-slot 0 > /dev/null; w 2              # the item from hotbar slot 1 on the cursor
    ctl click-at $(($1 + 23)) $(($2 + 55)) > /dev/null; w 8
  fi
  ctl menu | python -c "import sys,json
d=json.load(sys.stdin); i=d.get('info',{})
print('costs=%s bookcases=%s clues=%s' % (','.join(str(c) for c in i.get('costs',[])), i.get('bookcases'), json.dumps(i.get('clues'))))"
  ctl close > /dev/null; w 2
}
e=$(ench minecraft:diamond_pickaxe)
echo "  4 solarium blocks: $e"
check T-MAT-8 "4 solarium blocks at bookshelf places: power 15 (capped), third cost 30" "$e" 'costs=[0-9]+,[0-9]+,30 '
for p in "1548 100 10" "1552 100 10" "1550 100 8"; do q "setblock $p minecraft:air"; done
e1=$(ench minecraft:diamond_pickaxe)
echo "  1 solarium block: $e1"
c3=$(echo "$e1" | sed -n 's/^costs=[0-9]*,[0-9]*,\([0-9]*\) .*/\1/p')
if [ -n "$c3" ] && [ "$c3" -ge 8 ] && [ "$c3" -le 14 ]; then pass T-MAT-8 "one solarium block counts as 4 bookshelves (third cost $c3 in 8..14; 1 shelf would give 2..9)"
else fail T-MAT-8 "one solarium block counts as 4 bookshelves" "$e1"; fi
q "setblock 1550 100 12 minecraft:bookshelf"
for p in "1548 100 10" "1552 100 10" "1550 100 8"; do q "setblock $p minecraft:bookshelf"; done
for t in corona_pickaxe radiant_sword eclipse_axe; do
  e=$(ench sunnyevolution:$t)
  echo "  $t: $e"
  check G-TIER-1 "the enchanting table offers $t enchantments (non-zero costs, a clue)" "$e" 'costs=[1-9][0-9]*,[1-9][0-9]*,[1-9][0-9]* .*clues=\[[^]]*"'
done

echo "== dropped tools never despawn, the void destroys them (02)"
q "kill @e[type=minecraft:item,x=1496,y=-200,z=-2,dx=104,dy=330,dz=42]"
q "summon minecraft:item 1570.5 100 20.5 {Item:{id:\"sunnyevolution:corona_pickaxe\",count:1},Age:5990s}"
q "summon minecraft:item 1572.5 100 20.5 {Item:{id:\"minecraft:stick\",count:1},Age:5990s}"
q "summon minecraft:item 1574.5 100 20.5 {Item:{id:\"sunnyevolution:eclipse_chestpiece\",count:1},Age:5990s}"
w 40
check G-TIER-2 "a corona_pickaxe at Age 5990 is still there 40 ticks later" "$(items_in 'x=1570,y=99,z=20,dx=1,dy=3,dz=1')" '^1$'
check G-TIER-2 "an eclipse_chestpiece too" "$(items_in 'x=1574,y=99,z=20,dx=1,dy=3,dz=1')" '^1$'
check G-TIER-2 "(control) a stick at Age 5990 despawned" "$(items_in 'x=1572,y=99,z=20,dx=1,dy=3,dz=1')" '^0$'
age=$(c "data get entity @e[type=minecraft:item,x=1570,y=99,z=20,dx=1,dy=3,dz=1,limit=1] Age")
check G-TIER-2 "the tool's item entity never ages (Age pinned)" "$age" '-32768'
q "fill 1580 -64 20 1580 98 20 minecraft:air"   # a shaft to the void
q "summon minecraft:item 1580.5 90 20.5 {Item:{id:\"sunnyevolution:corona_pickaxe\",count:1}}"
w 300
check G-TIER-3 "a tool dropped into the void is destroyed" "$(items_in 'x=1579,y=-200,z=19,dx=2,dy=300,dz=2')" '^0$'

echo "== eclipse shards from the crystal after the defeat (01, 09)"
q "setblock 1590 105 30 sunnyevolution:eclipse_crystal"
q "data merge block 1590 105 30 {defeated:1b}"
w 5
q "kill @e[type=minecraft:item,x=1580,y=95,z=20,dx=20,dy=20,dz=20]"
q "setblock 1590 105 30 minecraft:air destroy"
w 10
sh=$(c "data get entity @e[type=minecraft:item,x=1585,y=95,z=25,dx=10,dy=15,dz=10,limit=1] Item")
check G-MAT-3 "a defeated crystal broken: 5 eclipse_shard drop" "$sh" 'count: 5.*eclipse_shard|eclipse_shard.*count: 5'

echo "== ore generation in fresh chunks (01)"
# count N X0 Z0 Y0 Y1 BLOCK [DIM]: the BLOCK count in a 16 x 16 column, by replacing it with glass (fill's result).
count() {
  local pre=""; [ -n "$7" ] && pre="execute in $7 run "
  local r; r=$(res "${pre}fill $1 $3 $2 $(($1 + 15)) $4 $(($2 + 15)) minecraft:glass replace sunnyevolution:$5")
  echo "${r:-x}"
}
gen() {  # DIM X0 Z0 NX NZ  : force-load and wait until the last chunk answers
  local pre="execute in $1 run "
  q "${pre}forceload add $2 $3 $(($2 + 16 * $4 - 1)) $(($3 + 16 * $5 - 1))"
  for _ in $(seq 1 90); do
    r=$(res "${pre}fill $(($2 + 16 * $4 - 1)) 120 $(($3 + 16 * $5 - 1)) $(($2 + 16 * $4 - 1)) 120 $(($3 + 16 * $5 - 1)) minecraft:air replace minecraft:bedrock")
    [ -n "$r" ] && return 0
    sleep 2
  done
  return 1
}
HIT=0
scan() {  # DIM X0 Z0 NX NZ Y0 Y1 BLOCK -> total (x when a chunk did not answer); HIT = chunks with any (file .hit)
  local tot=0 n hit=0
  for i in $(seq 0 $(($4 - 1))); do for k in $(seq 0 $(($5 - 1))); do
    n=$(count $(($2 + 16 * i)) $(($3 + 16 * k)) $6 $7 $8 "" $1)
    [ "$n" = x ] && { echo x; return; }
    tot=$((tot + n)); [ "$n" -gt 0 ] && hit=$((hit + 1))
  done; done
  echo $hit > "$OUT/.hit"
  echo $tot
}
# Overworld: 8 x 8 chunks. Rarity 1/10 -> about 6 blobs of size 8 (P(none) ~ 0.2 %).
gen minecraft:overworld 1000 2000 8 8 || echo "  overworld chunks did not load"
d=$(scan minecraft:overworld 1000 2000 8 8 -64 -48 deepslate_solarium_ore); dh=$(cat "$OUT/.hit")
s=$(scan minecraft:overworld 1000 2000 8 8 -64 -48 solarium_ore)
hi=$(scan minecraft:overworld 1000 2000 8 8 -40 30 deepslate_solarium_ore)
hs=$(scan minecraft:overworld 1000 2000 8 8 -40 30 solarium_ore)
echo "  overworld 64 chunks: Y -64..-48 deepslate $d (in $dh chunks) stone $s; Y -40..30 deepslate $hi stone $hs"
# 1 try in 1 of 10 chunks: about 6 chunks of 64 hold ore (a blob can cross a chunk edge); every chunk would be 64.
if [ "${dh:-99}" -ge 1 ] && [ "${dh:-99}" -le 20 ]; then pass G-GEN-1 "overworld: ore in $dh of 64 chunks (rarity 1/10: expected about 6, <= 20)"
else fail G-GEN-1 "overworld: rarity 1/10" "ore in ${dh:-?} of 64 chunks"; fi
check G-GEN-1 "overworld: solarium ore in Y -64..-48 (got $d + $s blocks in 64 chunks)" "$(( ${d/x/0} + ${s/x/0} ))" '^[1-9]'
check G-GEN-1 "overworld: deepslate variant where deepslate is replaced (got $d)" "$d" '^[1-9]'
check G-GEN-1 "overworld: none above Y -40 (blob origins only -64..-48)" "$hi/$hs" '^0/0$'
if [ "$d" != x ] && [ $(( d + ${s/x/0} )) -le 250 ]; then pass G-GEN-1 "overworld: rare (rarity 1/10, size 8): $((d + s)) blocks in 64 chunks (<= 250)"
else fail G-GEN-1 "overworld: rare (rarity 1/10)" "$d + $s blocks in 64 chunks"; fi
q "execute in minecraft:overworld run forceload remove 1000 2000 1127 2127"
# Nether: 12 x 12 chunks. Rarity 1/30 -> about 5 blobs of size 32 (P(none) ~ 0.8 %).
gen minecraft:the_nether 1000 2000 12 12 || echo "  nether chunks did not load"
n=$(scan minecraft:the_nether 1000 2000 12 12 0 24 nether_solarium_ore); nhit=$(cat "$OUT/.hit")
nh=$(scan minecraft:the_nether 1000 2000 12 12 30 120 nether_solarium_ore)
echo "  nether 144 chunks: Y 0..24 $n (in $nhit chunks); Y 30..120 $nh"
# Rarity 1/30: about 5 blobs in 144 chunks; a 32-block blob may cross into a neighbour chunk (up to 4).
if [ "${nhit:-99}" -ge 1 ] && [ "${nhit:-99}" -le 30 ]; then pass G-GEN-2 "nether: ore in $nhit of 144 chunks (rarity 1/30: about 5 blobs, <= 30 chunks)"
else fail G-GEN-2 "nether: rarity 1/30" "ore in ${nhit:-?} of 144 chunks"; fi
check G-GEN-2 "nether: nether_solarium_ore blobs in Y 4..16 (got $n blocks in 144 chunks)" "$n" '^[1-9]'
check G-GEN-2 "nether: none above Y 30" "$nh" '^0$'
q "execute in minecraft:the_nether run forceload remove 1000 2000 1191 2191"
# End: the main island, 6 x 6 chunks around (0, 0). 3 tries per chunk in end stone, Y 0..70.
gen minecraft:the_end -48 -48 6 6 || echo "  end chunks did not load"
en=$(scan minecraft:the_end -48 -48 6 6 0 70 end_solarium_ore); ehit=$(cat "$OUT/.hit")
eh=$(scan minecraft:the_end -48 -48 6 6 78 120 end_solarium_ore)
echo "  end 36 chunks: Y 0..70 $en (in $ehit chunks); Y 78..120 $eh"
check G-GEN-3 "end: end_solarium_ore in the main island's end stone (got $en blocks in 36 chunks)" "$en" '^[1-9]'
check G-GEN-3 "end: none above Y 78" "$eh" '^0$'
q "execute in minecraft:the_end run forceload remove -48 -48 47 47"
summary
