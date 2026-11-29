---
navigation:
  title: Generador de combustión
  parent: machines/index.md
  position: 1
  icon: sunnyevolution:combustion_generator
categories:
- machines
item_ids:
- sunnyevolution:combustion_generator
---

# Generador de combustión

Quema cualquier combustible de horno y lo convierte en energía. Tiene tres ranuras de combustible y una ranura de carga que rellena un objeto.

Empuja hasta 32.000 E por tick a cada máquina o cable vecino, y guarda 100.000 E.

## Modos

Pulsa el botón de modo para cambiar velocidad por eficiencia.

| Modo | Salida (E/tick) | Eficiencia |
|---|---|---|
| Eco Plus | 5 | 500 % |
| Eco | 20 | 150 % |
| Normal | 40 | 100 % |
| Rendimiento | 80 | 80 % |
| Rendimiento Plus | 300 | 50 % |

Un trozo de carbón en modo Normal da 16.000 E en 20 segundos.

Cuando el búfer interno pasa del 75 % de llenado, la salida baja poco a poco, y se detiene al llenarse. Un botón de redstone elige
siempre activo, activo con señal o activo sin señal.

<RecipeFor id="sunnyevolution:combustion_generator" />
