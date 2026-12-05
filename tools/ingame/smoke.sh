#!/bin/bash
# Smoke test in the running sunnymain test game (main base): every block placed in rows on a stone floor and screenshot
# from two sides (missing textures, broken models), every block with a screen right-clicked and screenshot, every
# item given and the inventory screenshot; then the log's new lines. Run after the world is ready.
#   bash tools/ingame/smoke.sh [out folder]
C=Z:/AE2Converter-build/ctl-sunnymain.sh
out=${1:-Z:/AE2Converter-build/tmp/sunnymain/smoke}
mkdir -p "$out"
W=$(cygpath -w "$out")
c() { bash $C command "$1" | grep -o '"chat":\[[^]]*\]' | head -c 200; echo; }
shot() { sleep "${2:-2}"; bash $C screenshot "$W\\$1.png" | tail -c 40; }

for x in "gamerule advance_time false" "time set day" "difficulty peaceful" "gamerule do_mob_spawning false" \
         "weather clear" "gamemode creative"; do c "$x"; done
c "fill -2 99 -2 30 99 12 minecraft:stone"
c "fill -2 100 -2 30 106 12 minecraft:air"

# Every block that has an item, in rows of 12 (x 0..22 step 2), z 0, 4, 8.
blocks=(solarium_ore deepslate_solarium_ore nether_solarium_ore end_solarium_ore solarium_block radiant_solarium_block
  charged_obsidian energy_vault vault_stabilizer vault_pylon solarium_relay_node corona_relay_node radiant_relay_node
  solarium_io_node corona_io_node radiant_io_node solarium_wireless_node corona_wireless_node radiant_wireless_node
  fusion_core solarium_fusion_injector corona_fusion_injector radiant_fusion_injector eclipse_fusion_injector
  combustion_generator mob_grinder creative_energy_source stellar_reactor_core reactor_stabilizer reactor_field_injector
  displacer_pedestal portal_receptacle displacement_inhibitor eclipse_crystal steady_spawner solarium_chest
  enchant_extractor entity_sensor advanced_entity_sensor energy_flow_gate fluid_flow_gate rain_sensor signal_dial
  sky_controller particle_emitter charging_station)
i=0
for b in "${blocks[@]}"; do
  x=$(( (i % 12) * 2 )); z=$(( (i / 12) * 4 ))
  c "setblock $x 100 $z sunnyevolution:$b"
  i=$((i + 1))
done
c "gamemode spectator"
c "tp @s 11 106 -6 0 35"; shot blocks-front 4
c "tp @s 11 106 20 180 35"; shot blocks-back 3
c "gamemode creative"

# Screens: right-click each block that opens one (stand 2 blocks south of it, looking at it).
for b in energy_vault fusion_core combustion_generator mob_grinder stellar_reactor_core solarium_chest enchant_extractor \
         entity_sensor advanced_entity_sensor energy_flow_gate fluid_flow_gate sky_controller particle_emitter \
         charging_station steady_spawner displacer_pedestal; do
  for k in "${!blocks[@]}"; do [ "${blocks[$k]}" = "$b" ] && i=$k; done
  x=$(( (i % 12) * 2 )); z=$(( (i / 12) * 4 ))
  if [[ $b == *entity_sensor ]]; then
    # 2-pixel-tall blocks: `interact ... up` aims at a full block's top and misses. Look at the plate and right-click.
    c "tp @s $x.5 100 $((z - 2)).5 0 38" > /dev/null
    sleep 1
    bash $C mouse right click > /dev/null; sleep 1
    bash $C state | grep -o '"screen":"[^"]*"' | head -1 | sed "s/^/$b: /"
  else
    c "tp @s $x 100 $((z - 2)) 0 30" > /dev/null
    sleep 1
    bash $C interact $x 100 $z up | grep -o '"screen":"[^"]*"' | head -1 | sed "s/^/$b: /"
  fi
  shot "screen-$b" 2
  bash $C close > /dev/null
done

# Items: every item into the inventory, a page at a time (36 slots). Survival: creative opens the creative tabs.
c "gamemode survival"
c "clear @s"
mapfile -t items < <(ls "Z:/AE2 Converter/sunny-evolution/mod/data/sunnyevolution/sunrise/item" | sed 's/\.json$//')
n=0; page=0
for it in "${items[@]}"; do
  c "give @s sunnyevolution:$it" > /dev/null
  n=$((n + 1))
  if [ $((n % 36)) -eq 0 ]; then
    bash $C open-inventory > /dev/null; shot "items-$page" 2; bash $C close > /dev/null; c "clear @s" > /dev/null
    page=$((page + 1))
  fi
done
bash $C open-inventory > /dev/null; shot "items-$page" 2; bash $C close > /dev/null
echo "items: $n"
c "gamemode creative" > /dev/null
