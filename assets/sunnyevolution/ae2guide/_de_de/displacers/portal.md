---
navigation:
  title: Versetzer-Portal
  parent: displacers/index.md
  position: 4
  icon: sunnyevolution:portal_receptacle
categories:
- displacers
item_ids:
- sunnyevolution:portal_receptacle
---

# Versetzer-Portal

Ein Durchgang zum Ziel eines Versetzers.

Ein offenes Portal, mit seiner Fassung unten im Rahmen:

<GameScene zoom="4">
  <Block id="sunnyevolution:charged_obsidian" x="-1" y="0" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="-1" y="1" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="-1" y="2" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="-1" y="3" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="-1" y="4" z="0" />
  <Block id="sunnyevolution:portal_receptacle[active=true,camo=false]" x="0" y="0" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="0" y="4" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="1" y="0" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="1" y="4" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="2" y="0" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="2" y="1" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="2" y="2" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="2" y="3" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="2" y="4" z="0" />
  <Block id="sunnyevolution:displacer_portal[normal=z]" x="0" y="1" z="0" entity="sunnyevolution:displacer_portal" nbt='{guide:1,edges:"west,down"}' />
  <Block id="sunnyevolution:displacer_portal[normal=z]" x="0" y="2" z="0" entity="sunnyevolution:displacer_portal" nbt='{guide:1,edges:"west"}' />
  <Block id="sunnyevolution:displacer_portal[normal=z]" x="0" y="3" z="0" entity="sunnyevolution:displacer_portal" nbt='{guide:1,edges:"west,up"}' />
  <Block id="sunnyevolution:displacer_portal[normal=z]" x="1" y="1" z="0" entity="sunnyevolution:displacer_portal" nbt='{guide:1,edges:"east,down"}' />
  <Block id="sunnyevolution:displacer_portal[normal=z]" x="1" y="2" z="0" entity="sunnyevolution:displacer_portal" nbt='{guide:1,edges:"east"}' />
  <Block id="sunnyevolution:displacer_portal[normal=z]" x="1" y="3" z="0" entity="sunnyevolution:displacer_portal" nbt='{guide:1,edges:"east,up"}' />
  <IsometricCamera yaw="200" pitch="20" />
</GameScene>

Ein Portal kann auch flach liegen:

<GameScene zoom="4">
  <Block id="sunnyevolution:charged_obsidian" x="-1" y="0" z="-1" />
  <Block id="sunnyevolution:charged_obsidian" x="-1" y="0" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="-1" y="0" z="1" />
  <Block id="sunnyevolution:charged_obsidian" x="-1" y="0" z="2" />
  <Block id="sunnyevolution:portal_receptacle[active=true,camo=false]" x="0" y="0" z="-1" />
  <Block id="sunnyevolution:charged_obsidian" x="0" y="0" z="2" />
  <Block id="sunnyevolution:charged_obsidian" x="1" y="0" z="-1" />
  <Block id="sunnyevolution:charged_obsidian" x="1" y="0" z="2" />
  <Block id="sunnyevolution:charged_obsidian" x="2" y="0" z="-1" />
  <Block id="sunnyevolution:charged_obsidian" x="2" y="0" z="0" />
  <Block id="sunnyevolution:charged_obsidian" x="2" y="0" z="1" />
  <Block id="sunnyevolution:charged_obsidian" x="2" y="0" z="2" />
  <Block id="sunnyevolution:displacer_portal[normal=y]" x="0" y="0" z="0" entity="sunnyevolution:displacer_portal" nbt='{guide:1,edges:"west,north"}' />
  <Block id="sunnyevolution:displacer_portal[normal=y]" x="0" y="0" z="1" entity="sunnyevolution:displacer_portal" nbt='{guide:1,edges:"west,south"}' />
  <Block id="sunnyevolution:displacer_portal[normal=y]" x="1" y="0" z="0" entity="sunnyevolution:displacer_portal" nbt='{guide:1,edges:"east,north"}' />
  <Block id="sunnyevolution:displacer_portal[normal=y]" x="1" y="0" z="1" entity="sunnyevolution:displacer_portal" nbt='{guide:1,edges:"east,south"}' />
  <IsometricCamera yaw="225" pitch="40" />
</GameScene>

1. Baue einen flachen Rahmen aus <ItemLink id="sunnyevolution:charged_obsidian" />, mit einer
   <ItemLink id="sunnyevolution:portal_receptacle" /> als Teil davon. Der Rahmen kann jede Form haben und in jede Richtung zeigen,
   auch flach auf dem Boden. Jede Öffnung muss Luft sein und auf allen vier Seiten abgeschlossen.
2. Lege per Rechtsklick einen [Versetzer](displacer.md) beliebiger Art in die Fassung.
3. Das Portal füllt sich von den Rändern her. Tritt hinein, um zum Ziel des Versetzers zu gelangen.

Ein Redstone-Signal öffnet und schließt das Portal. Die Fassung lässt sich als Geladener Obsidian tarnen,
indem du sie mit einem Block Geladenem Obsidian rechtsklickst.

Portalreisen kosten keine Anwendungen, keinen Treibstoff und keine Leben. Rahmen können bis zu 256 Blöcke umspannen.

## Verbundene Paare

Halten zwei Portale gepaarte Versetzer, sind sie auch eine **drahtlose Energieverbindung** zwischen [Knoten](../energy/nodes.md),
über jede Entfernung und Dimension.
