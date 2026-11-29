---
navigation:
  title: Versetzer-Sockel
  parent: displacers/index.md
  position: 5
  icon: sunnyevolution:displacer_pedestal
categories:
- displacers
item_ids:
- sunnyevolution:displacer_pedestal
---

# Versetzer-Sockel

Ein Pfosten, der einen Versetzer hält und jeden teleportiert, der ihn benutzt, **kostenlos**.

<GameScene zoom="4">
  <Block id="sunnyevolution:displacer_pedestal[rotation=0]" x="0" y="0" z="0" entity="sunnyevolution:displacer_pedestal" nbt='{guide:1,item:"sunnyevolution:displacer"}' />
  <Block id="sunnyevolution:displacer_pedestal[rotation=0]" x="2" y="0" z="0" entity="sunnyevolution:displacer_pedestal" nbt='{guide:1,item:"sunnyevolution:advanced_displacer",label:"Base"}' />
  <IsometricCamera yaw="200" pitch="25" />
</GameScene>

* Schleichen + Rechtsklick legt einen Versetzer ein oder nimmt ihn heraus.
* Rechtsklick, während er einen hält, teleportiert zum Ziel dieses Versetzers.
* Er ist auch ein Ziel für einen [gepaarten Versetzer](paired-displacers.md).
* Wolle darunter macht ihn lautlos.

<RecipeFor id="sunnyevolution:displacer_pedestal" />
