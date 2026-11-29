---
navigation:
  title: Nodes
  parent: energy/index.md
  position: 4
  icon: sunnyevolution:corona_relay_node
categories:
- energy
---

# Nodes

Floating crystals that pass energy to each other with no cables. There are three kinds, in solarium, corona and
radiant tiers.

| Kind | Job |
|---|---|
| [Relay node](relay-nodes.md) | joins other nodes into a network |
| [IO node](io-nodes.md) | attaches to one machine and feeds it or drains it |
| [Wireless node](wireless-nodes.md) | beams energy to many machines at a distance |

Connect nodes with the [node linker](node-linker.md).

## Numbers per tier

| | Solarium | Corona | Radiant |
|---|---|---|---|
| Buffer (E) | 4 million | 16 million | 64 million |
| Link range (blocks) | 32 | 64 | 127 |
| Node links: relay | 8 | 16 | 32 |
| Node links: IO | 2 | 3 | 4 |
| Node links: wireless | 4 | 8 | 16 |
| Machines per wireless node | 16 | 32 | 64 |
| Energy per machine link per tick | 32,000 | 128,000 | 512,000 |

## How the network behaves

Every node tries to match fill levels with its neighbours, so energy flows from fuller nodes to emptier ones and the
whole network settles at one percentage. Nodes of different tiers balance by percentage, not by amount.

Looking at a node shows its charge and link count.

A node keeps its stored energy and its mode when you break and carry it, but **loses its links**.
