# NiMa OilRigheist

NiMa OilRigheist ist eine FiveM-Heist-Resource fuer GTA V mit ESX- und QB-Unterstuetzung. Der Ablauf ist serverseitig abgesichert und fuer produktive Roleplay-Server ausgelegt.

## Features
- Oil-Rig Heist Gameplay mit Guards, Laptop-Hack und Crate-Loot.
- Framework-Support fuer `ESX` und `QB`.
- Dispatch-Integration (`default`, `cd_dispatch`, `qs-dispatch`, `ps-dispatch`, `rcore_dispatch`).
- Security-Hardening:
  - Pflicht-Ordnername: `nima_oilrigheist`
  - Webhook per Convar `nima_oilrig_webhook`
  - GitHub Release-Control via Update-Check (`Config['UpdateCheck']`)
  - serverseitige Heist-State-Machine
  - abgesichertes Sync-Event
  - serverautoritatives Reward-System
  - Input-Validatoren
  - Rate-Limits
  - Config-Validator
  - strukturierte Logs
  - Admin-Commands `/nimaoilrig_status` und `/nimaoilrig_reset`
  - ACE Permission `command.nimaoilrig`

## Reifegrad
- Version: `1.0.0`
- Stabilitaet: produktionsnah mit Security-Hardening und Regression-Tests.
- Teststatus: `TESTING.md` mit 25 Testfaellen vorhanden.

## Dependencies
- FiveM (fxserver, `cerulean`, `lua54`).
- Framework: `es_extended` oder `qb-core` (je nach Konfiguration).
- Target-System: `ox_target`, `qtarget` oder `qb-target` (ueber `Config['OilRigHeist']['framework']['targetScript']`).
- Item-System/Inventory kompatibel zu den enthaltenen Item-Definitionen.

## Quick Start
1. Resource in euren `resources`-Ordner legen.
2. Ordnernamen pruefen: Resource muss exakt `nima_oilrigheist` heissen.
3. Framework in `config.lua` setzen (`ESX` oder `QB`).
4. Items aus `[items]` importieren.
5. `version.json` im Repo belassen und `Config['UpdateCheck']` pruefen.
6. Webhook-Convar setzen (optional, empfohlen):
   - `set nima_oilrig_webhook "<discord_webhook_url>"`
7. ACE fuer Admin-Commands setzen:
   - `add_ace group.admin command.nimaoilrig allow`
8. In `server.cfg` starten:
   - `ensure nima_oilrigheist`
9. Funktionstest gemaess `TESTING.md` durchfuehren.

## Update Check
- Beim Start wird optional `Config['UpdateCheck']['VersionUrl']` abgefragt.
- Ergebnis:
  - `update_check ok`, wenn Version aktuell ist.
  - `update_available`, wenn GitHub eine neuere Version meldet.
  - Warnung bei nicht erreichbarer URL, aber ohne Blockade der Resource.
- Kein Auto-Download, kein Auto-Update.

## Hinweis
- Es gibt kein Discord-Gating, keinen Auth-Service und keine Lizenzpruefung.

## Admin Commands
- `/nimaoilrig_status`
  - Zeigt aktuellen Heist-Status, aktive Crates und Cooldown-Infos.
- `/nimaoilrig_reset`
  - Erzwingt Reset auf sicheren Ausgangszustand.
- Permission:
  - `command.nimaoilrig` (ACE-basiert)

## Support
- Author: `NɪMᴀ`
- Discord: `nima_61161`
- Discord Invite: [https://discord.gg/aevtyT7h2N](https://discord.gg/aevtyT7h2N)

Weitere Details:
- Installation: `INSTALL.md`
- Konfiguration: `CONFIG.md`
- Sicherheit: `SECURITY.md`
- Tests: `TESTING.md`
- Aenderungen: `CHANGELOG.md`
