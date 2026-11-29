---
navigation:
  title: Vault stabilizers
  parent: energy/index.md
  position: 2
  icon: sunnyevolution:vault_stabilizer
categories:
- energy
item_ids:
- sunnyevolution:vault_stabilizer
---

# Vault stabilizers

Four <ItemLink id="sunnyevolution:vault_stabilizer" /> blocks hold the vault's field steady. Put them in one
flat plane through the vault, one on each side in a "+" shape, each **1 to 15 blocks** away in a straight line.

* Sizes 1 to 4 use four single stabilizers.
* Sizes 5 to 8 use four **large stabilizers**: nine stabilizers placed in a flat 3x3 square, facing the vault.
  The square forms into one large stabilizer when you place the last block.
* Right-click a stabilizer to open the vault's screen.

Sizes 1 to 4: a beam runs from each single stabilizer into the vault's sphere (size 2 shown).

<GameScene zoom="3">
  <Block id="sunnyevolution:energy_vault[active=true]" x="0" y="0" z="0" entity="sunnyevolution:energy_vault" nbt='{scene:1,tier:2,active:1,fill:300,offsets:[3,0,0,-3,0,0,0,0,3,0,0,-3]}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="3" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="-3" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="3" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="-3" />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

Sizes 5 to 8: each large stabilizer is a turning ring, its flat face toward the vault, with a wide beam (size 5
shown).

<GameScene zoom="2">
  <Block id="sunnyevolution:energy_vault[active=true]" x="0" y="0" z="0" entity="sunnyevolution:energy_vault" nbt='{scene:1,tier:5,active:1,fill:300,offsets:[7,0,0,-7,0,0,0,0,7,0,0,-7]}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=x,large=true]" x="7" y="0" z="0" entity="sunnyevolution:vault_stabilizer" nbt='{guide:1,active:1}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=x,large=true]" x="-7" y="0" z="0" entity="sunnyevolution:vault_stabilizer" nbt='{guide:1,active:1}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=z,large=true]" x="0" y="0" z="7" entity="sunnyevolution:vault_stabilizer" nbt='{guide:1,active:1}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=z,large=true]" x="0" y="0" z="-7" entity="sunnyevolution:vault_stabilizer" nbt='{guide:1,active:1}' />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

Breaking a stabilizer switches the vault off. The stored energy stays.

<RecipeFor id="sunnyevolution:vault_stabilizer" />
