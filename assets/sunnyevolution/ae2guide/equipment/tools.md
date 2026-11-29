---
navigation:
  title: Tools and sword
  parent: equipment/index.md
  position: 2
  icon: sunnyevolution:corona_pickaxe
categories:
- equipment
item_ids:
- sunnyevolution:corona_pickaxe
- sunnyevolution:radiant_pickaxe
- sunnyevolution:eclipse_pickaxe
- sunnyevolution:corona_shovel
- sunnyevolution:radiant_shovel
- sunnyevolution:eclipse_shovel
- sunnyevolution:corona_axe
- sunnyevolution:radiant_axe
- sunnyevolution:eclipse_axe
- sunnyevolution:corona_hoe
- sunnyevolution:radiant_hoe
- sunnyevolution:eclipse_hoe
- sunnyevolution:corona_sword
- sunnyevolution:radiant_sword
- sunnyevolution:eclipse_sword
---

# Tools and sword

Pickaxe, shovel, axe, hoe and sword, in corona, radiant and eclipse.

<Row>
<ItemImage id="sunnyevolution:corona_pickaxe" scale="2" />
<ItemImage id="sunnyevolution:radiant_sword" scale="2" />
<ItemImage id="sunnyevolution:eclipse_axe" scale="2" />
</Row>

Fuse them from the vanilla tool of the same type; its enchantments carry over.

## Mining

* Each block broken costs 256 E. Below that the tool mines at hand speed.
* Speed rises with [speed modules](../modules/tool-modules.md).
* An **area module** mines a square of blocks at once (one block deep). The configuration screen sets the size.
  *AoE safe mode* refuses to mine at all if the area contains a chest or machine.
* The hoe tills a square of ground and fills gaps with dirt from your inventory.
* The axe has tree and forest modes from a tree harvest module.

## Fighting

Only the sword and staff spend energy per hit (1,024 E per point of damage). Damage modules add to it, but only
while the item holds enough energy. With an area module a full-strength swing also hits mobs around the target.

A server can make some blocks need a radiant or eclipse tool by filling the mod's `needs_*_tool` block tags.

<RecipeFor id="sunnyevolution:corona_pickaxe" />
