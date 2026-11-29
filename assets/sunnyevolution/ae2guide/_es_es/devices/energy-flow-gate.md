---
navigation:
  title: Compuerta de flujo de energía
  parent: devices/index.md
  position: 2
  icon: sunnyevolution:energy_flow_gate
categories:
- devices
item_ids:
- sunnyevolution:energy_flow_gate
---

# Compuerta de flujo de energía

Limita cuánta energía pasa y deja que la redstone elija el límite.

* El **frente** te mira al colocarla. La energía va de atrás hacia delante. Las otras cuatro caras no hacen nada.
* No almacena nada y nunca empuja ni tira por sí sola: una fuente debe empujar por detrás, o un consumidor debe tirar
  desde el frente.
* Ábrela para fijar **Señal alta** (límite con señal 15) y **Señal baja** (límite con señal 0), y pulsa **Aplicar**.
  Entre ambas, el límite sigue la señal. Con 0 y 0, el valor por defecto, queda cerrada.
* El límite es un total por tick, en E/t.
* Gírala con el [enlazador de nodos](../energy/node-linker.md).

<RecipeFor id="sunnyevolution:energy_flow_gate" />
