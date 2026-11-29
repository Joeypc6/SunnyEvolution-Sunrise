---
navigation:
  title: Mob-Schredder
  parent: machines/index.md
  position: 2
  icon: sunnyevolution:mob_grinder
categories:
- machines
item_ids:
- sunnyevolution:mob_grinder
---

# Mob-Schredder

Tötet Mobs vor sich und verbraucht dabei Energie. Er braucht eine Ladung von mindestens 4.000 E, um zu arbeiten.

* **Energie:** fasst 1 Million E, nimmt 128.000 E pro Tick an.
* **Waffenplatz:** Der Gegenstand dort wird benutzt, als hielte ihn ein Spieler, also wirken Plünderung, Verbrennung und Schnitter. Er
  geht nie kaputt.
* **Bereich:** Der Knopf 1 bis 4 legt die Würfelgröße fest; 4 deckt 7x7x7 ab, direkt vor ihm beginnend. Schalte *Bereich anzeigen* ein, um ihn zu sehen.
* **Kosten:** Ein Kill kostet 80 E pro Lebenspunkt des Mobs, mindestens 400 E.
* **Tempo:** höchstens vier Kills pro Sekunde.
* **XP und Gegenstände:** Er speichert bis zu 8.192 XP-Punkte, die du mit den Knöpfen abholst, und kann Drops in eine
  angrenzende Truhe schieben.

## Entitätsfilter

Ein neuer Schredder greift **jeden** lebenden Mob an, auch friedliche Tiere. Öffne den Filter auf dem Bildschirm, um das
mit einem Regelbaum einzugrenzen: feindlich oder friedlich, gezähmt, erwachsen oder Baby, Entitätstyp, und Gruppen, die sie mit
„alle erfüllen“ oder „eine erfüllen“ verbinden. Klicke zweimal auf einen Löschknopf, um eine Regel zu entfernen.

Spieler werden nie angegriffen, außer der Server erlaubt es.

<RecipeFor id="sunnyevolution:mob_grinder" />
