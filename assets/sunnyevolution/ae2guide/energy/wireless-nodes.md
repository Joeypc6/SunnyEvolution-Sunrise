---
navigation:
  title: Wireless nodes
  parent: energy/nodes.md
  position: 3
  icon: sunnyevolution:corona_wireless_node
categories:
- energy
item_ids:
- sunnyevolution:solarium_wireless_node
- sunnyevolution:corona_wireless_node
- sunnyevolution:radiant_wireless_node
---

# Wireless nodes

A relay that can also reach out to machines without cables. Link a machine face to it with the
[node linker](node-linker.md).

* Sneak and right-click to switch between **output** (default, feeds machines) and **input** (collects from them).
* A machine link is refused if the machine is more than 128 blocks away on any axis.
* A machine whose face holds no energy store cannot be linked.
* Links that move nothing are checked less often, so a very idle link may react a moment late.

Capacity and link limits are in [Nodes](nodes.md).

<RecipeFor id="sunnyevolution:corona_wireless_node" />
