---
navigation:
  title: Controlador del cielo
  parent: devices/index.md
  position: 6
  icon: sunnyevolution:sky_controller
categories:
- devices
item_ids:
- sunnyevolution:sky_controller
---

# Controlador del cielo

Cambia el clima y salta el tiempo. Funciona con energía almacenada: **8.000.000 E**, y acepta 4.000.000 E por tick.

## Clima

* **Cielo despejado:** 256.000 E. Solo funciona mientras llueve.
* **Lluvia:** 256.000 E. Solo funciona con cielo despejado.
* **Tormenta:** 384.000 E.
* Se reproduce un espectáculo de luz de unos 11 segundos y después cambia el clima.

## Tiempo

* Elige **Amanecer, Mediodía, Atardecer, Salida de la luna, Medianoche o Puesta de la luna**, o **Saltar 24 horas**.
* Tras un breve arranque, el tiempo corre rápido, como máximo 51 veces la velocidad normal, por **320 E por tick saltado**.
* **Detener** termina un salto antes de tiempo. Solo avanza el reloj del mundo: los cultivos y los hornos no reciben tiempo extra.

Solo se ejecuta una acción a la vez. Si intentas otra, o te falta energía, recibes un mensaje en el chat.

## Redstone

Abre el panel de redstone y elige una de las 10 acciones. Una nueva señal de redstone la inicia. En *Saltar 24 horas*,
quitar la señal detiene el salto.

<RecipeFor id="sunnyevolution:sky_controller" />
