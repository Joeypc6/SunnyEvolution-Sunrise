---
navigation:
  title: Sky controller
  parent: devices/index.md
  position: 6
  icon: sunnyevolution:sky_controller
categories:
- devices
item_ids:
- sunnyevolution:sky_controller
---

# Sky controller

Changes the weather and skips time. It runs on stored energy: **8,000,000 E**, accepting 4,000,000 E per tick.

## Weather

* **Clear skies:** 256,000 E. Only works while it rains.
* **Rain:** 256,000 E. Only works while it is clear.
* **Storm:** 384,000 E.
* A light show of about 11 seconds plays, then the weather changes.

## Time

* Pick **Sunrise, Noon, Sunset, Moonrise, Midnight or Moonset**, or **Skip 24 hours**.
* After a short wind-up, time runs fast, at most 51 times normal speed, for **320 E per skipped tick**.
* **Stop** ends a skip early. Only the world clock moves: crops and furnaces do not get extra time.

Only one action runs at a time. If you try another, or lack energy, you get a message in chat.

## Redstone

Open the redstone panel and choose one of the 10 actions. A new redstone signal starts it. For *Skip 24 hours*,
removing the signal stops the skip.

<RecipeFor id="sunnyevolution:sky_controller" />
