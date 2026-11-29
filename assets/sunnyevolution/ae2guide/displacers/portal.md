---
navigation:
  title: Displacer portal
  parent: displacers/index.md
  position: 4
  icon: sunnyevolution:portal_receptacle
categories:
- displacers
item_ids:
- sunnyevolution:portal_receptacle
---

# Displacer portal

A doorway to a displacer's destination.

An open portal, with its receptacle in the bottom of the frame:

<GameScene zoom="4">
  <Block id="sunnyevolution:charged_obsidian" x="-1" y="0" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="-1" y="1" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="-1" y="2" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="-1" y="3" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="-1" y="4" z="0" />
  <Block id="sunnyevolution:portal_receptacle[active=true,camo=false]" x="0" y="0" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="0" y="4" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="1" y="0" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="1" y="4" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="2" y="0" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="2" y="1" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="2" y="2" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="2" y="3" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="2" y="4" z="0" />
  <Block id="sunnyevolution:displacer_portal[normal=z]" x="0" y="1" z="0" entity="sunnyevolution:displacer_portal" nbt='{guide:1,edges:"west,down"}' />
  <Block id="sunnyevolution:displacer_portal[normal=z]" x="0" y="2" z="0" entity="sunnyevolution:displacer_portal" nbt='{guide:1,edges:"west"}' />
  <Block id="sunnyevolution:displacer_portal[normal=z]" x="0" y="3" z="0" entity="sunnyevolution:displacer_portal" nbt='{guide:1,edges:"west,up"}' />
  <Block id="sunnyevolution:displacer_portal[normal=z]" x="1" y="1" z="0" entity="sunnyevolution:displacer_portal" nbt='{guide:1,edges:"east,down"}' />
  <Block id="sunnyevolution:displacer_portal[normal=z]" x="1" y="2" z="0" entity="sunnyevolution:displacer_portal" nbt='{guide:1,edges:"east"}' />
  <Block id="sunnyevolution:displacer_portal[normal=z]" x="1" y="3" z="0" entity="sunnyevolution:displacer_portal" nbt='{guide:1,edges:"east,up"}' />
  <IsometricCamera yaw="200" pitch="20" />
</GameScene>

A portal can also lie flat:

<GameScene zoom="4">
  <Block id="sunnyevolution:charged_obsidian" x="-1" y="0" z="-1" />
  <Block id="sunnyevolution:charged_obsidian" x="-1" y="0" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="-1" y="0" z="1" />
  <Block id="sunnyevolution:charged_obsidian" x="-1" y="0" z="2" />
  <Block id="sunnyevolution:portal_receptacle[active=true,camo=false]" x="0" y="0" z="-1" />
  <Block id="sunnyevolution:charged_obsidian" x="0" y="0" z="2" />
  <Block id="sunnyevolution:charged_obsidian" x="1" y="0" z="-1" />
  <Block id="sunnyevolution:charged_obsidian" x="1" y="0" z="2" />
  <Block id="sunnyevolution:charged_obsidian" x="2" y="0" z="-1" />
  <Block id="sunnyevolution:charged_obsidian" x="2" y="0" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="2" y="0" z="1" />
  <Block id="sunnyevolution:charged_obsidian" x="2" y="0" z="2" />
  <Block id="sunnyevolution:displacer_portal[normal=y]" x="0" y="0" z="0" entity="sunnyevolution:displacer_portal" nbt='{guide:1,edges:"west,north"}' />
  <Block id="sunnyevolution:displacer_portal[normal=y]" x="0" y="0" z="1" entity="sunnyevolution:displacer_portal" nbt='{guide:1,edges:"west,south"}' />
  <Block id="sunnyevolution:displacer_portal[normal=y]" x="1" y="0" z="0" entity="sunnyevolution:displacer_portal" nbt='{guide:1,edges:"east,north"}' />
  <Block id="sunnyevolution:displacer_portal[normal=y]" x="1" y="0" z="1" entity="sunnyevolution:displacer_portal" nbt='{guide:1,edges:"east,south"}' />
  <IsometricCamera yaw="225" pitch="40" />
</GameScene>

1. Build a flat frame of <ItemLink id="sunnyevolution:charged_obsidian" />, with one
   <ItemLink id="sunnyevolution:portal_receptacle" /> as part of it. The frame can be any shape and face any way,
   including flat on the ground. Every opening must be air, and sealed on all four sides.
2. Put a [displacer](displacer.md) of any kind in the receptacle by right-clicking it.
3. The portal fills in from the edges. Step in to go to the displacer's destination.

A redstone signal opens and closes the portal. The receptacle can be disguised as charged obsidian by
right-clicking it with a block of charged obsidian.

Portal travel costs no uses, fuel or health. Frames can span up to 256 blocks.

## Linked pairs

When two portals hold paired displacers, they are also a **wireless energy link** between [nodes](../energy/nodes.md),
across any distance and dimension.
