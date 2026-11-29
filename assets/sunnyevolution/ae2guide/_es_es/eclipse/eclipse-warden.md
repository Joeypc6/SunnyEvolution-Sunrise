---
navigation:
  title: Guardián del Eclipse
  parent: eclipse/index.md
  position: 5
  icon: sunnyevolution:eclipse_core
categories:
- eclipse
---

# Guardián del Eclipse

Un jefe alado con 1.000 de salud y un escudo de 16.000 puntos que se recarga en diez segundos mientras viva algún cristal.

El Guardián sobre el [cristal del eclipse](eclipse-crystal.md), a escala:

<GameScene zoom="2">
  <Block id="minecraft:air" x="-8" y="-2" z="-9" />
  <Block id="minecraft:air" x="8" y="-2" z="9" />
  <Block id="minecraft:air" x="-8" y="14" z="9" />
  <Block id="minecraft:air" x="8" y="14" z="-9" />
  <Block id="sunnyevolution:eclipse_crystal_part" x="0" y="-2" z="0" />
  <Block id="sunnyevolution:eclipse_crystal_part" x="0" y="-1" z="0" />
  <Block id="sunnyevolution:eclipse_crystal" x="0" y="0" z="0" entity="sunnyevolution:eclipse_crystal" nbt='{guide:1,warden:1,dx:0.5,dy:6,dz:-0.5}' />
  <Block id="sunnyevolution:eclipse_crystal_part" x="0" y="1" z="0" />
  <Block id="sunnyevolution:eclipse_crystal_part" x="0" y="2" z="0" />
  <IsometricCamera yaw="225" pitch="25" />
</GameScene>

## Fase uno: los cristales

Destruye los 14 [cristales del Guardián](warden-crystals.md). Hasta entonces no se le puede herir.

## Fase dos: el Guardián

* Golpea la **cabeza**. Las otras partes reciben una fracción del daño.
* Hay un enfriamiento entre golpes: golpea con constancia, y un golpe más fuerte tras uno más débil sigue contando.
* Mientras usa un ataque inmune, marcado como "inmune" en la barra, el daño no sirve. Retrocede y espera.
* Vuela a través de los bloques, así que construir muros no lo detendrá.

Sus ataques ignoran la armadura, los escudos y el efecto Resistencia, así que un [módulo de escudo](../modules/shields.md) no
sirve contra ellos. Mira [Ataques del Guardián](warden-attacks.md). Usa [módulos de inmortalidad](../modules/undying.md) y mantén
la distancia con sus alas.

## Recompensa

Suelta un [corazón de draco](../materials/dragon-drops.md) y una lluvia de polvo, y el [cristal](eclipse-crystal.md)
se puede minar.

En dificultad pacífica nunca ataca.
