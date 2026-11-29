---
navigation:
  title: Steady spawner
  parent: souls/index.md
  position: 4
  icon: sunnyevolution:steady_spawner
categories:
- souls
item_ids:
- sunnyevolution:steady_spawner
---

# Steady spawner

A mob spawner you can fill with any soul and upgrade. It has no recipe.

## Getting one

Use a **crafting core** (solarium, corona, radiant or eclipse) on a vanilla spawner that has a mob. The spawner turns
into a steady spawner item of the core's tier, holding that mob. An empty vanilla spawner is refused.

## Using it

* **Right-click with a bottled soul** or **any spawn egg** to set its mob. The old soul comes back to you.
* **Right-click with a core of another tier** to change the tier. The old core pops out on top.
* A **redstone signal stops it**.
* Breaking it keeps the tier but **loses the soul**.

## Tiers

| Tier | Delay (seconds) | Mobs at once | Notes |
|---|---|---|---|
| Solarium | 10 to 40 | 4 | needs a player within 24 blocks; normal spawn rules |
| Corona | 5 to 20 | 6 | no player needed; mobs stay 30 seconds |
| Radiant | 2.5 to 10 | 8 | ignores light and ground rules |
| Eclipse | 1.25 to 5 | 12 | ignores spawn rules; mobs are flung outward |

It stops adding mobs when too many of the same kind are within 4 blocks. Delays can be changed in the config.
