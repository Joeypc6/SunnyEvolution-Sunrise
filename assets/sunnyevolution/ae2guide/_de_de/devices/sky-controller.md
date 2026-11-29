---
navigation:
  title: Himmelssteuerung
  parent: devices/index.md
  position: 6
  icon: sunnyevolution:sky_controller
categories:
- devices
item_ids:
- sunnyevolution:sky_controller
---

# Himmelssteuerung

Ändert das Wetter und überspringt Zeit. Sie läuft mit gespeicherter Energie: **8.000.000 E**, sie nimmt 4.000.000 E pro Tick an.

## Wetter

* **Klarer Himmel:** 256.000 E. Funktioniert nur bei Regen.
* **Regen:** 256.000 E. Funktioniert nur bei klarem Wetter.
* **Sturm:** 384.000 E.
* Eine Lichtshow von etwa 11 Sekunden läuft, dann ändert sich das Wetter.

## Zeit

* Wähle **Sonnenaufgang, Mittag, Sonnenuntergang, Mondaufgang, Mitternacht oder Monduntergang** oder **24 Stunden überspringen**.
* Nach kurzer Anlaufzeit läuft die Zeit schnell, höchstens mit dem 51-fachen Tempo, für **320 E pro übersprungenem Tick**.
* **Stopp** beendet einen Sprung vorzeitig. Nur die Weltuhr bewegt sich: Pflanzen und Öfen bekommen keine zusätzliche Zeit.

Es läuft immer nur eine Aktion. Versuchst du eine weitere, oder fehlt Energie, bekommst du eine Nachricht im Chat.

## Redstone

Öffne das Redstone-Fenster und wähle eine der 10 Aktionen. Ein neues Redstone-Signal startet sie. Bei *24 Stunden überspringen*
beendet das Wegnehmen des Signals den Sprung.

<RecipeFor id="sunnyevolution:sky_controller" />
