---
navigation:
  title: Fusionscrafting
  parent: fusion/index.md
  position: 1
  icon: sunnyevolution:fusion_core
categories:
- fusion
item_ids:
- sunnyevolution:fusion_core
---

# Fusionscrafting

Ein <ItemLink id="sunnyevolution:fusion_core" /> hält einen **Katalysator**-Gegenstand. Sockel namens
[Fusionsinjektoren](fusion-injectors.md) stehen darum herum und halten je eine Zutat. Versorge die
Injektoren mit Energie, und der Katalysator verwandelt sich in das Ergebnis.

Diese Szene spielt einen Vorgang in Schleife ab: Aus einer Diamantspitzhacke wird eine Korona-Spitzhacke. Die Injektoren laden auf, die Zutaten fliegen in den Kern, und das Ergebnis erscheint.

<GameScene zoom="3">
  <Block id="sunnyevolution:fusion_core" x="0" y="0" z="0" entity="sunnyevolution:fusion_core" nbt='{guide:1,catalyst:"minecraft:diamond_pickaxe",result:"sunnyevolution:corona_pickaxe"}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=west]" x="3" y="0" z="-1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_core",core:[0,0,0]}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=west]" x="3" y="0" z="1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_ingot",core:[0,0,0]}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=east]" x="-3" y="0" z="-1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_ingot",core:[0,0,0]}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=east]" x="-3" y="0" z="1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_relay_node",core:[0,0,0]}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=north]" x="0" y="0" z="3" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_relay_node",core:[0,0,0]}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=south]" x="0" y="0" z="-3" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:corona_energy_cell",core:[0,0,0]}' />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

## So fusionierst du

1. Lege den Katalysator in den Kern und je eine Zutat in jeden Injektor. **Jeder andere Injektor muss leer sein.**
2. Versorge die Injektoren mit Energie (Kabel, [IO-Knoten](../energy/io-nodes.md), [drahtlose Knoten](../energy/wireless-nodes.md)).
3. Öffne den Kern und drücke **Herstellen**. Die Statuszeile sagt, warum ein Vorgang nicht starten kann.
4. Die Injektoren laden auf, dann läuft der Vorgang. Das Ergebnis erscheint im Ausgabeplatz des Kerns.

## Statusmeldungen

| Meldung | Bedeutung |
|---|---|
| kein Rezept | die Gegenstände passen zu nichts |
| Injektor zu nah | ein Injektor ist weniger als 2 Blöcke vom Kern entfernt |
| Stufe zu niedrig | ein Injektor liegt unter der Stufe des Rezepts |
| Ausgabe blockiert | der Ausgabeplatz ist belegt |
| bereit | drücke Herstellen |

## Gut zu wissen

* Injektoren dürfen bis zu 16 Blöcke entfernt auf einer Linie durch den Kern stehen, und bis zu einen Block neben dieser Linie.
* Sie müssen dem Kern zugewandt sein, ohne feste Blöcke dazwischen.
* Verzauberungen und installierte Module des Katalysators **bleiben beim Ergebnis erhalten**, du kannst ein Werkzeug also verbessern, ohne
  seine Einrichtung zu verlieren.
* Abbrechen behält die Ladung der Injektoren für den nächsten Versuch.

Jedes Fusionsrezept erscheint in diesem Führer bei seinem Ergebnis-Gegenstand und in JEI.
