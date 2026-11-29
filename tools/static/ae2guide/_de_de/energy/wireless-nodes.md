---
navigation:
  title: Drahtlose Knoten
  parent: energy/nodes.md
  position: 3
  icon: sunnyevolution:corona_wireless_node
categories:
- energy
item_ids:
- sunnyevolution:solarium_wireless_node
- sunnyevolution:corona_wireless_node
- sunnyevolution:radiant_wireless_node
---

# Drahtlose Knoten

Ein Relais, das auch ohne Kabel Maschinen erreicht. Verbinde mit dem
[Knotenverbinder](node-linker.md) eine Maschinenfläche mit ihm.

* Schleichen + Rechtsklick wechselt zwischen **Ausgang** (Standard, speist Maschinen) und **Eingang** (sammelt von ihnen).
* Eine Maschinenverbindung wird abgelehnt, wenn die Maschine auf einer Achse mehr als 128 Blöcke entfernt ist.
* Eine Maschine, deren Fläche keinen Energiespeicher hat, lässt sich nicht verbinden.
* Verbindungen, die nichts bewegen, werden seltener geprüft, eine sehr ruhige Verbindung kann also einen Moment zu spät reagieren.

Kapazität und Verbindungsgrenzen stehen unter [Knoten](nodes.md).

<RecipeFor id="sunnyevolution:corona_wireless_node" />
