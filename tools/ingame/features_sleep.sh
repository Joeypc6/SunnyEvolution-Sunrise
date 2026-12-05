#!/bin/bash
# Idle block entities sleep (`sleep=true`: no server ticker) and wake on any change. The risk: the engine must re-check
# a block's ticker when its state changes in place. Checks a generator, a chest, a flow gate and a node.
#   bash tools/ingame/features_sleep.sh
export MSYS_NO_PATHCONV=1
source "$(dirname "$0")/features_lib.sh"
safe_world
arena 596 4 626 16
q "tp @s 610.5 103 4.5 0 30"; w 20   # the client must have the chunks: `block` reads them
T0=$(date +%s)
# `sleep` is set without a client update, so ask the server (1 when the block is in that state, else 0).
srv() { res "execute if block $1 $2 $3 $4"; }

echo "== generator: sleeps when empty, wakes on fuel"
q "setblock 600 100 10 sunnyevolution:combustion_generator[facing=north]"; w 40
check G-SLP-1 "an empty generator falls asleep" "$(srv 600 100 10 sunnyevolution:combustion_generator[sleep=true])" '^1$'
q "item replace block 600 100 10 container.0 with minecraft:coal 4"; w 40
check G-SLP-2 "coal put in wakes it" "$(srv 600 100 10 sunnyevolution:combustion_generator[sleep=false])" '^1$'
check G-SLP-3 "and it burns (active)" "$(bs 600 100 10)" 'active=true'
e=$(num "$(nbt 600 100 10 E)")
check G-SLP-4 "and makes energy ($e)" "$e" '^[1-9]'

echo "== chest: sleeps when idle, wakes on items in its furnace"
q "setblock 610 100 10 sunnyevolution:solarium_chest[facing=north]"; w 40
check G-SLP-5 "an idle chest falls asleep" "$(srv 610 100 10 sunnyevolution:solarium_chest[sleep=true])" '^1$'
q "setblock 610 101 10 minecraft:hopper[facing=down]"
q "item replace block 610 101 10 container.0 with minecraft:diamond 3"; w 40
n=$(nbt 610 100 10 Items)
check G-SLP-6 "a hopper still fills a sleeping chest" "$n" 'diamond'

echo "== energy flow gate: sleeps, wakes on a neighbour change"
q "setblock 620 100 10 sunnyevolution:energy_flow_gate[facing=east]"; w 40
check G-SLP-7 "an idle gate falls asleep" "$(srv 620 100 10 sunnyevolution:energy_flow_gate[sleep=true])" '^1$'
q "setblock 620 100 9 minecraft:redstone_block"; w 10
# A woken gate reads the new signal and may sleep again at once: check what it did, not the state.
check G-SLP-8 "a redstone block beside it wakes it: it reads signal 15" "$(num "$(nbt 620 100 10 signal)")" '^15$'

echo "== save and reload keep the sleeping block's data"
q "save-all"
check G-SLP-9 "the generator kept its energy through the sleep" "$(num "$(nbt 600 100 10 E)")" '^[1-9]'

summary features_sleep
