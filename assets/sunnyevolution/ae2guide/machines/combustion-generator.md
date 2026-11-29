---
navigation:
  title: Combustion generator
  parent: machines/index.md
  position: 1
  icon: sunnyevolution:combustion_generator
categories:
- machines
item_ids:
- sunnyevolution:combustion_generator
---

# Combustion generator

Burns any furnace fuel into energy. It has three fuel slots and a charge slot that tops up an item.

It pushes up to 32,000 E per tick into every neighbouring machine or cable, and holds 100,000 E.

## Modes

Click the mode button to trade speed for efficiency.

| Mode | Output (E/tick) | Efficiency |
|---|---|---|
| Eco Plus | 5 | 500 % |
| Eco | 20 | 150 % |
| Normal | 40 | 100 % |
| Performance | 80 | 80 % |
| Performance Plus | 300 | 50 % |

A piece of coal in Normal mode gives 16,000 E over 20 seconds.

When the internal buffer passes 75 % full, output tapers off, and it stops at full. A redstone button chooses
always on, on with signal, or on without signal.

<RecipeFor id="sunnyevolution:combustion_generator" />
