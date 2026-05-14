# CONFIG.md

Diese Datei beschreibt die zentralen Konfigurationsbloecke in `config.lua`.

## Config['Branding']
- `Name`: Anzeigename der Resource.
- `Author`: Autorname.
- `Discord`: Support-Kontakt.
- `Invite`: Discord-Einladungslink.

Zweck:
- Wird in Logs, Notifications und Dispatch-Texten verwendet.

## Config['Security']
- `EnableValidation` (bool): Aktiviert serverseitige Config-Checks beim Start.
- `Debug` (bool): Steuert zusaetzliche Debug-Ausgaben.

Empfehlung:
- `EnableValidation = true` in Produktion lassen.

## Config['UpdateCheck']
- `Enabled` (bool): Aktiviert/deaktiviert den Update-Check beim Resource-Start.
- `CurrentVersion` (string): Lokal eingesetzte Version.
- `VersionUrl` (string): URL zur `version.json` (z. B. GitHub raw).
- `ReleaseUrl` (string): Releases-Seite fuer Update-Hinweise.

Verhalten:
- Bei neuer Remote-Version: Warn-Log mit aktueller und neuer Version.
- Bei gleicher Version: OK-Log.
- Bei Fehler/Timeout: Warnung, kein Start-Block.
- Kein Auto-Download und kein Auto-Update.

## Config['OilRigHeist']
### framework
- `name`: `ESX` oder `QB`.
- `scriptName`: Resource-Name des Frameworks (z. B. `es_extended`, `qb-core`).
- `eventName`: Optionales Shared-Object Event.
- `targetScript`: `ox_target`, `qtarget` oder `qb-target`.

### Kernparameter
- `dispatch`: Dispatch-Modus (`default`, `cd_dispatch`, `qs-dispatch`, `ps-dispatch`, `rcore_dispatch`).
- `requiredPoliceCount`: Mindestanzahl Polizeijobs.
- `dispatchJobs`: Jobs, die Alerts erhalten.
- `requiredItems`: Startitems (Reihenfolge beibehalten).
- `nextRob`: Cooldown in Sekunden.
- `requiredPlayersForHeist`: Mindestanzahl Spieler fuer Start.

### crateSettings
- `crateCount`: Anzahl zufaellig gewaehlter Crates pro Run.
- `crateItems`: Reward-Pool mit Itemname, Anzahlfunktion und Chance.
- `lootTime`: Lootdauer in Sekunden.

## Config['OilRigSetup']
- `middleArea`: Zentrum der Heist-Zone.
- `guards.peds`: Guard-Spawns (coords, heading, model).
- `guards.weapons`: Erlaubte Guard-Waffenliste.
- `crates`: Moegliche Crate-Spawns.
- `laptop`: Laptop-Position fuer Hack.

## Strings
`Strings` steuert sichtbare Texte:
- Cooldown/Fehlermeldungen
- Target-Labels
- Minigame-UI

Best Practice:
- Texte konsistent halten und Sprachmix vermeiden.

## version.json
Pfad im Repo: `version.json`

Erwartetes Format:
```json
{
  "version": "1.0.0",
  "download": "https://github.com/OWNER/REPO/releases/latest",
  "changelog": "Initial secured NiMa OilRigheist release."
}
```

## Rewards
Rewards werden aus `Config['OilRigHeist']['crateSettings']['crateItems']` gezogen.

Wichtige Punkte:
- `itemName` muss im Item-System existieren.
- `itemCount` kann fixe Zahl oder Funktion sein.
- `chance` steuert Zieh-Wahrscheinlichkeit.
- Reward-Vergabe ist serverautoritativ und gegen Doppelclaim abgesichert.

## Guards
- Anzahl, Position und Ausruestung ueber `Config['OilRigSetup']['guards']` steuern.
- Hoehere Guard-Dichte erhoeht Serverlast und Schwierigkeit.

## Dispatch
Auswahl ueber `Config['OilRigHeist']['dispatch']`.

Praxis:
- `default` fuer minimalen Setup.
- Externe Dispatch-Systeme nur aktivieren, wenn die jeweilige Resource laeuft.

## Webhook
- Ausschliesslich ueber Convar:
  - `set nima_oilrig_webhook "..."`
- Keine URL im Code hardcoden.
- Discord-Embeds werden mit Level-Farben und Standardfeldern erzeugt.
- Leere Werte werden als `N/A` ausgegeben.

## Runtime-Hinweis
- Der Resource-Ordnername muss exakt `nima_oilrigheist` sein.
- Bei abweichendem Namen wird der Heist-Start aus Sicherheitsgruenden blockiert.

## Typische Anpassungen
1. Framework wechseln (`ESX`/`QB`).
2. Polizeianforderung (`requiredPoliceCount`) an Servergroesse anpassen.
3. Cooldown (`nextRob`) an Economy-Rhythmus anpassen.
4. Reward-Chancen und Itemmengen serveroekonomisch balancieren.
5. Guard-Waffen/Anzahl fuer Schwierigkeit justieren.
6. Dispatch-Jobs an eure Jobnamen anpassen.
7. Branding/Strings lokalisieren.
8. `Config['UpdateCheck']` auf euer echtes GitHub-Repo umstellen (`OWNER/REPO` ersetzen).
