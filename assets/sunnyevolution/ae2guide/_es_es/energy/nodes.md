---
navigation:
  title: Nodos
  parent: energy/index.md
  position: 4
  icon: sunnyevolution:corona_relay_node
categories:
- energy
---

# Nodos

Cristales flotantes que se pasan energía sin cables. Hay tres tipos, en los niveles solarium, corona y
radiante.

| Tipo | Función |
|---|---|
| [Nodo repetidor](relay-nodes.md) | une otros nodos en una red |
| [Nodo E/S](io-nodes.md) | se acopla a una máquina y la alimenta o la drena |
| [Nodo inalámbrico](wireless-nodes.md) | envía energía a muchas máquinas a distancia |

Conecta los nodos con el [enlazador de nodos](node-linker.md).

## Cifras por nivel

| | Solarium | Corona | Radiante |
|---|---|---|---|
| Búfer (E) | 4 millones | 16 millones | 64 millones |
| Alcance de enlace (bloques) | 32 | 64 | 127 |
| Enlaces de nodo: repetidor | 8 | 16 | 32 |
| Enlaces de nodo: E/S | 2 | 3 | 4 |
| Enlaces de nodo: inalámbrico | 4 | 8 | 16 |
| Máquinas por nodo inalámbrico | 16 | 32 | 64 |
| Energía por enlace de máquina por tick | 32.000 | 128.000 | 512.000 |

## Cómo se comporta la red

Cada nodo intenta igualar su nivel de carga con el de sus vecinos, así que la energía fluye de los nodos más llenos a los más vacíos y
toda la red se asienta en un mismo porcentaje. Los nodos de distinto nivel se equilibran por porcentaje, no por cantidad.

Al mirar un nodo se ve su carga y su número de enlaces.

Un nodo conserva su energía almacenada y su modo al romperlo y llevarlo, pero **pierde sus enlaces**.
