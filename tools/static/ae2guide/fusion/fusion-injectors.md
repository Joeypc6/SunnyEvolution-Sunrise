---
navigation:
  title: Fusion injectors
  parent: fusion/index.md
  position: 2
  icon: sunnyevolution:corona_fusion_injector
categories:
- fusion
item_ids:
- sunnyevolution:solarium_fusion_injector
- sunnyevolution:corona_fusion_injector
- sunnyevolution:radiant_fusion_injector
- sunnyevolution:eclipse_fusion_injector
---

# Fusion injectors

Pedestals that hold one ingredient each and take energy for the craft.

All four tiers can work together: here two of each upgrade a solarium injector to a corona one. Each charges,
then sends its item into the core.

<GameScene zoom="3">
  <Block id="sunnyevolution:fusion_core" x="0" y="0" z="0" entity="sunnyevolution:fusion_core" nbt='{guide:1,catalyst:"sunnyevolution:solarium_fusion_injector",result:"sunnyevolution:corona_fusion_injector"}' />
  <Block id="sunnyevolution:solarium_fusion_injector[facing=west]" x="3" y="0" z="-1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:corona_core",core:[0,0,0]}' />
  <Block id="sunnyevolution:solarium_fusion_injector[facing=west]" x="3" y="0" z="1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"minecraft:diamond",core:[0,0,0]}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=north]" x="-1" y="0" z="3" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"minecraft:diamond",core:[0,0,0]}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=north]" x="1" y="0" z="3" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_core",core:[0,0,0]}' />
  <Block id="sunnyevolution:radiant_fusion_injector[facing=east]" x="-3" y="0" z="-1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"minecraft:diamond",core:[0,0,0]}' />
  <Block id="sunnyevolution:radiant_fusion_injector[facing=east]" x="-3" y="0" z="1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_core",core:[0,0,0]}' />
  <Block id="sunnyevolution:eclipse_fusion_injector[facing=south]" x="-1" y="0" z="-3" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"minecraft:diamond",core:[0,0,0]}' />
  <Block id="sunnyevolution:eclipse_fusion_injector[facing=south]" x="1" y="0" z="-3" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_block",core:[0,0,0]}' />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

| Tier | Charge time | Craft time |
|---|---|---|
| Solarium | 15 s | 15 s |
| Corona | 11 s | 11 s |
| Radiant | 7 s | 7 s |
| Eclipse | 3 s | 3 s |

A recipe also has a **minimum tier**: every injector that holds something must be at least that tier. Mixing tiers
is allowed, but the slowest loaded injector sets the craft time.

## Using one

* Right-click with an item to insert the whole stack, or with an empty hand to take it back.
* Sneak and right-click to toggle **single-item mode** (it accepts only one item).
* Hoppers and pipes can insert and extract.
* Place it so it points at the core.

<RecipeFor id="sunnyevolution:solarium_fusion_injector" />
