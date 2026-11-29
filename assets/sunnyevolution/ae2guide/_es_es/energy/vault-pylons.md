---
navigation:
  title: Pilones de bóveda
  parent: energy/index.md
  position: 3
  icon: sunnyevolution:vault_pylon
categories:
- energy
item_ids:
- sunnyevolution:vault_pylon
---

# Pilones de bóveda

Un <ItemLink id="sunnyevolution:vault_pylon" /> mueve energía hacia dentro o fuera de una bóveda activa. Funciona con los
cables y máquinas de cualquier mod.

1. Coloca el pilón con un **bloque de cristal** tocándolo. El cristal pasa a ser parte del pilón y tiñe su haz.
2. El pilón busca una bóveda activa en la dirección del cristal, delante de él, a unos 18 bloques como máximo.
3. Haz clic derecho en el pilón para comprobar el enlace y ver un haz hacia la bóveda. Agáchate y haz clic derecho para pasar a
   otra bóveda si hay varias al alcance.

Un pilón enlazado muestra una esfera brillante donde estaba su cristal, aquí cristal sin teñir (entrada, izquierda) y cristal rojo (salida, derecha):

<GameScene zoom="4">
  <Block id="sunnyevolution:vault_pylon[facing=up,mode=input]" x="0" y="0" z="0" entity="sunnyevolution:vault_pylon" nbt='{guide:1,glass:"up"}' />
  <Block id="sunnyevolution:vault_pylon[facing=up,mode=output]" x="2" y="0" z="0" entity="sunnyevolution:vault_pylon" nbt='{guide:1,glass:"up",beam:11546150}' />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

Dos pilones en una bóveda formada de tamaño 1:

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

## Entrada y salida

Haz clic derecho en el **cristal** para cambiar de modo.

* **Salida** (por defecto): empuja energía a todas las máquinas vecinas, sin límite de tasa.
* **Entrada**: acepta energía por cualquier lado directamente a la bóveda, sin límite de tasa.

Un comparador junto a un pilón lee lo llena que está la bóveda, de 0 a 15.
