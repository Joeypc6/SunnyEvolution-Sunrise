---
navigation:
  title: Speicher-Pylonen
  parent: energy/index.md
  position: 3
  icon: sunnyevolution:vault_pylon
categories:
- energy
item_ids:
- sunnyevolution:vault_pylon
---

# Speicher-Pylonen

Ein <ItemLink id="sunnyevolution:vault_pylon" /> bewegt Energie in einen aktiven Speicher hinein oder aus ihm heraus. Er funktioniert mit den
Kabeln und Maschinen jeder Mod.

1. Platziere den Pylon so, dass ein **Glasblock** ihn berührt. Das Glas wird Teil des Pylons und färbt seinen Strahl.
2. Der Pylon sucht einen aktiven Speicher in Richtung des Glases, vor dem Glas, im Umkreis von etwa 18 Blöcken.
3. Rechtsklick auf den Pylon prüft die Verbindung und zeigt einen Strahl zum Speicher. Schleichen + Rechtsklick wechselt zu
   einem anderen Speicher, wenn mehrere in Reichweite sind.

Ein verbundener Pylon zeigt dort, wo sein Glas war, eine leuchtende Kugel, hier ungefärbtes Glas (Eingang, links) und rotes Glas (Ausgang, rechts):

<GameScene zoom="4">
  <Block id="sunnyevolution:vault_pylon[facing=up,mode=input]" x="0" y="0" z="0" entity="sunnyevolution:vault_pylon" nbt='{guide:1,glass:"up"}' />
  <Block id="sunnyevolution:vault_pylon[facing=up,mode=output]" x="2" y="0" z="0" entity="sunnyevolution:vault_pylon" nbt='{guide:1,glass:"up",beam:11546150}' />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

Zwei Pylonen an einem fertigen Speicher der Größe 1:

<GameScene zoom="3">
  <Block id="sunnyevolution:energy_vault[active=true]" x="0" y="0" z="0" entity="sunnyevolution:energy_vault" nbt='{scene:1,tier:1,active:1,fill:500,offsets:[2,0,0,-2,0,0,0,0,2,0,0,-2]}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="2" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="-2" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="2" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="-2" />
  <Block id="sunnyevolution:vault_pylon[facing=down,mode=input]" x="0" y="3" z="0" entity="sunnyevolution:vault_pylon" nbt='{guide:1,glass:"down"}' />
  <Block id="sunnyevolution:vault_pylon[facing=west,mode=output]" x="3" y="1" z="0" entity="sunnyevolution:vault_pylon" nbt='{guide:1,glass:"west",beam:11546150}' />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

## Eingang und Ausgang

Rechtsklick auf das **Glas** wechselt zwischen den Modi.

* **Ausgang** (Standard): schiebt Energie in jede angrenzende Maschine, ohne Ratenbegrenzung.
* **Eingang**: nimmt Energie von jeder Seite direkt in den Speicher auf, ohne Ratenbegrenzung.

Ein Komparator neben einem Pylon liest aus, wie voll der Speicher ist, von 0 bis 15.
