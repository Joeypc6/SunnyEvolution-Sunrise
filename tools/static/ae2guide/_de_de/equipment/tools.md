---
navigation:
  title: Werkzeuge und Schwert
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

# Werkzeuge und Schwert

Spitzhacke, Schaufel, Axt, Hacke und Schwert in Korona, Strahlend und Eklipse.

<Row>
<ItemImage id="sunnyevolution:corona_pickaxe" scale="2" />
<ItemImage id="sunnyevolution:radiant_sword" scale="2" />
<ItemImage id="sunnyevolution:eclipse_axe" scale="2" />
</Row>

Fusioniere sie aus dem Vanilla-Werkzeug derselben Art; dessen Verzauberungen bleiben erhalten.

## Abbauen

* Jeder abgebaute Block kostet 256 E. Darunter baut das Werkzeug mit Handtempo ab.
* Das Tempo steigt mit [Geschwindigkeitsmodulen](../modules/tool-modules.md).
* Ein **Bereichsmodul** baut ein Quadrat aus Blöcken auf einmal ab (einen Block tief). Der Konfigurationsbildschirm legt die Größe fest.
  Der *AoE-Schutzmodus* weigert sich ganz abzubauen, wenn der Bereich eine Truhe oder Maschine enthält.
* Die Hacke bearbeitet ein Quadrat Boden und füllt Lücken mit Erde aus deinem Inventar.
* Die Axt hat Baum- und Waldmodi durch ein Baumernte-Modul.

## Kämpfen

Nur Schwert und Stab verbrauchen Energie pro Treffer (1.024 E pro Schadenspunkt). Schadensmodule erhöhen das, aber nur,
solange der Gegenstand genug Energie hält. Mit einem Bereichsmodul trifft ein voller Schwung auch Mobs rund um das Ziel.

Ein Server kann manche Blöcke ein Strahlendes oder Eklipse-Werkzeug verlangen lassen, indem er die `needs_*_tool`-Blocktags der Mod füllt.

<RecipeFor id="sunnyevolution:corona_pickaxe" />
