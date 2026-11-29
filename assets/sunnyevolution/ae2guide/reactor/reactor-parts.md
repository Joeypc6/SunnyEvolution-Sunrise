---
navigation:
  title: Reactor structure
  parent: reactor/index.md
  position: 2
  icon: sunnyevolution:reactor_stabilizer
categories:
- reactor
item_ids:
- sunnyevolution:reactor_stabilizer
- sunnyevolution:reactor_field_injector
- sunnyevolution:reactor_stabilizer_frame
- sunnyevolution:reactor_inner_rotor
- sunnyevolution:reactor_outer_rotor
- sunnyevolution:reactor_rotor_assembly
- sunnyevolution:reactor_focus_ring
---

# Reactor structure

Four <ItemLink id="sunnyevolution:reactor_stabilizer" /> blocks form a "+" around the core in one plane. One or two
<ItemLink id="sunnyevolution:reactor_field_injector" /> blocks sit on the axis through the core, above and below.

<GameScene zoom="2">
  <Block id="sunnyevolution:stellar_reactor_core" x="0" y="0" z="0" entity="sunnyevolution:stellar_reactor_core" nbt='{guide:1,state:"running",temp:4500.5,fuel:3000.5,max_field:100.5,shown_field:70.5,comps:[5,0,0,0,4,-5,0,0,0,5,0,0,5,0,2,0,0,-5,0,3,0,5,0,1,0,0,-5,0,1,1]}' />
  <Block id="sunnyevolution:reactor_stabilizer[facing=west]" x="5" y="0" z="0" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_stabilizer[facing=east]" x="-5" y="0" z="0" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_stabilizer[facing=north]" x="0" y="0" z="5" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_stabilizer[facing=south]" x="0" y="0" z="-5" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_field_injector[facing=down]" x="0" y="5" z="0" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_field_injector[facing=up]" x="0" y="-5" z="0" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

* Every part must **face the core**.
* Each sits **4 to 7 blocks** from the core, in a straight line. Anything nearer is ignored.
* Stabilizers send energy out of their **back** face. Put a cable or pylon behind each.
* Field injectors take energy in through their back face. This feeds the containment field.
* The blast resistance of these parts is very high.

Each stabilizer and injector can give a comparator signal (temperature, field, saturation or fuel conversion, normal
or inverted). Pick it on the reactor screen after opening it from that part.

Their recipes use these parts:

<Row>
<ItemImage id="sunnyevolution:reactor_stabilizer_frame" scale="2" />
<ItemImage id="sunnyevolution:reactor_inner_rotor" scale="2" />
<ItemImage id="sunnyevolution:reactor_outer_rotor" scale="2" />
<ItemImage id="sunnyevolution:reactor_rotor_assembly" scale="2" />
<ItemImage id="sunnyevolution:reactor_focus_ring" scale="2" />
</Row>

<RecipeFor id="sunnyevolution:reactor_stabilizer" />
