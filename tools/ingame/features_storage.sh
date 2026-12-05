#!/bin/bash
# Solarium chest, steady spawner, enchant extractor and placed item in the running sunnymain test game (spec 11;
# tests.md T-MAT-9; STATUS.md "Steady spawner, solarium chest, enchant extractor, placed item" in-game checks).
# Built at x = 500..550.
#   bash tools/ingame/features_storage.sh
# Ids: T-MAT-9 from tests.md; the rest G-CHEST-*, G-SPN-*, G-EXT-*, G-PLC-* (no tests.md id).
# Not scripted: the chest's furnace, energy slot and crafting grid are screen-only custom slots (no hopper reaches
# them) and the 478 x 268 layout needs pixel clicks per slot; only the storage (hoppers), energy (a source) and the
# screen opening are checked. The spawner's Solarium "player within 24" and the Eclipse fling are not checked.
cd "$(dirname "$0")"
. ./features_lib.sh

safe_world
arena 496 0 552 22 6
q "clear @s"
hand() { q "clear @s"; q "give @s $1"; ctl select 1 > /dev/null; w 2; }
near() { q "tp @s $1.5 100 $(($2 - 3)).5 0 25"; w 4; }

echo "== solarium chest"
CH="500 100 10"
q "setblock $CH sunnyevolution:solarium_chest"
q "setblock 500 101 10 minecraft:hopper[facing=down]"
ctl container 500 101 10 diamond 5 > /dev/null
w 70
check G-CHEST-1 "a hopper above empties its 5 diamonds into the chest" "$(nbt 500 101 10 Items)" '^\[\]$|^$'
check G-CHEST-1 "the chest's storage holds them" "$(nbt $CH Items)" 'minecraft:diamond'
q "item replace block 500 101 10 container.0 with minecraft:shulker_box"
w 40
check G-CHEST-2 "a blocked name (shulker_box) stays in the hopper" "$(nbt 500 101 10 Items)" 'shulker_box'
checkn G-CHEST-2 "and never reaches the storage" "$(nbt $CH Items)" 'shulker_box'
q "setblock 500 101 10 minecraft:air"
q "setblock 500 99 10 minecraft:hopper[facing=east]"
q "setblock 501 99 10 minecraft:chest"
w 70
check G-CHEST-3 "a hopper below pulls the diamonds out of the storage" "$(nbt 501 99 10 Items)" 'minecraft:diamond'
q "setblock 499 100 10 sunnyevolution:creative_energy_source"
w 10
e=$(num "$(nbt $CH E)")
if fgt "$e" 0; then pass G-CHEST-4 "energy from a side reaches the store (E $e)"; else fail G-CHEST-4 "energy from a side reaches the store" "E $e"; fi
q "setblock 499 100 10 minecraft:air"
near 500 10
ctl select 9 > /dev/null
ctl interact 500 100 10 north > /dev/null; w 6
check G-CHEST-5 "the chest screen opens" "$(screen)" '.'
shotcheck G-CHEST-5 "chest screen 478 x 268 (storage, furnace panel, crafting)" storage-chest-screen 1
ctl close > /dev/null; w 2
shotcheck G-CHEST-6 "chest look (model, violet colour, lid)" storage-chest 1

