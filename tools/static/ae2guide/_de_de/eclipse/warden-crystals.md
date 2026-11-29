---
navigation:
  title: Wächterkristalle
  parent: eclipse/index.md
  position: 4
  icon: sunnyevolution:eclipse_crystal
categories:
- eclipse
---

# Wächterkristalle

Vierzehn Kristalle umringen die Arena auf Obelisken, 90 Blöcke entfernt und 40 Blöcke hoch. Solange **irgendein** Kristall überlebt, ist der
Wächter unverwundbar, und die Kristalle heilen ihn.

Die Spitze eines Obelisken: Der Kristall steht brennend auf einem Block Geladenem Obsidian, in einem Käfig aus Eisengittern.

<GameScene zoom="3">
  <ImportStructure src="warden-obelisk.json" />
  <IsometricCamera yaw="225" pitch="15" />
</GameScene>

## Sie zerstören

* Ein Kristall hat ein Schild von 512 und ignoriert gewöhnlichen Schaden. Es lädt sich in einer Minute wieder auf.
* Er wird für 10 Sekunden **instabil**, wenn der Wächter ihn trifft oder wenn du ihn mit einer
  Waffe der **Eklipse-Stufe** triffst. Nur solange er instabil ist, kommt Schaden durch.
* Treffer des Wächters schaden ihm nur wenig, nutze also deine eigene Eklipse-Waffe oder bring den Wächter dazu, auf
  einen Kristall zu schießen.
* Ein fallender Kristall explodiert und zerstört Blöcke.

Die Bossleiste zeigt, wie viele übrig sind. Jeder zerstörte Kristall reizt den Wächter.
