---
navigation:
  title: Eklipse-Wächter
  parent: eclipse/index.md
  position: 5
  icon: sunnyevolution:eclipse_core
categories:
- eclipse
---

# Eklipse-Wächter

Ein geflügelter Boss mit 1.000 Leben und einem Schild von 16.000 Punkten, das sich in zehn Sekunden auffüllt, solange ein Kristall lebt.

Der Wächter über dem [Eklipse-Kristall](eclipse-crystal.md), maßstabsgetreu:

<GameScene zoom="2">
  <Block id="minecraft:air" x="-8" y="-2" z="-9" />
  <Block id="minecraft:air" x="8" y="-2" z="9" />
  <Block id="minecraft:air" x="-8" y="14" z="9" />
  <Block id="minecraft:air" x="8" y="14" z="-9" />
  <Block id="sunnyevolution:eclipse_crystal_part" x="0" y="-2" z="0" />
  <Block id="sunnyevolution:eclipse_crystal_part" x="0" y="-1" z="0" />
  <Block id="sunnyevolution:eclipse_crystal" x="0" y="0" z="0" entity="sunnyevolution:eclipse_crystal" nbt='{guide:1,warden:1,dx:0.5,dy:6,dz:-0.5}' />
  <Block id="sunnyevolution:eclipse_crystal_part" x="0" y="1" z="0" />
  <Block id="sunnyevolution:eclipse_crystal_part" x="0" y="2" z="0" />
  <IsometricCamera yaw="225" pitch="25" />
</GameScene>

## Phase eins: die Kristalle

Zerstöre alle 14 [Wächterkristalle](warden-crystals.md). Bis dahin ist der Wächter unverwundbar.

## Phase zwei: der Wächter

* Triff seinen **Kopf**. Andere Körperteile nehmen nur einen Bruchteil des Schadens.
* Es gilt eine Trefferpause: Triff gleichmäßig, ein stärkerer Treffer nach einem schwächeren zählt trotzdem.
* Solange er einen immunen Angriff nutzt, auf der Leiste als „immun“ angezeigt, richtet Schaden nichts aus. Weich zurück und warte.
* Er fliegt durch Blöcke, Mauern halten ihn also nicht auf.

Seine Angriffe ignorieren Rüstung, Schilde und den Effekt Resistenz, darum hilft ein [Schildmodul](../modules/shields.md)
nicht gegen sie. Siehe [Wächterangriffe](warden-attacks.md). Nutze [Unsterblichkeitsmodule](../modules/undying.md) und halte
Abstand zu seinen Flügeln.

## Belohnung

Er lässt ein [Drachenherz](../materials/dragon-drops.md) und einen Staubregen fallen, und der [Kristall](eclipse-crystal.md)
lässt sich abbauen.

Im friedlichen Schwierigkeitsgrad greift er nie an.
