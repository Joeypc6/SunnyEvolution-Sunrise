---
navigation:
  title: Stellar reactor
  parent: reactor/index.md
  position: 1
  icon: sunnyevolution:stellar_reactor_core
categories:
- reactor
item_ids:
- sunnyevolution:stellar_reactor_core
---

# Stellar reactor

The <ItemLink id="sunnyevolution:stellar_reactor_core" /> turns radiant solarium fuel into eclipse matter and gives
off huge amounts of energy while it does. A force field holds the heat in. **If the field fails while the
reactor is hot, it explodes.**

A running reactor: the star in its blue containment field, the field beams from the stabilizers and the field
injector, and the energy streaming out of the core into the stabilizers.

<GameScene zoom="2">
  <Block id="sunnyevolution:stellar_reactor_core" x="0" y="0" z="0" entity="sunnyevolution:stellar_reactor_core" nbt='{guide:1,state:"running",temp:7200.5,fuel:4000.5,max_field:100.5,shown_field:85.5,sat:20,max_sat:100,comps:[5,0,0,0,4,-5,0,0,0,5,0,0,5,0,2,0,0,-5,0,3,0,5,0,1,0]}' />
  <Block id="sunnyevolution:reactor_stabilizer[facing=west]" x="5" y="0" z="0" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_stabilizer[facing=east]" x="-5" y="0" z="0" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_stabilizer[facing=north]" x="0" y="0" z="5" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_stabilizer[facing=south]" x="0" y="0" z="-5" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_field_injector[facing=down]" x="0" y="5" z="0" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <IsometricCamera yaw="200" pitch="20" />
</GameScene>

## States

| State | Meaning |
|---|---|
| Invalid | the [structure](reactor-parts.md) is wrong |
| Cold | off, safe to add or remove [fuel](reactor-fuel.md) |
| Warming up | charging the field and heating up |
| Running | making power |
| Stopping | shutting down |
| Cooling | off but still hot |
| Beyond hope | meltdown, see [Meltdown](reactor-meltdown.md) |

## Using it

1. Build the [structure](reactor-parts.md) and add [fuel](reactor-fuel.md) while cold.
2. Press **Charge**. Feed energy into the field injectors until the field and saturation are at least half full and the
   temperature reaches 2,000.
3. Press **Activate**. Take energy out through the stabilizers.
4. Read [Safe running](reactor-safety.md).
5. Press **Shut down** when finished and wait for it to cool.

The *fail-safe* toggle shuts the reactor down by itself when it is running below 2,500 degrees with almost full
saturation.

<RecipeFor id="sunnyevolution:stellar_reactor_core" />
