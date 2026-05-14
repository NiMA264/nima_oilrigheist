# CHANGELOG.md

## [1.0.0] - Phase 10 Release Control & Webhook Embeds

### Resource Name Guard
- Runtime-Pruefung auf exakten Resource-Namen `nima_oilrigheist` hinzugefuegt.
- Bei falschem Ordnernamen wird der Heist-Start blockiert.
- Serverlog:
  - `[NiMa OilRigheist] Resource folder must be named nima_oilrigheist`

### GitHub Update-Check
- Neuer Config-Block `Config['UpdateCheck']` eingefuehrt.
- Startseitiger Check gegen `VersionUrl` via `PerformHttpRequest`.
- Verhalten:
  - `update_available` bei neuer Remote-Version.
  - `update_check ok` bei aktueller Version.
  - Warnung bei nicht erreichbarer/ungueltiger Endpoint-Antwort.
- Kein Auto-Download und kein Auto-Update.

### version.json
- `version.json` im Repo hinzugefuegt.
- Enthaltene Keys:
  - `version`
  - `download`
  - `changelog`

### Discord Webhook Embeds
- `discordLog()` auf strukturierte, professionelle Embeds umgestellt.
- Webhook weiterhin ausschliesslich ueber `GetConvar('nima_oilrig_webhook', '')`.
- Standardfelder:
  - Resource, Version, Event, Level, State, Session ID, Player, Identifier, Reason, Extra Data
- Level-basierte Farben und automatische Level-Ableitung implementiert.
- Leere Werte werden als `N/A` ausgegeben.
- Extra Data wird sicher serialisiert und gekuerzt, um Discord-Limits einzuhalten.

### Documentation
- `README.md`, `INSTALL.md`, `CONFIG.md`, `SECURITY.md` auf Phase 10 aktualisiert.
- Klar dokumentiert:
  - Pflicht-Ordnername
  - Update-Check + `version.json`
  - Webhook-Convar
  - Kein Discord-Gating/Auth-Service/Lizenzpruefung
## [1.0.0] - Phase 9 Documentation

### Branding
- Projektbranding auf **NiMa OilRigheist** konsolidiert.
- Autor- und Support-Metadaten gepflegt (NɪMᴀ, Discord: `nima_61161`).

### Phase 1 - Security Hardening
- Security-Baseline etabliert.
- Webhook-Anbindung ueber Convar `nima_oilrig_webhook` vorgesehen.

### Phase 2 - State-Machine
- Heist-Ablauf ueber serverseitige State-Machine abgesichert.
- Unerlaubte Uebergaenge werden blockiert.

### Phase 3 - Framework Adapter
- Framework-Kompatibilitaet fuer ESX und QB umgesetzt.
- Adapter-Pfade fuer Shared-Object/Core-Initialisierung integriert.

### Phase 4 - Performance
- Ablauf und Sync auf stabile Laufzeit in produktionsnahen Szenarien optimiert.

### Phase 5 - Validation / Rate Limits
- Input-Validierungen erweitert.
- Rate-Limits gegen Spam und wiederholte Abuse-Aufrufe eingefuehrt.

### Phase 6 - Config Validator
- Serverseitiger Config-Validator hinzugefuegt.
- Fehlkonfigurationen werden frueh erkannt und geloggt.

### Phase 7 - Logging / Admin Commands
- Strukturierte Security- und Betriebslogs erweitert.
- Admin-Commands hinzugefuegt:
  - `/nimaoilrig_status`
  - `/nimaoilrig_reset`
- ACE-Rechtepruefung ueber `command.nimaoilrig`.

### Phase 8 - Testing
- `TESTING.md` mit 25 Testfaellen bereitgestellt.
- Regression-Schwerpunkte fuer Security und Gameplay-Flow dokumentiert.

### Phase 9 - Documentation
- Vollstaendiger Dokumentationsblock erstellt:
  - `README.md`
  - `INSTALL.md`
  - `CONFIG.md`
  - `SECURITY.md`
  - `CHANGELOG.md`

