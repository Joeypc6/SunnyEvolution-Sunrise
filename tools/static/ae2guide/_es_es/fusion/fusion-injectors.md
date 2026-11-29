---
navigation:
  title: Inyectores de fusión
  parent: fusion/index.md
  position: 2
  icon: sunnyevolution:corona_fusion_injector
categories:
- fusion
item_ids:
- sunnyevolution:solarium_fusion_injector
- sunnyevolution:corona_fusion_injector
- sunnyevolution:radiant_fusion_injector
- sunnyevolution:eclipse_fusion_injector
---

# Inyectores de fusión

Pedestales que guardan un ingrediente cada uno y reciben la energía del crafteo.

Los cuatro niveles pueden trabajar juntos: aquí dos de cada uno mejoran un inyector de solarium a uno de corona. Cada uno se carga y luego envía su objeto al núcleo.

<GameScene zoom="3">
  <Block id="sunnyevolution:fusion_core" x="0" y="0" z="0" entity="sunnyevolution:fusion_core" nbt='{guide:1,catalyst:"sunnyevolution:solarium_fusion_injector",result:"sunnyevolution:corona_fusion_injector"}' />
  <Block id="sunnyevolution:solarium_fusion_injector[facing=west]" x="3" y="0" z="-1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:corona_core",core:[0,0,0]}' />
  <Block id="sunnyevolution:solarium_fusion_injector[facing=west]" x="3" y="0" z="1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"minecraft:diamond",core:[0,0,0]}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=north]" x="-1" y="0" z="3" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"minecraft:diamond",core:[0,0,0]}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=north]" x="1" y="0" z="3" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_core",core:[0,0,0]}' />
  <Block id="sunnyevolution:radiant_fusion_injector[facing=east]" x="-3" y="0" z="-1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"minecraft:diamond",core:[0,0,0]}' />
  <Block id="sunnyevolution:radiant_fusion_injector[facing=east]" x="-3" y="0" z="1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_core",core:[0,0,0]}' />
  <Block id="sunnyevolution:eclipse_fusion_injector[facing=south]" x="-1" y="0" z="-3" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"minecraft:diamond",core:[0,0,0]}' />
  <Block id="sunnyevolution:eclipse_fusion_injector[facing=south]" x="1" y="0" z="-3" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_block",core:[0,0,0]}' />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

| Nivel | Tiempo de carga | Tiempo de crafteo |
|---|---|---|
| Solarium | 15 s | 15 s |
| Corona | 11 s | 11 s |
| Radiante | 7 s | 7 s |
| Eclipse | 3 s | 3 s |

Una receta también tiene un **nivel mínimo**: todo inyector que guarde algo debe ser al menos de ese nivel. Se pueden mezclar niveles,
pero el inyector cargado más lento marca el tiempo de crafteo.

## Uso

* Clic derecho con un objeto para meter toda la pila, o con la mano vacía para recuperarla.
* Agáchate y haz clic derecho para alternar el **modo de un solo objeto** (solo acepta un objeto).
* Las tolvas y tuberías pueden insertar y extraer.
* Colócalo apuntando al núcleo.

<RecipeFor id="sunnyevolution:solarium_fusion_injector" />
