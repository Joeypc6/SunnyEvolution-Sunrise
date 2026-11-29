---
navigation:
  title: Reactor estelar
  parent: reactor/index.md
  position: 1
  icon: sunnyevolution:stellar_reactor_core
categories:
- reactor
item_ids:
- sunnyevolution:stellar_reactor_core
---

# Reactor estelar

El <ItemLink id="sunnyevolution:stellar_reactor_core" /> convierte el combustible de solarium radiante en materia del eclipse y desprende
enormes cantidades de energía mientras lo hace. Un campo de fuerza retiene el calor. **Si el campo falla con el
reactor caliente, explota.**

Un reactor en marcha: la estrella en su campo de contención azul, los haces de campo de los estabilizadores y del inyector de campo, y la energía que sale del núcleo hacia los estabilizadores.

<GameScene zoom="2">
  <Block id="sunnyevolution:stellar_reactor_core" x="0" y="0" z="0" entity="sunnyevolution:stellar_reactor_core" nbt='{guide:1,state:"running",temp:7200.5,fuel:4000.5,max_field:100.5,shown_field:85.5,sat:20,max_sat:100,comps:[5,0,0,0,4,-5,0,0,0,5,0,0,5,0,2,0,0,-5,0,3,0,5,0,1,0]}' />
  <Block id="sunnyevolution:reactor_stabilizer[facing=west]" x="5" y="0" z="0" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_stabilizer[facing=east]" x="-5" y="0" z="0" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_stabilizer[facing=north]" x="0" y="0" z="5" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_stabilizer[facing=south]" x="0" y="0" z="-5" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_field_injector[facing=down]" x="0" y="5" z="0" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <IsometricCamera yaw="200" pitch="20" />
</GameScene>

## Estados

| Estado | Significado |
|---|---|
| Inválido | la [estructura](reactor-parts.md) es incorrecta |
| Frío | apagado, seguro para añadir o quitar [combustible](reactor-fuel.md) |
| Calentando | cargando el campo y calentándose |
| En marcha | generando energía |
| Deteniéndose | apagándose |
| Enfriando | apagado pero aún caliente |
| Sin remedio | fusión del núcleo, mira [Fusión del núcleo](reactor-meltdown.md) |

## Uso

1. Construye la [estructura](reactor-parts.md) y añade [combustible](reactor-fuel.md) en frío.
2. Pulsa **Cargar**. Da energía a los inyectores de campo hasta que el campo y la saturación estén al menos a medias y la
   temperatura llegue a 2.000.
3. Pulsa **Activar**. Saca energía por los estabilizadores.
4. Lee [Funcionamiento seguro](reactor-safety.md).
5. Pulsa **Apagar** al terminar y espera a que se enfríe.

El interruptor de *seguro de fallos* apaga el reactor por sí solo cuando funciona por debajo de 2.500 grados con la
saturación casi llena.

<RecipeFor id="sunnyevolution:stellar_reactor_core" />
