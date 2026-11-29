---
navigation:
  title: Fusionsinjektoren
  parent: fusion/index.md
  position: 2
  icon: sunnyevolution:corona_fusion_injector
categories:
- fusion
item_ids:
- sunnyevolution:solarium_fusion_injector
- sunnyevolution:corona_fusion_injector
- sunnyevolution:radiant_fusion_injector
- sunnyevolution:eclipse_fusion_injector
---

# Fusionsinjektoren

Sockel, die je eine Zutat halten und Energie für den Vorgang aufnehmen.

Alle vier Stufen können zusammenarbeiten: Hier werten je zwei von jeder Stufe einen Solarium-Injektor zu einem Korona-Injektor auf. Jeder lädt auf und schickt dann seinen Gegenstand in den Kern.

<GameScene zoom="3">
  <Block id="sunnyevolution:fusion_core" x="0" y="0" z="0" entity="sunnyevolution:fusion_core" nbt='{guide:1,catalyst:"sunnyevolution:solarium_fusion_injector",result:"sunnyevolution:corona_fusion_injector"}' />
  <Block id="sunnyevolution:solarium_fusion_injector[facing=west]" x="3" y="0" z="-1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:corona_core",core:[0,0,0]}' />
  <Block id="sunnyevolution:solarium_fusion_injector[facing=west]" x="3" y="0" z="1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"minecraft:diamond",core:[0,0,0]}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=north]" x="-1" y="0" z="3" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"minecraft:diamond",core:[0,0,0]}' />
  <Block id="sunnyevolution:corona_fusion_injector[facing=north]" x="1" y="0" z="3" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_core",core:[0,0,0]}' />
  <Block id="sunnyevolution:radiant_fusion_injector[facing=east]" x="-3" y="0" z="-1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"minecraft:diamond",core:[0,0,0]}' />
  <Block id="sunnyevolution:radiant_fusion_injector[facing=east]" x="-3" y="0" z="1" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_core",core:[0,0,0]}' />
  <Block id="sunnyevolution:eclipse_fusion_injector[facing=south]" x="-1" y="0" z="-3" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"minecraft:diamond",core:[0,0,0]}' />
  <Block id="sunnyevolution:eclipse_fusion_injector[facing=south]" x="1" y="0" z="-3" entity="sunnyevolution:fusion_injector" nbt='{guide:1,item:"sunnyevolution:solarium_block",core:[0,0,0]}' />
  <IsometricCamera yaw="225" pitch="30" />
</GameScene>

| Stufe | Ladezeit | Herstellzeit |
|---|---|---|
| Solarium | 15 s | 15 s |
| Korona | 11 s | 11 s |
| Strahlend | 7 s | 7 s |
| Eklipse | 3 s | 3 s |

Ein Rezept hat auch eine **Mindeststufe**: Jeder Injektor, der etwas hält, muss mindestens diese Stufe haben. Gemischte Stufen
sind erlaubt, aber der langsamste beladene Injektor bestimmt die Herstellzeit.

## Benutzung

* Rechtsklick mit einem Gegenstand legt den ganzen Stapel ein, mit leerer Hand nimmst du ihn zurück.
* Schleichen + Rechtsklick schaltet den **Einzelgegenstand-Modus** um (er nimmt nur einen Gegenstand an).
* Trichter und Rohre können einlegen und entnehmen.
* Platziere ihn so, dass er auf den Kern zeigt.

<RecipeFor id="sunnyevolution:solarium_fusion_injector" />
