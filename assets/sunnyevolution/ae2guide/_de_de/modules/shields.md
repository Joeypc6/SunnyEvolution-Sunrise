---
navigation:
  title: Schilde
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

# Schilde

Eine Schutzblase in der Farbe deiner Stufe. Sie fängt Schaden ab, bevor deine Rüstung ihn bekommt.

## Teile

* Das <ItemLink id="sunnyevolution:corona_shield_control_module" /> schaltet das Schild ein und legt fest, wie lange
  es nach einem Treffer bis zum Aufladen wartet: 20, 10 oder 5 Sekunden. Es kann nur eines getragen werden.
* <ItemLink id="sunnyevolution:corona_shield_capacity_module" /> fügt Punkte und langsame Aufladung hinzu
  (25, 50 oder 100 Punkte).
* <ItemLink id="sunnyevolution:corona_large_shield_capacity_module" /> fügt viele Punkte ohne Aufladung hinzu
  (125, 250 oder 500).
* <ItemLink id="sunnyevolution:corona_shield_recovery_module" /> lädt schneller auf.

## So funktioniert es

Ein Treffer wird aufgehoben, wenn das Schild genug Punkte hat, und die Punkte werden verbraucht. Ein größerer Treffer leert das Schild, und der
Rest geht durch. Feuer, Lava und Kaktus entleeren es stattdessen langsam. Es stoppt nie Ertrinken, Verhungern oder die
Leere.

Das Schild aufrechtzuerhalten kostet etwas Energie, das Aufladen mehr. Ohne Energie leert sich das Schild innerhalb einer
Minute.

Gegenstände, die Rüstung ignorieren, nehmen die dreifachen Schildpunkte.
