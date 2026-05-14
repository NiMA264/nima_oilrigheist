# INSTALL.md

## Voraussetzungen
- Laufender FiveM-Server.
- NiMa OilRigheist im Resource-Ordner.
- Resource-Ordnername ist exakt `nima_oilrigheist`.
- Entweder ESX oder QB aktiv.
- Item-Definitionen aus `[items]` verfuegbar.

## 1) ESX Installation
1. In `config.lua` setzen:
   - `Config['OilRigHeist']['framework']['name'] = 'ESX'`
   - `scriptName` auf euren ESX-Ressourcennamen (z. B. `es_extended`).
   - `eventName` nur nutzen, wenn euer Build SharedObject ueber Event liefert.
2. `targetScript` passend setzen (`ox_target`, `qtarget` oder `qb-target`).
3. Resource-Reihenfolge sicherstellen: Framework/Dependencies vor `nima_oilrigheist` starten.

## 2) QB Installation
1. In `config.lua` setzen:
   - `Config['OilRigHeist']['framework']['name'] = 'QB'`
   - `scriptName` auf euren QB-Ressourcennamen (z. B. `qb-core`).
   - `eventName` nur verwenden, falls ihr ein Event-basiertes Shared Object nutzt.
2. `targetScript` passend setzen.
3. Resource-Reihenfolge sicherstellen.

## 3) Items importieren
Importiert die Item-Dateien aus:
- `[items]/items.sql`
- `[items]/items - ox_inventory.lua`
- `[items]/shared.lua`

Hinweis:
- Das Heist-Startitem `hack_usb` muss vorhanden sein.
- Reward-Items aus `Config['OilRigHeist']['crateSettings']['crateItems']` muessen in eurem Item-System existieren.

## 4) Resource starten
In `server.cfg`:
```cfg
ensure nima_oilrigheist
```

## 5) Webhook-Convar setzen
Optional, aber empfohlen fuer Security- und Audit-Logs:
```cfg
set nima_oilrig_webhook "https://discord.com/api/webhooks/..."
```

## 6) GitHub Update-Check konfigurieren
In `config.lua`:
- `Config['UpdateCheck']['Enabled'] = true`
- `Config['UpdateCheck']['CurrentVersion']` setzen (z. B. `1.0.0`)
- `Config['UpdateCheck']['VersionUrl']` auf euer `version.json`
- `Config['UpdateCheck']['ReleaseUrl']` auf eure Releases-Seite

`version.json` Beispiel:
```json
{
  "version": "1.0.0",
  "download": "https://github.com/OWNER/REPO/releases/latest",
  "changelog": "Initial secured NiMa OilRigheist release."
}
```

## 7) ACE Permission setzen
Damit Admin-Commands abgesichert sind:
```cfg
add_ace group.admin command.nimaoilrig allow
```

## 8) Erster Funktionstest
1. Server starten und Konsole auf Fehler pruefen.
2. Pruefen, ob kein Resource-Name-Fehler geloggt wird.
   - Erwartung: kein `Resource folder must be named nima_oilrigheist`
3. Pruefen, ob Update-Check geloggt wurde (`update_check ok` oder Warnung).
2. Pruefen, ob Config-Validierung ohne harte Fehler durchlaeuft.
3. Mit Testspielern Start pruefen:
   - Police-Check
   - Item-Check (`hack_usb`)
   - Start/Cooldown
4. Admin-Commands testen:
   - `/nimaoilrig_status`
   - `/nimaoilrig_reset`
5. Danach komplette Testmatrix in `TESTING.md` ausfuehren.

## 9) Scope-Hinweis
- Kein Discord-Gating, kein Auth-Service, keine Lizenzpruefung.
