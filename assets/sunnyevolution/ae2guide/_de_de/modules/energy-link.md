---
navigation:
  title: Energieverbindungsmodul
  parent: modules/index.md
  position: 2
  icon: sunnyevolution:corona_energy_link_module
categories:
- modules
item_ids:
- sunnyevolution:corona_energy_link_module
- sunnyevolution:radiant_energy_link_module
- sunnyevolution:eclipse_energy_link_module
---

# Energieverbindungsmodul

Zieht drahtlos Energie aus einem [Energiespeicher](../energy/energy-vault.md).

1. **Schleichen und benutzen:** das Modul an einem aktiven Speicher, einem seiner Hüllenblöcke, einem Stabilisator oder einem verbundenen Pylon.
2. Installiere es. Es lädt sich zuerst aus der eigenen Energie des Gegenstands auf und braucht mindestens 30 Sekunden.
3. Ist es geladen, zieht es Energie aus dem Speicher in den Gegenstand.

| Stufe | Aufladung | Unterhalt (E/Tick) | Übertragung (E/Tick) | Reichweite |
|---|---|---|---|---|
| Korona | 4 Millionen | 512 | 2.048 | dieselbe Dimension |
| Strahlend | 16 Millionen | 2.048 | 16.000 | jede Dimension |
| Eklipse | 64 Millionen | 8.192 | 128.000 | jede Dimension |

Schaltest du den Speicher aus und wieder ein, erhält er einen neuen Verbindungscode und **trennt jede Verbindung**: Verbinde die Module neu.
Es belegt 4x4 Zellen; eines pro Gegenstand.
