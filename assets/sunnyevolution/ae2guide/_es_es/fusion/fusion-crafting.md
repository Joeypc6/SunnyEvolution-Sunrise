---
navigation:
  title: Crafteo por fusión
  parent: fusion/index.md
  position: 1
  icon: sunnyevolution:fusion_core
categories:
- fusion
item_ids:
- sunnyevolution:fusion_core
---

# Crafteo por fusión

Un <ItemLink id="sunnyevolution:fusion_core" /> guarda un objeto **catalizador**. Unos pedestales llamados
[inyectores de fusión](fusion-injectors.md) lo rodean, cada uno con un ingrediente. Da energía a los
inyectores y el catalizador se convierte en el resultado.

Esta escena repite un crafteo en bucle: un pico de diamante se convierte en un pico de corona. Los inyectores se cargan, los ingredientes vuelan al núcleo y aparece el resultado.

<GameScene zoom="3">
  <Block id="sunnyevolution:fusion_core" x="0" y="0" z="0" entity="sunnyevolution:fusion_core" nbt='{guide:1,catalyst:"minecraft:diamond_pickaxe",result:"sunnyevolution:corona_pickaxe"}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=west]" x="3" y="0" z="-1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_core",core:[0,0,0]}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=west]" x="3" y="0" z="1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_ingot",core:[0,0,0]}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=east]" x="-3" y="0" z="-1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_ingot",core:[0,0,0]}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=east]" x="-3" y="0" z="1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_relay_node",core:[0,0,0]}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=north]" x="0" y="0" z="3" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_relay_node",core:[0,0,0]}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=south]" x="0" y="0" z="-3" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:corona_energy_cell",core:[0,0,0]}' />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

## Hacer un crafteo

1. Pon el catalizador en el núcleo y un ingrediente en cada inyector. **Todos los demás inyectores deben estar vacíos.**
2. Da energía a los inyectores (cables, [nodos E/S](../energy/io-nodes.md), [nodos inalámbricos](../energy/wireless-nodes.md)).
3. Abre el núcleo y pulsa **Craftear**. La línea de estado dice por qué no puede empezar.
4. Los inyectores se cargan y luego se ejecuta el crafteo. El resultado aparece en la ranura de salida del núcleo.

## Mensajes de estado

| Mensaje | Significado |
|---|---|
| sin receta | los objetos no coinciden con nada |
| inyector demasiado cerca | un inyector está a menos de 2 bloques del núcleo |
| nivel demasiado bajo | un inyector es de nivel inferior al de la receta |
| salida obstruida | la ranura de salida está ocupada |
| listo | pulsa Craftear |

## Conviene saber

* Los inyectores pueden estar hasta a 16 bloques en línea a través del núcleo, y hasta un bloque fuera de esa línea.
* Deben mirar al núcleo, sin nada sólido en medio.
* Los encantamientos y módulos instalados del catalizador **pasan** al resultado, así que puedes mejorar una herramienta sin
  perder su configuración.
* Cancelar conserva la carga de los inyectores para el siguiente intento.

Cada receta de fusión aparece bajo su objeto resultado en esta guía, y en JEI.
