---
navigation:
  title: Energy link module
  parent: modules/index.md
  position: 2
  icon: sunnyevolution:corona_energy_link_module
categories:
- modules
item_ids:
- sunnyevolution:corona_energy_link_module
- sunnyevolution:radiant_energy_link_module
- sunnyevolution:eclipse_energy_link_module
---

# Energy link module

Draws energy from an [energy vault](../energy/energy-vault.md) wirelessly.

1. **Sneak and use** the module on an active vault, one of its shell blocks, a stabilizer or a linked pylon.
2. Install it. It first charges up from the item's own energy, taking at least 30 seconds.
3. Once charged it pulls energy from the vault into the item.

| Tier | Charge-up | Upkeep (E/tick) | Transfer (E/tick) | Reach |
|---|---|---|---|---|
| Corona | 4 million | 512 | 2,048 | same dimension |
| Radiant | 16 million | 2,048 | 16,000 | any dimension |
| Eclipse | 64 million | 8,192 | 128,000 | any dimension |

Turning the vault off and on again gives it a new link code and **breaks every link**: relink the modules.
Takes 4x4 cells; one per item.
