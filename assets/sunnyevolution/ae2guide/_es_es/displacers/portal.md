---
navigation:
  title: Portal del desplazador
  parent: displacers/index.md
  position: 4
  icon: sunnyevolution:portal_receptacle
categories:
- displacers
item_ids:
- sunnyevolution:portal_receptacle
---

# Portal del desplazador

Una puerta al destino de un desplazador.

Un portal abierto, con su receptáculo en la parte inferior del marco:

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

Un portal también puede estar plano:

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

1. Construye un marco plano de <ItemLink id="sunnyevolution:charged_obsidian" />, con un
   <ItemLink id="sunnyevolution:portal_receptacle" /> como parte de él. El marco puede tener cualquier forma y orientación,
   incluso plano en el suelo. Todo hueco debe ser aire y estar cerrado por los cuatro lados.
2. Mete un [desplazador](displacer.md) de cualquier tipo en el receptáculo con clic derecho.
3. El portal se llena desde los bordes. Entra para ir al destino del desplazador.

Una señal de redstone abre y cierra el portal. El receptáculo puede disfrazarse de obsidiana cargada
haciendo clic derecho con un bloque de obsidiana cargada.

Viajar por el portal no cuesta usos, combustible ni salud. Los marcos pueden abarcar hasta 256 bloques.

## Pares enlazados

Cuando dos portales tienen desplazadores emparejados, también forman un **enlace de energía inalámbrico** entre [nodos](../energy/nodes.md),
a cualquier distancia y entre dimensiones.
