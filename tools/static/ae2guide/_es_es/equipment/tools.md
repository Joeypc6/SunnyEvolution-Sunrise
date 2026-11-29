---
navigation:
  title: Herramientas y espada
  parent: equipment/index.md
  position: 2
  icon: sunnyevolution:corona_pickaxe
categories:
- equipment
item_ids:
- sunnyevolution:corona_pickaxe
- sunnyevolution:radiant_pickaxe
- sunnyevolution:eclipse_pickaxe
- sunnyevolution:corona_shovel
- sunnyevolution:radiant_shovel
- sunnyevolution:eclipse_shovel
- sunnyevolution:corona_axe
- sunnyevolution:radiant_axe
- sunnyevolution:eclipse_axe
- sunnyevolution:corona_hoe
- sunnyevolution:radiant_hoe
- sunnyevolution:eclipse_hoe
- sunnyevolution:corona_sword
- sunnyevolution:radiant_sword
- sunnyevolution:eclipse_sword
---

# Herramientas y espada

Pico, pala, hacha, azada y espada, en corona, radiante y eclipse.

<Row>
<ItemImage id="sunnyevolution:corona_pickaxe" scale="2" />
<ItemImage id="sunnyevolution:radiant_sword" scale="2" />
<ItemImage id="sunnyevolution:eclipse_axe" scale="2" />
</Row>

Fusiónalas a partir de la herramienta de vanilla del mismo tipo; sus encantamientos se conservan.

## Minado

* Cada bloque roto cuesta 256 E. Por debajo de eso la herramienta mina a velocidad de mano.
* La velocidad sube con los [módulos de velocidad](../modules/tool-modules.md).
* Un **módulo de área** mina un cuadrado de bloques a la vez (de un bloque de profundidad). La pantalla de configuración fija el tamaño.
  El *modo seguro de área* se niega a minar si el área contiene un cofre o una máquina.
* La azada ara un cuadrado de suelo y rellena huecos con tierra de tu inventario.
* El hacha tiene modos árbol y bosque gracias a un módulo de tala de árboles.

## Combate

Solo la espada y el bastón gastan energía por golpe (1.024 E por punto de daño). Los módulos de daño lo aumentan, pero solo
mientras el objeto tenga energía suficiente. Con un módulo de área, un golpe a plena fuerza también alcanza a los mobs alrededor del objetivo.

Un servidor puede hacer que algunos bloques exijan una herramienta radiante o eclipse rellenando las etiquetas de bloque `needs_*_tool` del mod.

<RecipeFor id="sunnyevolution:corona_pickaxe" />
