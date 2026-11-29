---
navigation:
  title: Eclipse Warden
  parent: eclipse/index.md
  position: 5
  icon: sunnyevolution:eclipse_core
categories:
- eclipse
---

# Eclipse Warden

A winged boss with 1,000 health and a 16,000-point shield that refills in ten seconds while any crystal lives.

The Warden above the [eclipse crystal](eclipse-crystal.md), to scale:

<GameScene zoom="2">
  <Block id="minecraft:air" x="-8" y="-2" z="-9" />
  <Block id="minecraft:air" x="8" y="-2" z="9" />
  <Block id="minecraft:air" x="-8" y="14" z="9" />
  <Block id="minecraft:air" x="8" y="14" z="-9" />
  <Block id="sunnyevolution:eclipse_crystal_part" x="0" y="-2" z="0" />
  <Block id="sunnyevolution:eclipse_crystal_part" x="0" y="-1" z="0" />
  <Block id="sunnyevolution:eclipse_crystal" x="0" y="0" z="0" entity="sunnyevolution:eclipse_crystal" nbt='{guide:1,warden:1,dx:0.5,dy:6,dz:-0.5}' />
  <Block id="sunnyevolution:eclipse_crystal_part" x="0" y="1" z="0" />
  <Block id="sunnyevolution:eclipse_crystal_part" x="0" y="2" z="0" />
  <IsometricCamera yaw="225" pitch="25" />
</GameScene>

## Phase one: the crystals

Destroy all 14 [warden crystals](warden-crystals.md). Until then the Warden cannot be hurt.

## Phase two: the Warden

* Hit its **head**. Other parts take a fraction of the damage.
* A hit cooldown applies: hit steadily, and a harder hit after a weaker one still counts.
* While it uses an immune attack, shown as "immune" on the bar, damage does nothing. Back off and wait.
* It flies through blocks, so building walls will not stop it.

Its attacks ignore armour, shields and the Resistance effect, so a [shield module](../modules/shields.md) is no
use against them. See [Warden attacks](warden-attacks.md). Use [undying modules](../modules/undying.md) and keep your
distance from its wings.

## Reward

It drops a [drake heart](../materials/dragon-drops.md) and a dust shower, and the [crystal](eclipse-crystal.md)
becomes mineable.

On peaceful difficulty it never attacks.
