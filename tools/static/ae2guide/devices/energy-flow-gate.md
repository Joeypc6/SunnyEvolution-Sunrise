---
navigation:
  title: Energy flow gate
  parent: devices/index.md
  position: 2
  icon: sunnyevolution:energy_flow_gate
categories:
- devices
item_ids:
- sunnyevolution:energy_flow_gate
---

# Energy flow gate

Limits how much energy passes through, and lets redstone choose the limit.

* The **front** faces you when you place it. Energy goes from the back to the front. The other four faces do nothing.
* It stores nothing and never pushes or pulls by itself: a source must push into the back, or a user must pull from
  the front.
* Open it to set **Signal high** (limit at signal 15) and **Signal low** (limit at signal 0), then press **Apply**.
  In between the limit follows the signal. The default of 0 and 0 keeps it closed.
* The limit is a total per tick, in E/t.
* Turn it with the [node linker](../energy/node-linker.md).

<RecipeFor id="sunnyevolution:energy_flow_gate" />
