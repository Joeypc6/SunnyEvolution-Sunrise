---
navigation:
  title: Energy vault
  parent: energy/index.md
  position: 1
  icon: sunnyevolution:energy_vault
categories:
- energy
item_ids:
- sunnyevolution:energy_vault
---

# Energy vault

A giant battery. One <ItemLink id="sunnyevolution:energy_vault" /> controller sits in the middle of a shell of
solarium and redstone blocks. You never connect cables to the vault itself: power goes in and out through
[pylons](vault-pylons.md).

A formed size 4 vault with its four stabilizers and a pylon (input mode) above it:

<GameScene zoom="2">
  <Block id="sunnyevolution:energy_vault[active=true]" x="0" y="0" z="0" entity="sunnyevolution:energy_vault" nbt='{scene:1,tier:4,active:1,fill:400,offsets:[5,0,0,-5,0,0,0,0,5,0,0,-5]}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="5" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="-5" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="5" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="-5" />
  <Block id="sunnyevolution:vault_pylon[facing=down,mode=input]" x="0" y="5" z="0" entity="sunnyevolution:vault_pylon" nbt='{guide:1,glass:"down"}' />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

The core turns pink when empty and red when full. The shell's colours can be changed on the screen; the
**legacy look** swaps the shell for a plain cyan one:

<GameScene zoom="3">
  <Block id="sunnyevolution:energy_vault[active=true]" x="0" y="0" z="0" entity="sunnyevolution:energy_vault" nbt='{scene:1,tier:2,active:1,fill:1000,legacy:1,offsets:[3,0,0,-3,0,0,0,0,3,0,0,-3]}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="3" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="-3" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="3" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="-3" />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

## Sizes

The vault has eight sizes. Pick one on the controller's screen with the tier buttons.

| Size | Footprint | Capacity (E) |
|---|---|---|
| 1 | 1x1x1 | 45.5 million |
| 2 | 3x3x3 | 273 million |
| 3 | 3x3x3 | 1.64 billion |
| 4 | 5x5x5 | 9.88 billion |
| 5 | 7x7x7 | 59.3 billion |
| 6 | 9x9x9 | 356 billion |
| 7 | 11x11x11 | 2.14 trillion |
| 8 | 13x13x13 | unlimited |

Sizes 5 to 8 need *large* stabilizers. See [Stabilizers](vault-stabilizers.md).

## Building it

1. Place the controller and open it. Choose a size.
2. Turn on the **build guide** to see ghost blocks where the shell is missing.
3. Fill the shell. Press **Assemble** to let the vault place blocks from your inventory (20 per second, nearest
   first), or place them yourself.
4. Add the [four stabilizers](vault-stabilizers.md).
5. Press **Activate**. The shell is replaced by the vault's glowing sphere.

The shell uses blocks of solarium, redstone and radiant solarium, depending on the size. The screen tells you
what is wrong ("structure invalid", "stabilizers invalid").

## Warning

> **Drain the vault before you move it.** Mining the controller drops a plain item: stored energy and settings
> are lost.

Deactivating the vault (or breaking any part of it) keeps the stored energy inside the controller.