echo "== steady spawner"
SP="510 100 10"
q "setblock $SP sunnyevolution:steady_spawner"
w 3
check G-SPN-1 "a new spawner is Solarium tier (0) with no soul" "$(num "$(nbt $SP tier)")" '^0$'
near 510 10
hand 'sunnyevolution:bottled_soul[minecraft:custom_data={entity:"minecraft:cow"}]'
ctl interact 510 100 10 north > /dev/null; w 4
check G-SPN-2 "a cow soul used on it: the spawner holds a cow" "$(nbt $SP soul)" 'cow'
hand sunnyevolution:radiant_core
ctl interact 510 100 10 north > /dev/null; w 4
check G-SPN-3 "a radiant core used on it: tier Radiant (2)" "$(num "$(nbt $SP tier)")" '^2$'
shotcheck G-SPN-4 "spawner look (cage, cow inside, radiant core on top, smoke and flames)" storage-spawner 1
# Radiant: no player rule, ignores spawn rules; the first cycle waits 100 ticks, up to 8 mobs.
q "tp @s 530.5 100 20.5"
w 150
n=$(res "execute if entity @e[type=minecraft:cow,x=505,y=98,z=5,dx=10,dy=5,dz=10]")
# Up to two Radiant cycles (8 each, delay 50..200) fit in the wait, and the spawner may already have run a Solarium
# cycle before the core went in.
check G-SPN-5 "after the 100-tick start delay 1..24 cows spawned (got $n)" "$n" '^([1-9]|1[0-9]|2[0-4])$'
check G-SPN-6 "the spawner is active" "$(nbt $SP active)" '^(1b|true|1)$'
q "setblock 511 100 10 minecraft:redstone_block"
q "kill @e[type=minecraft:cow,x=496,y=95,z=0,dx=56,dy=15,dz=22]"
w 230
n=$(res "execute if entity @e[type=minecraft:cow,x=505,y=98,z=5,dx=10,dy=5,dz=10]")
check G-SPN-7 "a redstone signal stops it: no cows in 230 ticks (got $n)" "${n:-0}" '^0$'
q "setblock 511 100 10 minecraft:air"
q "kill @e[type=minecraft:cow,x=496,y=95,z=0,dx=56,dy=15,dz=22]"
q "setblock $SP minecraft:air"

echo "== crafting core on a vanilla spawner (T-MAT-9)"
VS="520 100 10"
q 'setblock 520 100 10 minecraft:spawner{SpawnData:{entity:{id:"minecraft:zombie"}}}'
near 520 10
hand sunnyevolution:corona_core
q "kill @e[type=item,x=516,y=98,z=6,dx=8,dy=6,dz=8]"
ctl interact 520 100 10 north > /dev/null; w 6
check T-MAT-9 "the vanilla spawner is removed" "$(bs $VS)" 'air'
check T-MAT-9 "a steady_spawner item drops" "$(ctl entities 8 item)" 'steady_spawner'
q "tp @s 520.5 100 10.5"; w 15   # walk onto the drop: the inventory lists the stack's components
inv=$(ctl inventory)
check T-MAT-9 "picked up, the steady spawner item holds a zombie soul" "$(echo "$inv" | grep -o 'steady_spawner.\{0,400\}')" 'zombie'
check T-MAT-9 "of the Corona tier (1)" "$(echo "$inv" | grep -o 'steady_spawner.\{0,400\}')" 'tier[^0-9]{0,4}1'
q "kill @e[type=item,x=516,y=98,z=6,dx=8,dy=6,dz=8]"

