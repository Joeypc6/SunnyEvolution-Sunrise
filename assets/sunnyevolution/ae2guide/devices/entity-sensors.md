---
navigation:
  title: Entity sensors
  parent: devices/index.md
  position: 1
  icon: sunnyevolution:entity_sensor
categories:
- devices
item_ids:
- sunnyevolution:entity_sensor
- sunnyevolution:advanced_entity_sensor
---

# Entity sensors

A flat plate that counts nearby creatures and gives a redstone signal. It uses energy for each scan.

| | Entity sensor | Advanced entity sensor |
|---|---|---|
| Range | 1 to 16 blocks | 1 to 64 blocks |
| Scan every | 30 to 1200 ticks | 5 to 1200 ticks |
| Counts | players and hostile mobs | any entity, even dropped items |

* **Energy:** holds 512,000 E and accepts 32,000 E per tick. A scan costs more the larger the range (about 3,950 E
  at range 10). With too little energy it waits and tries again.
* **Min** is the count that gives signal 1, **Max** the count that gives signal 15. Buttons change a value by 1, or by
  5 with Shift.
* **Pulse** mode holds the new signal for 2 ticks. **Constant** mode holds it until the next scan.
* The **filter** works like the [mob grinder](../machines/mob-grinder.md)'s. With no filter, everything in range counts.
  The advanced sensor also has an **Item** rule: match a sample item, an item tag, or only blocks or only items.
* The signal comes out of every side. Settings and filter stay on the item when you break it.

<RecipeFor id="sunnyevolution:entity_sensor" />

<RecipeFor id="sunnyevolution:advanced_entity_sensor" />
