---
navigation:
  title: Estabilizadores de bóveda
  parent: energy/index.md
  position: 2
  icon: sunnyevolution:vault_stabilizer
categories:
- energy
item_ids:
- sunnyevolution:vault_stabilizer
---

# Estabilizadores de bóveda

Cuatro bloques <ItemLink id="sunnyevolution:vault_stabilizer" /> mantienen estable el campo de la bóveda. Colócalos en un mismo
plano a través de la bóveda, uno a cada lado en forma de "+", cada uno a **1 a 15 bloques** en línea recta.

* Los tamaños 1 a 4 usan cuatro estabilizadores simples.
* Los tamaños 5 a 8 usan cuatro **estabilizadores grandes**: nueve estabilizadores colocados en un cuadrado plano de 3x3, de cara a la bóveda.
  El cuadrado se une en un estabilizador grande al colocar el último bloque.
* Haz clic derecho en un estabilizador para abrir la pantalla de la bóveda.

Tamaños 1 a 4: un haz va de cada estabilizador simple a la esfera de la bóveda (se muestra el tamaño 2).

<GameScene zoom="3">
  <Block id="sunnyevolution:energy_vault[active=true]" x="0" y="0" z="0" entity="sunnyevolution:energy_vault" nbt='{scene:1,tier:2,active:1,fill:300,offsets:[3,0,0,-3,0,0,0,0,3,0,0,-3]}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="3" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="-3" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="3" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="-3" />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

Tamaños 5 a 8: cada estabilizador grande es un anillo giratorio, con su cara plana hacia la bóveda y un haz ancho (se muestra el tamaño 5).

<GameScene zoom="2">
  <Block id="sunnyevolution:energy_vault[active=true]" x="0" y="0" z="0" entity="sunnyevolution:energy_vault" nbt='{scene:1,tier:5,active:1,fill:300,offsets:[7,0,0,-7,0,0,0,0,7,0,0,-7]}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=x,large=true]" x="7" y="0" z="0" entity="sunnyevolution:vault_stabilizer" nbt='{guide:1,active:1}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=x,large=true]" x="-7" y="0" z="0" entity="sunnyevolution:vault_stabilizer" nbt='{guide:1,active:1}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=z,large=true]" x="0" y="0" z="7" entity="sunnyevolution:vault_stabilizer" nbt='{guide:1,active:1}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=z,large=true]" x="0" y="0" z="-7" entity="sunnyevolution:vault_stabilizer" nbt='{guide:1,active:1}' />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

Romper un estabilizador apaga la bóveda. La energía almacenada se conserva.

<RecipeFor id="sunnyevolution:vault_stabilizer" />
