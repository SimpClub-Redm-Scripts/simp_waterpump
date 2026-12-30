# simp_waterpump

Trinken und Waschen an den Wasserpumpen in RedM. Wer nah an einer Pumpe steht, bekommt zwei Tasten angezeigt. Beim Trinken und Waschen läuft eine Pump-Animation mit Fortschrittsbalken.

## Voraussetzungen

- RedM-Server mit VORP Core
- `vorp_metabolism` für den Durst

Eine Datenbank ist nicht nötig.

## Installation

1. Den Ordner `simp_waterpump` nach `resources/` kopieren.
2. In der `server.cfg` nach `vorp_metabolism` eintragen:

```cfg
ensure vorp_metabolism
ensure simp_waterpump
```

3. Server neu starten.

## Bedienung

| Taste | Aktion | Wirkung |
|---|---|---|
| G | Pumpen | stillt 25 % Durst |
| E | Waschen | setzt den Sauberkeitswert des Spielers auf 100 |

Ein Vorgang dauert 10 Sekunden. Wer sich mehr als 4 Meter entfernt, bricht ab und bekommt nichts. Vom Pferd aus geht es nicht.

**Zum Waschen:** Das Script setzt die Player-Statebags `Cleanliness` und `cleanliness` auf 100. Eine Wirkung hat das nur mit einem anderen Script, das diesen Wert ausliest. Schmutz an der Spielfigur entfernt simp_waterpump nicht.

## Befehle

Keine.

## Rechte

Keine nötig. Alle Spieler können die Pumpen benutzen.

## Einstellungen (`config.lua`)

| Eintrag | Bedeutung | Standard |
|---|---|---|
| `Config.DrinkKey` | Taste zum Trinken | G |
| `Config.WashKey` | Taste zum Waschen | E |
| `Config.Distance` | Abstand zur Pumpe in Metern | `1.7` |
| `Config.PumpMs` | Dauer in Millisekunden | `10000` |
| `Config.ThirstGain` | Durstwert je Vorgang, 1000 entspricht 100 % | `250` |
| `Config.CleanPerTick` | derzeit ohne Funktion | `8` |
| `Config.Pumps` | Modelle, die als Pumpe zählen | 4 Modelle |

## Lizenz

MIT, siehe [LICENSE](LICENSE). Copyright (c) 2026 MrSlightY
