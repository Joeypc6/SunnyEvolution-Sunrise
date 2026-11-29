---
navigation:
  title: Energiespeicher
  parent: energy/index.md
  position: 1
  icon: sunnyevolution:energy_vault
categories:
- energy
item_ids:
- sunnyevolution:energy_vault
---

# Energiespeicher

Eine riesige Batterie. Ein <ItemLink id="sunnyevolution:energy_vault" />-Controller sitzt in der Mitte einer Hülle aus
Solarium- und Redstone-Blöcken. Du schließt nie Kabel an den Speicher selbst an: Energie geht über
[Pylonen](vault-pylons.md) hinein und hinaus.

Ein fertiger Speicher der Größe 4 mit seinen vier Stabilisatoren und einem Pylon (Eingangsmodus) darüber:

<GameScene zoom="2">
  <Block id="sunnyevolution:energy_vault[active=true]" x="0" y="0" z="0" entity="sunnyevolution:energy_vault" nbt='{scene:1,tier:4,active:1,fill:400,offsets:[5,0,0,-5,0,0,0,0,5,0,0,-5]}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="5" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="-5" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="5" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="-5" />
  <Block id="sunnyevolution:vault_pylon[facing=down,mode=input]" x="0" y="5" z="0" entity="sunnyevolution:vault_pylon" nbt='{guide:1,glass:"down"}' />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

Der Kern wird rosa, wenn er leer ist, und rot, wenn er voll ist. Die Farben der Hülle lassen sich auf dem Bildschirm ändern; die **einfache Optik** ersetzt die Hülle durch eine schlichte cyanfarbene:

<GameScene zoom="3">
  <Block id="sunnyevolution:energy_vault[active=true]" x="0" y="0" z="0" entity="sunnyevolution:energy_vault" nbt='{scene:1,tier:2,active:1,fill:1000,legacy:1,offsets:[3,0,0,-3,0,0,0,0,3,0,0,-3]}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="3" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="-3" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="3" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="-3" />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

## Größen

Der Speicher hat acht Größen. Wähle eine auf dem Controller-Bildschirm mit den Stufenknöpfen.

| Größe | Grundfläche | Kapazität (E) |
|---|---|---|
| 1 | 1x1x1 | 45,5 Millionen |
| 2 | 3x3x3 | 273 Millionen |
| 3 | 3x3x3 | 1,64 Milliarden |
| 4 | 5x5x5 | 9,88 Milliarden |
| 5 | 7x7x7 | 59,3 Milliarden |
| 6 | 9x9x9 | 356 Milliarden |
| 7 | 11x11x11 | 2,14 Billionen |
| 8 | 13x13x13 | unbegrenzt |

Größen 5 bis 8 brauchen *große* Stabilisatoren. Siehe [Stabilisatoren](vault-stabilizers.md).

## Aufbau

1. Platziere den Controller und öffne ihn. Wähle eine Größe.
2. Schalte die **Bauhilfe** ein, um Geisterblöcke dort zu sehen, wo die Hülle fehlt.
3. Fülle die Hülle. Drücke **Zusammenbauen**, damit der Speicher Blöcke aus deinem Inventar setzt (20 pro Sekunde, die nächsten
   zuerst), oder setze sie selbst.
4. Füge die [vier Stabilisatoren](vault-stabilizers.md) hinzu.
5. Drücke **Aktivieren**. Die Hülle wird durch die leuchtende Kugel des Speichers ersetzt.

Die Hülle besteht je nach Größe aus Blöcken aus Solarium, Redstone und Strahlendem Solarium. Der Bildschirm sagt dir,
was nicht stimmt („Struktur ungültig“, „Stabilisatoren ungültig“).

## Warnung

> **Leere den Speicher, bevor du ihn bewegst.** Baust du den Controller ab, fällt ein einfacher Gegenstand: Gespeicherte Energie
> und Einstellungen gehen verloren.

Wird der Speicher deaktiviert (oder ein Teil davon zerstört), bleibt die gespeicherte Energie im Controller.
