---
navigation:
  title: Energiedurchflussbegrenzer
  parent: devices/index.md
  position: 2
  icon: sunnyevolution:energy_flow_gate
categories:
- devices
item_ids:
- sunnyevolution:energy_flow_gate
---

# Energiedurchflussbegrenzer

Begrenzt, wie viel Energie hindurchgeht, und lässt Redstone die Grenze bestimmen.

* Die **Vorderseite** zeigt beim Platzieren zu dir. Energie fließt von hinten nach vorn. Die anderen vier Flächen tun nichts.
* Er speichert nichts und schiebt oder zieht nie von selbst: Eine Quelle muss in die Rückseite schieben, oder ein Verbraucher muss
  von der Vorderseite ziehen.
* Öffne ihn, um **Signal hoch** (Grenze bei Signal 15) und **Signal niedrig** (Grenze bei Signal 0) einzustellen, und drücke dann **Anwenden**.
  Dazwischen folgt die Grenze dem Signal. Der Standard 0 und 0 hält ihn geschlossen.
* Die Grenze ist eine Summe pro Tick, in E/t.
* Drehe ihn mit dem [Knotenverbinder](../energy/node-linker.md).

<RecipeFor id="sunnyevolution:energy_flow_gate" />
