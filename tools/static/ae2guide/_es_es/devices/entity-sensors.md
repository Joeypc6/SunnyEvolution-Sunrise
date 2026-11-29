---
navigation:
  title: Sensores de entidades
  parent: devices/index.md
  position: 1
  icon: sunnyevolution:entity_sensor
categories:
- devices
item_ids:
- sunnyevolution:entity_sensor
- sunnyevolution:advanced_entity_sensor
---

# Sensores de entidades

Una placa plana que cuenta criaturas cercanas y da una señal de redstone. Gasta energía en cada escaneo.

| | Sensor de entidades | Sensor de entidades avanzado |
|---|---|---|
| Alcance | 1 a 16 bloques | 1 a 64 bloques |
| Escanea cada | 30 a 1200 ticks | 5 a 1200 ticks |
| Cuenta | jugadores y mobs hostiles | cualquier entidad, incluso objetos soltados |

* **Energía:** guarda 512.000 E y acepta 32.000 E por tick. Un escaneo cuesta más cuanto mayor es el alcance (unos 3.950 E
  con alcance 10). Con poca energía espera y lo intenta de nuevo.
* **Mín.** es el recuento que da señal 1, **Máx.** el que da señal 15. Los botones cambian un valor de 1 en 1, o de
  5 en 5 con Mayús.
* El modo **Pulso** mantiene la nueva señal 2 ticks. El modo **Constante** la mantiene hasta el siguiente escaneo.
* El **filtro** funciona como el del [triturador de mobs](../machines/mob-grinder.md). Sin filtro, cuenta todo lo que esté en alcance.
  El sensor avanzado tiene además una regla de **Objeto**: coincide con un objeto de muestra, una etiqueta de objeto, o solo bloques o solo objetos.
* La señal sale por todos los lados. Los ajustes y el filtro se conservan en el objeto al romperlo.

<RecipeFor id="sunnyevolution:entity_sensor" />

<RecipeFor id="sunnyevolution:advanced_entity_sensor" />
