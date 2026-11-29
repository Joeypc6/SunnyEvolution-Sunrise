---
navigation:
  title: Shields
  parent: modules/index.md
  position: 6
  icon: sunnyevolution:corona_shield_control_module
categories:
- modules
item_ids:
- sunnyevolution:corona_shield_control_module
- sunnyevolution:radiant_shield_control_module
- sunnyevolution:eclipse_shield_control_module
- sunnyevolution:corona_shield_capacity_module
- sunnyevolution:radiant_shield_capacity_module
- sunnyevolution:eclipse_shield_capacity_module
- sunnyevolution:corona_large_shield_capacity_module
- sunnyevolution:radiant_large_shield_capacity_module
- sunnyevolution:eclipse_large_shield_capacity_module
- sunnyevolution:corona_shield_recovery_module
- sunnyevolution:radiant_shield_recovery_module
- sunnyevolution:eclipse_shield_recovery_module
---

# Shields

A bubble of protection in your tier's colour. It soaks damage before your armour does.

## Parts

* The <ItemLink id="sunnyevolution:corona_shield_control_module" /> switches the shield on and sets how long
  it waits before recharging after a hit: 20, 10 or 5 seconds. Only one may be worn.
* <ItemLink id="sunnyevolution:corona_shield_capacity_module" /> adds points and slow recharge
  (25, 50 or 100 points).
* <ItemLink id="sunnyevolution:corona_large_shield_capacity_module" /> adds many points, with no recharge
  (125, 250 or 500).
* <ItemLink id="sunnyevolution:corona_shield_recovery_module" /> recharges faster.

## How it works

A hit is cancelled if the shield has enough points, and the points are spent. A bigger hit empties the shield and the
rest goes through. Fire, lava and cactus drain it slowly instead. It never stops drowning, starvation or the
void.

Keeping the shield up costs a little energy, and recharging costs more. Without energy the shield drains away over a
minute.

Items that ignore armour take three times the shield points.
