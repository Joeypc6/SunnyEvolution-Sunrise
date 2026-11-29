---
navigation:
  title: Fusion crafting
  parent: fusion/index.md
  position: 1
  icon: sunnyevolution:fusion_core
categories:
- fusion
item_ids:
- sunnyevolution:fusion_core
---

# Fusion crafting

A <ItemLink id="sunnyevolution:fusion_core" /> holds one **catalyst** item. Pedestals called
[fusion injectors](fusion-injectors.md) stand around it, each holding one ingredient. Feed energy to the
injectors and the catalyst turns into the result.

This scene plays a craft on a loop: a diamond pickaxe becomes a corona pickaxe. The injectors charge, the ingredients
fly into the core, and the result appears.

<GameScene zoom="3">
  <Block id="sunnyevolution:fusion_core" x="0" y="0" z="0" entity="sunnyevolution:fusion_core" nbt='{guide:1,catalyst:"minecraft:diamond_pickaxe",result:"sunnyevolution:corona_pickaxe"}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=west]" x="3" y="0" z="-1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_core",core:[0,0,0]}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=west]" x="3" y="0" z="1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_ingot",core:[0,0,0]}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=east]" x="-3" y="0" z="-1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_ingot",core:[0,0,0]}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=east]" x="-3" y="0" z="1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_relay_node",core:[0,0,0]}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=north]" x="0" y="0" z="3" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_relay_node",core:[0,0,0]}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=south]" x="0" y="0" z="-3" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:corona_energy_cell",core:[0,0,0]}' />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

## Doing a craft

1. Put the catalyst in the core and one ingredient in each injector. **Every other injector must be empty.**
2. Supply energy to the injectors (cables, [IO nodes](../energy/io-nodes.md), [wireless nodes](../energy/wireless-nodes.md)).
3. Open the core and press **Craft**. The status line says why a craft cannot start.
4. The injectors charge, then the craft runs. The result appears in the core's output slot.

## Status messages

| Message | Meaning |
|---|---|
| no recipe | the items match nothing |
| injector too close | an injector is within 2 blocks of the core |
| tier too low | an injector is below the recipe's tier |
| output obstructed | the output slot is occupied |
| ready | press Craft |

## Good to know

* Injectors may be up to 16 blocks away along a line through the core, and up to one block off that line.
* They must face the core, with nothing solid between.
* Enchantments and installed modules of the catalyst **carry over** to the result, so you can upgrade a tool without
  losing its setup.
* Cancelling keeps injector charge for the next attempt.

Every fusion recipe shows up under its result item in this guide, and in JEI.
