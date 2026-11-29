---
navigation:
  title: Bóveda de energía
  parent: energy/index.md
  position: 1
  icon: sunnyevolution:energy_vault
categories:
- energy
item_ids:
- sunnyevolution:energy_vault
---

# Bóveda de energía

Una batería gigante. Un controlador <ItemLink id="sunnyevolution:energy_vault" /> se sitúa en el centro de una carcasa de
bloques de solarium y redstone. Nunca conectas cables a la bóveda: la energía entra y sale por
[pilones](vault-pylons.md).

Una bóveda formada de tamaño 4 con sus cuatro estabilizadores y un pilón (modo entrada) encima:

<GameScene zoom="2">
  <Block id="sunnyevolution:energy_vault[active=true]" x="0" y="0" z="0" entity="sunnyevolution:energy_vault" nbt='{scene:1,tier:4,active:1,fill:400,offsets:[5,0,0,-5,0,0,0,0,5,0,0,-5]}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="5" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="-5" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="5" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="-5" />
  <Block id="sunnyevolution:vault_pylon[facing=down,mode=input]" x="0" y="5" z="0" entity="sunnyevolution:vault_pylon" nbt='{guide:1,glass:"down"}' />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

El núcleo se vuelve rosa cuando está vacío y rojo cuando está lleno. Los colores de la carcasa se pueden cambiar en la pantalla; el **aspecto simple** cambia la carcasa por una cian lisa:

<GameScene zoom="3">
  <Block id="sunnyevolution:energy_vault[active=true]" x="0" y="0" z="0" entity="sunnyevolution:energy_vault" nbt='{scene:1,tier:2,active:1,fill:1000,legacy:1,offsets:[3,0,0,-3,0,0,0,0,3,0,0,-3]}' />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="3" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="-3" y="0" z="0" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="3" />
  <Block id="sunnyevolution:vault_stabilizer[axis=y,large=false]" x="0" y="0" z="-3" />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

## Tamaños

La bóveda tiene ocho tamaños. Elige uno en la pantalla del controlador con los botones de nivel.

| Tamaño | Superficie | Capacidad (E) |
|---|---|---|
| 1 | 1x1x1 | 45,5 millones |
| 2 | 3x3x3 | 273 millones |
| 3 | 3x3x3 | 1,64 mil millones |
| 4 | 5x5x5 | 9,88 mil millones |
| 5 | 7x7x7 | 59,3 mil millones |
| 6 | 9x9x9 | 356 mil millones |
| 7 | 11x11x11 | 2,14 trillones |
| 8 | 13x13x13 | ilimitada |

Los tamaños 5 a 8 necesitan estabilizadores *grandes*. Mira [Estabilizadores](vault-stabilizers.md).

## Construcción

1. Coloca el controlador y ábrelo. Elige un tamaño.
2. Activa la **guía de construcción** para ver bloques fantasma donde falta la carcasa.
3. Rellena la carcasa. Pulsa **Ensamblar** para que la bóveda coloque bloques de tu inventario (20 por segundo, los más
   cercanos primero), o colócalos tú.
4. Añade los [cuatro estabilizadores](vault-stabilizers.md).
5. Pulsa **Activar**. La carcasa se sustituye por la esfera brillante de la bóveda.

La carcasa usa bloques de solarium, redstone y solarium radiante, según el tamaño. La pantalla te dice
qué falla ("estructura inválida", "estabilizadores inválidos").

## Aviso

> **Vacía la bóveda antes de moverla.** Minar el controlador suelta un objeto normal: la energía almacenada y los ajustes
> se pierden.

Desactivar la bóveda (o romper cualquier parte) conserva la energía almacenada dentro del controlador.