echo "== enchant extractor"
EX="530 100 10"
q "setblock $EX sunnyevolution:enchant_extractor"
q "setblock 530 101 10 minecraft:hopper[facing=down]"
ok=$(c "item replace block 530 101 10 container.0 with minecraft:diamond_sword[minecraft:enchantments={sharpness:3}]")
echo "$ok" | grep -q '"success": *true' || q 'item replace block 530 101 10 container.0 with minecraft:diamond_sword[minecraft:enchantments={levels:{sharpness:3}}]'
q "item replace block 530 101 10 container.1 with minecraft:book 2"
q "item replace block 530 101 10 container.2 with minecraft:stick"
w 50
items=$(nbt $EX Items)
check G-EXT-1 "the hopper puts the enchanted sword in the item slot" "$items" 'diamond_sword'
check G-EXT-1 "and the books in the book slot" "$items" 'minecraft:book'
check G-EXT-2 "a stick (no enchantment) is refused" "$(nbt 530 101 10 Items)" 'stick'
q "setblock 530 101 10 minecraft:air"
near 530 10
ctl select 9 > /dev/null
ctl interact 530 100 10 north > /dev/null; w 6
check G-EXT-3 "the extractor screen opens" "$(screen)" '.'
shotcheck G-EXT-3 "extractor screen (slots, enchantment list with Sharpness III)" storage-extractor-screen 1
id=$(ctl ui | python -c "import sys,json
d=json.load(sys.stdin)
w=[x for x in d.get('widgets',[]) if 'harpness' in str(x.get('label',''))]
print(w[0]['id'] if w else '')" | tr -d '\r')
if [ -n "$id" ]; then
  ctl click "$id" > /dev/null; w 6
  items=$(nbt $EX Items)
  check G-EXT-4 "clicking Sharpness III makes an enchanted book in the result slot (creative: free)" "$items" 'enchanted_book'
  sword=$(echo "$items" | python -c "import sys,re; t=sys.stdin.read(); m=re.search(r'diamond_sword(.*?)(Slot|$)',t,re.S); print(m.group(1) if m else 'no sword')")
  checkn G-EXT-4 "and takes the enchantment off the sword" "$sword" 'sharpness|no sword'
else
  # Our screen draws its list itself, so `ui` (engine widgets) can't list the buttons; the screenshot shows the list.
  echo "SKIP G-EXT-4 the enchantment list is drawn by the screen, not engine widgets (see storage-extractor-screen.png)"
fi
ctl close > /dev/null; w 2

echo "== placed item (key P)"
# Floor: look at the top of the stone floor. Wall: the west face of a stone block. Ceiling: the bottom of a block.
q "setblock 543 100 10 minecraft:stone"
q "setblock 546 102 10 minecraft:stone"
placep() { ctl key p down > /dev/null; w 3; ctl key p up > /dev/null; w 5; }
q "gamemode survival"   # creative keeps the held stack, so G-PLC-2 needs survival
q "tp @s 540.5 100 7.5 0 40"; w 4
hand "minecraft:diamond 3"
ctl look-at 540.5 100.0 10.5 > /dev/null; w 2; placep
check G-PLC-1 "P on the floor: a placed item above it" "$(bs 540 100 10)" 'placed_item'
check G-PLC-1 "holding the whole stack of 3 diamonds" "$(nbt 540 100 10 stacks)" 'diamond'
hand "minecraft:gold_ingot 2"
ctl look-at 540.5 100.02 10.5 > /dev/null; w 2; placep
check G-PLC-2 "P on a placed item: the stack is added there (2 stacks)" "$(nbt 540 100 10 stacks)" 'gold_ingot'
check G-PLC-2 "the whole stack left the hand" "$(count_item gold_ingot)" '^0$'
q "gamemode creative"
hand "minecraft:iron_pickaxe"
q "tp @s 541.5 100 12.5 -90 0"; w 4
ctl look-at 543.0 100.5 10.5 > /dev/null; w 2; placep
check G-PLC-3 "P on a wall: a placed item on the west face" "$(bs 542 100 10)" 'placed_item'
check G-PLC-3 "a single tool starts in tool mode" "$(nbt 542 100 10 tool)" '^(1b|true|1)$'
hand "minecraft:apple"
q "tp @s 546.5 100 8.5 0 -20"; w 4
ctl look-at 546.5 102.0 10.5 > /dev/null; w 2; placep
check G-PLC-4 "P on a ceiling: a placed item under the block" "$(bs 546 101 10)" 'placed_item'
q "gamemode spectator"; q "tp @s 543.5 103 6.5 0 35"; w 8
shotcheck G-PLC-5 "placed items on floor (2 stacks), wall (tool mode) and ceiling" storage-placed 2
q "gamemode creative"
q "tp @s 540.5 100 8.5 0 50"; w 4
ctl select 9 > /dev/null
q "clear @s"
ctl look-at 540.5 100.02 10.5 > /dev/null; w 2; right_click; w 4
check G-PLC-6 "right-click on a stack takes it back" "$(( $(count_item diamond) + $(count_item gold_ingot) ))" '^[1-9]'
summary
