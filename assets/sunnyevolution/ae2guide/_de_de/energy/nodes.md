---
navigation:
  title: Knoten
  parent: energy/index.md
  position: 4
  icon: sunnyevolution:corona_relay_node
categories:
- energy
---

# Knoten

Schwebende Kristalle, die einander Energie ohne Kabel weitergeben. Es gibt drei Arten, in den Stufen Solarium, Korona und
Strahlend.

| Art | Aufgabe |
|---|---|
| [Relaisknoten](relay-nodes.md) | verbindet andere Knoten zu einem Netz |
| [IO-Knoten](io-nodes.md) | hängt an einer Maschine und speist oder entleert sie |
| [Drahtloser Knoten](wireless-nodes.md) | sendet Energie über Entfernung an viele Maschinen |

Verbinde Knoten mit dem [Knotenverbinder](node-linker.md).

## Werte pro Stufe

| | Solarium | Korona | Strahlend |
|---|---|---|---|
| Puffer (E) | 4 Millionen | 16 Millionen | 64 Millionen |
| Verbindungsreichweite (Blöcke) | 32 | 64 | 127 |
| Knotenverbindungen: Relais | 8 | 16 | 32 |
| Knotenverbindungen: IO | 2 | 3 | 4 |
| Knotenverbindungen: drahtlos | 4 | 8 | 16 |
| Maschinen pro drahtlosem Knoten | 16 | 32 | 64 |
| Energie pro Maschinenverbindung und Tick | 32.000 | 128.000 | 512.000 |

## Wie sich das Netz verhält

Jeder Knoten versucht, seinen Füllstand an den seiner Nachbarn anzugleichen, sodass Energie von volleren zu leereren Knoten fließt und das
ganze Netz sich auf einen Prozentwert einpendelt. Knoten verschiedener Stufen gleichen sich nach Prozent aus, nicht nach Menge.

Siehst du einen Knoten an, zeigt er seine Ladung und die Zahl der Verbindungen.

Ein Knoten behält gespeicherte Energie und Modus, wenn du ihn abbaust und trägst, **verliert aber seine Verbindungen**.
