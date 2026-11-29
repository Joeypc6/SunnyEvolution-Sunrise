---
navigation:
  title: Estructura del reactor
  parent: reactor/index.md
  position: 2
  icon: sunnyevolution:reactor_stabilizer
categories:
- reactor
item_ids:
- sunnyevolution:reactor_stabilizer
- sunnyevolution:reactor_field_injector
- sunnyevolution:reactor_stabilizer_frame
- sunnyevolution:reactor_inner_rotor
- sunnyevolution:reactor_outer_rotor
- sunnyevolution:reactor_rotor_assembly
- sunnyevolution:reactor_focus_ring
---

# Estructura del reactor

Cuatro bloques <ItemLink id="sunnyevolution:reactor_stabilizer" /> forman una "+" alrededor del núcleo en un plano. Uno o dos
bloques <ItemLink id="sunnyevolution:reactor_field_injector" /> van sobre el eje que pasa por el núcleo, arriba y abajo.

<GameScene zoom="2">
  <Block id="sunnyevolution:stellar_reactor_core" x="0" y="0" z="0" entity="sunnyevolution:stellar_reactor_core" nbt='{guide:1,state:"running",temp:4500.5,fuel:3000.5,max_field:100.5,shown_field:70.5,comps:[5,0,0,0,4,-5,0,0,0,5,0,0,5,0,2,0,0,-5,0,3,0,5,0,1,0,0,-5,0,1,1]}' />
  <Block id="sunnyevolution:reactor_stabilizer[facing=west]" x="5" y="0" z="0" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_stabilizer[facing=east]" x="-5" y="0" z="0" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_stabilizer[facing=north]" x="0" y="0" z="5" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_stabilizer[facing=south]" x="0" y="0" z="-5" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_field_injector[facing=down]" x="0" y="5" z="0" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_field_injector[facing=up]" x="0" y="-5" z="0" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

* Toda pieza debe **mirar al núcleo**.
* Cada una está a **4 a 7 bloques** del núcleo, en línea recta. Lo más cercano se ignora.
* Los estabilizadores sacan energía por su cara **trasera**. Pon un cable o pilón detrás de cada uno.
* Los inyectores de campo reciben energía por su cara trasera. Esto alimenta el campo de contención.
* La resistencia a explosiones de estas piezas es muy alta.

Cada estabilizador e inyector puede dar una señal de comparador (temperatura, campo, saturación o conversión de combustible, normal
o invertida). Elígela en la pantalla del reactor tras abrirla desde esa pieza.

Sus recetas usan estas piezas:

<Row>
<ItemImage id="sunnyevolution:reactor_stabilizer_frame" scale="2" />
<ItemImage id="sunnyevolution:reactor_inner_rotor" scale="2" />
<ItemImage id="sunnyevolution:reactor_outer_rotor" scale="2" />
<ItemImage id="sunnyevolution:reactor_rotor_assembly" scale="2" />
<ItemImage id="sunnyevolution:reactor_focus_ring" scale="2" />
</Row>

<RecipeFor id="sunnyevolution:reactor_stabilizer" />
