---
navigation:
  title: Entitätssensoren
  parent: devices/index.md
  position: 1
  icon: sunnyevolution:entity_sensor
categories:
- devices
item_ids:
- sunnyevolution:entity_sensor
- sunnyevolution:advanced_entity_sensor
---

# Entitätssensoren

Eine flache Platte, die Kreaturen in der Nähe zählt und ein Redstone-Signal gibt. Jeder Scan verbraucht Energie.

| | Entitätssensor | Fortgeschrittener Entitätssensor |
|---|---|---|
| Reichweite | 1 bis 16 Blöcke | 1 bis 64 Blöcke |
| Scan alle | 30 bis 1200 Ticks | 5 bis 1200 Ticks |
| Zählt | Spieler und feindliche Mobs | jede Entität, auch abgeworfene Gegenstände |

* **Energie:** fasst 512.000 E und nimmt 32.000 E pro Tick an. Ein Scan kostet mehr, je größer die Reichweite ist (etwa 3.950 E
  bei Reichweite 10). Bei zu wenig Energie wartet er und versucht es erneut.
* **Min** ist die Anzahl, die Signal 1 ergibt, **Max** die Anzahl, die Signal 15 ergibt. Knöpfe ändern einen Wert um 1, oder um
  5 mit Umschalt.
* Der Modus **Impuls** hält das neue Signal 2 Ticks lang. Der Modus **Dauerhaft** hält es bis zum nächsten Scan.
* Der **Filter** funktioniert wie der des [Mob-Schredders](../machines/mob-grinder.md). Ohne Filter zählt alles in Reichweite.
  Der fortgeschrittene Sensor hat zusätzlich eine **Gegenstand**-Regel: einen Beispielgegenstand, einen Gegenstands-Tag oder nur Blöcke oder nur Gegenstände.
* Das Signal kommt aus jeder Seite. Einstellungen und Filter bleiben am Gegenstand, wenn du ihn abbaust.

<RecipeFor id="sunnyevolution:entity_sensor" />

<RecipeFor id="sunnyevolution:advanced_entity_sensor" />
