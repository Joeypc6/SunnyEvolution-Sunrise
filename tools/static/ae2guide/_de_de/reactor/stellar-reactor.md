---
navigation:
  title: Sternenreaktor
  parent: reactor/index.md
  position: 1
  icon: sunnyevolution:stellar_reactor_core
categories:
- reactor
item_ids:
- sunnyevolution:stellar_reactor_core
---

# Sternenreaktor

Der <ItemLink id="sunnyevolution:stellar_reactor_core" /> verwandelt Strahlendes Solarium als Brennstoff in Eklipse-Materie und gibt dabei
riesige Mengen Energie ab. Ein Kraftfeld hält die Hitze zurück. **Versagt das Feld, während der
Reaktor heiß ist, explodiert er.**

Ein laufender Reaktor: der Stern in seinem blauen Einschlussfeld, die Feldstrahlen der Stabilisatoren und des Feldinjektors und die Energie, die aus dem Kern in die Stabilisatoren strömt.

<GameScene zoom="2">
  <Block id="sunnyevolution:stellar_reactor_core" x="0" y="0" z="0" entity="sunnyevolution:stellar_reactor_core" nbt='{guide:1,state:"running",temp:7200.5,fuel:4000.5,max_field:100.5,shown_field:85.5,sat:20,max_sat:100,comps:[5,0,0,0,4,-5,0,0,0,5,0,0,5,0,2,0,0,-5,0,3,0,5,0,1,0]}' />
  <Block id="sunnyevolution:reactor_stabilizer[facing=west]" x="5" y="0" z="0" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_stabilizer[facing=east]" x="-5" y="0" z="0" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_stabilizer[facing=north]" x="0" y="0" z="5" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_stabilizer[facing=south]" x="0" y="0" z="-5" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <Block id="sunnyevolution:reactor_field_injector[facing=down]" x="0" y="5" z="0" entity="sunnyevolution:reactor_component" nbt='{guide:1}' />
  <IsometricCamera yaw="200" pitch="20" />
</GameScene>

## Zustände

| Zustand | Bedeutung |
|---|---|
| Ungültig | der [Aufbau](reactor-parts.md) ist falsch |
| Kalt | aus, [Brennstoff](reactor-fuel.md) kann sicher eingelegt oder entnommen werden |
| Aufwärmen | lädt das Feld auf und heizt sich auf |
| Läuft | erzeugt Energie |
| Stoppt | fährt herunter |
| Abkühlen | aus, aber noch heiß |
| Nicht mehr zu retten | Kernschmelze, siehe [Kernschmelze](reactor-meltdown.md) |

## Benutzung

1. Baue den [Aufbau](reactor-parts.md) und lege [Brennstoff](reactor-fuel.md) ein, solange er kalt ist.
2. Drücke **Laden**. Speise Energie in die Feldinjektoren, bis Feld und Sättigung mindestens halb voll sind und die
   Temperatur 2.000 erreicht.
3. Drücke **Aktivieren**. Entnimm Energie über die Stabilisatoren.
4. Lies [Sicherer Betrieb](reactor-safety.md).
5. Drücke **Herunterfahren**, wenn du fertig bist, und warte, bis er abgekühlt ist.

Der Schalter *Ausfallsicherung* fährt den Reaktor selbst herunter, wenn er unter 2.500 Grad mit fast voller
Sättigung läuft.

<RecipeFor id="sunnyevolution:stellar_reactor_core" />
