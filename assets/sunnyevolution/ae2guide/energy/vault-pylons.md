---
navigation:
  title: Vault pylons
  parent: energy/index.md
  position: 3
  icon: sunnyevolution:vault_pylon
categories:
- energy
item_ids:
- sunnyevolution:vault_pylon
---

# Vault pylons

A <ItemLink id="sunnyevolution:vault_pylon" /> moves energy into or out of an active vault. It works with any
mod's cables and machines.

1. Place the pylon with a **glass block** touching it. The glass turns into part of the pylon and tints its beam.
2. The pylon looks for an active vault in the direction of the glass, in front of the glass, within about 18 blocks.
3. Right-click the pylon to check the link and see a beam to the vault. Sneak and right-click to switch to
   another vault if several are in range.

A linked pylon shows a glowing sphere where its glass was, here undyed glass (input, left) and red glass
(output, right):

<GameScene zoom="4">
  <Block id="sunnyevolution:vault_pylon[facing=up,mode=input]" x="0" y="0" z="0" entity="sunnyevolution:vault_pylon" nbt='{guide:1,glass:"up"}' />
  <Block id="sunnyevolution:vault_pylon[facing=up,mode=output]" x="2" y="0" z="0" entity="sunnyevolution:vault_pylon" nbt='{guide:1,glass:"up",beam:11546150}' />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

Two pylons on a formed size 1 vault:

<GameScene zoom="3">
  <Block id="sunnyevolution:energy_vault[active=true]" x="0" y="0" z="0" entity="sunnyevolution:energy_vault" nbt='{scene:1,tier:1,active:1,fill:500,offsets:[2,0,0,-2,0,0,0,0,2,0,0,-2]}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="2" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="-2" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="2" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="-2" />
  <Block id="sunnyevolution:vault_pylon[facing=down,mode=input]" x="0" y="3" z="0" entity="sunnyevolution:vault_pylon" nbt='{guide:1,glass:"down"}' />
  <Block id="sunnyevolution:vault_pylon[facing=west,mode=output]" x="3" y="1" z="0" entity="sunnyevolution:vault_pylon" nbt='{guide:1,glass:"west",beam:11546150}' />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

## Input and output

Right-click the **glass** to switch between modes.

* **Output** (default): pushes energy into every neighbouring machine, with no rate limit.
* **Input**: accepts energy from any side straight into the vault, with no rate limit.

A comparator next to a pylon reads how full the vault is, from 0 to 15.
