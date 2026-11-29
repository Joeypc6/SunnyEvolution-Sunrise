---
navigation:
  title: Mob grinder
  parent: machines/index.md
  position: 2
  icon: sunnyevolution:mob_grinder
categories:
- machines
item_ids:
- sunnyevolution:mob_grinder
---

# Mob grinder

Kills mobs in front of it, using energy. It needs a charge of at least 4,000 E to act.

* **Energy:** holds 1 million E, accepts 128,000 E per tick.
* **Weapon slot:** the item there is used as if a player held it, so Looting, Fire Aspect and Reaper apply. It is
  never broken.
* **Area:** the button 1 to 4 sets the cube size; 4 covers 7x7x7 starting right in front. Turn on *show area* to see it.
* **Cost:** killing costs 80 E per point of the mob's health, at least 400 E.
* **Speed:** at most four kills per second.
* **XP and items:** it stores up to 8,192 XP points, which you claim with the buttons, and can push drops into a
  neighbouring chest.

## Entity filter

A new grinder attacks **every** living mob, passive animals included. Open the filter on the screen to narrow it
down with a tree of rules: hostile or passive, tamed, adult or baby, entity type, and groups that combine them with
"match all" or "match any". Click a delete button twice to remove a rule.

Players are never attacked unless the server enables it.

<RecipeFor id="sunnyevolution:mob_grinder" />
