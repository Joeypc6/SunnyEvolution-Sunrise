---
navigation:
  title: Reaktoraufbau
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

# Reaktoraufbau

Vier <ItemLink id="sunnyevolution:reactor_stabilizer" />-Blöcke bilden in einer Ebene ein „+“ um den Kern. Ein oder zwei
<ItemLink id="sunnyevolution:reactor_field_injector" />-Blöcke sitzen auf der Achse durch den Kern, darüber und darunter.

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

* Jedes Teil muss **dem Kern zugewandt** sein.
* Jedes sitzt **4 bis 7 Blöcke** vom Kern entfernt, in gerader Linie. Alles Näherliegende wird ignoriert.
* Stabilisatoren geben Energie über ihre **Rückseite** ab. Setze hinter jeden ein Kabel oder einen Pylon.
* Feldinjektoren nehmen Energie über ihre Rückseite auf. Das speist das Einschlussfeld.
* Die Explosionsresistenz dieser Teile ist sehr hoch.

Jeder Stabilisator und Injektor kann ein Komparatorsignal geben (Temperatur, Feld, Sättigung oder Brennstoffumwandlung, normal
oder invertiert). Wähle es auf dem Reaktorbildschirm, nachdem du ihn über dieses Teil geöffnet hast.

Ihre Rezepte verwenden diese Teile:

<Row>
<ItemImage id="sunnyevolution:reactor_stabilizer_frame" scale="2" />
<ItemImage id="sunnyevolution:reactor_inner_rotor" scale="2" />
<ItemImage id="sunnyevolution:reactor_outer_rotor" scale="2" />
<ItemImage id="sunnyevolution:reactor_rotor_assembly" scale="2" />
<ItemImage id="sunnyevolution:reactor_focus_ring" scale="2" />
</Row>

<RecipeFor id="sunnyevolution:reactor_stabilizer" />
