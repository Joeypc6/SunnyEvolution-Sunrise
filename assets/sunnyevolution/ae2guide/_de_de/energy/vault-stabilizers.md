---
navigation:
  title: Speicher-Stabilisatoren
  parent: energy/index.md
  position: 2
  icon: sunnyevolution:vault_stabilizer
categories:
- energy
item_ids:
- sunnyevolution:vault_stabilizer
---

# Speicher-Stabilisatoren

Vier <ItemLink id="sunnyevolution:vault_stabilizer" />-Blöcke halten das Feld des Speichers stabil. Setze sie in eine
flache Ebene durch den Speicher, einen an jeder Seite in „+“-Form, je **1 bis 15 Blöcke** entfernt in gerader Linie.

* Größen 1 bis 4 nutzen vier einzelne Stabilisatoren.
* Größen 5 bis 8 nutzen vier **große Stabilisatoren**: neun Stabilisatoren in einem flachen 3x3-Quadrat, dem Speicher zugewandt.
  Das Quadrat wird zu einem großen Stabilisator, wenn du den letzten Block setzt.
* Rechtsklick auf einen Stabilisator öffnet den Bildschirm des Speichers.

Größen 1 bis 4: Von jedem einzelnen Stabilisator läuft ein Strahl in die Kugel des Speichers (Größe 2 gezeigt).

<GameScene zoom="3">
  <Block id="sunnyevolution:energy_vault[active=true]" x="0" y="0" z="0" entity="sunnyevolution:energy_vault" nbt='{scene:1,tier:2,active:1,fill:300,offsets:[3,0,0,-3,0,0,0,0,3,0,0,-3]}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="3" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="-3" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="3" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="-3" />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

Größen 5 bis 8: Jeder große Stabilisator ist ein sich drehender Ring, mit der flachen Seite zum Speicher und einem breiten Strahl (Größe 5 gezeigt).

<GameScene zoom="2">
  <Block id="sunnyevolution:energy_vault[active=true]" x="0" y="0" z="0" entity="sunnyevolution:energy_vault" nbt='{scene:1,tier:5,active:1,fill:300,offsets:[7,0,0,-7,0,0,0,0,7,0,0,-7]}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=x,large=true]" x="7" y="0" z="0" entity="sunnyevolution:vault_stabilizer" nbt='{guide:1,active:1}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=x,large=true]" x="-7" y="0" z="0" entity="sunnyevolution:vault_stabilizer" nbt='{guide:1,active:1}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=z,large=true]" x="0" y="0" z="7" entity="sunnyevolution:vault_stabilizer" nbt='{guide:1,active:1}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=z,large=true]" x="0" y="0" z="-7" entity="sunnyevolution:vault_stabilizer" nbt='{guide:1,active:1}' />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

Wird ein Stabilisator zerstört, schaltet sich der Speicher ab. Die gespeicherte Energie bleibt.

<RecipeFor id="sunnyevolution:vault_stabilizer" />
