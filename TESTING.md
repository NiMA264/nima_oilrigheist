# NiMa OilRigheist - Testing & Regression Checklist

## Scope
Manuelle Testmatrix für:
- Installation/Start
- ESX/QB Kompatibilität
- Gameplay-Flow
- Security/Abuse
- Performance-Verhalten
- Admin-Transparenz
- Config-Validierung
- Restart-Verhalten

## Voraussetzungen
- Server mit `ox_inventory` oder kompatiblem Item-System.
- Resource korrekt eingebunden.
- Benötigte Items vorhanden (`hack_usb`, Reward-Items).
- Optional ACE für Admin-Commands:
  - `add_ace group.admin command.nimaoilrig allow`
- Optional Webhook:
  - `setr nima_oilrig_webhook "<url>"`

---

## Testmatrix

### T01 - Installation/Start
- Ziel: Resource startet fehlerfrei und registriert Events/Commands.
- Schritte:
  1. Server starten.
  2. Resource laden (`ensure`).
  3. Server-Konsole auf `config_validation` Logs prüfen.
- Erwartetes Ergebnis:
  - Keine Lua-Errors.
  - `config_validation result ...` erscheint.
  - Resource bleibt aktiv.

### T02 - ESX Kompatibilität (Startpfad)
- Ziel: ESX-Framework-Pfad funktioniert.
- Schritte:
  1. `Config['OilRigHeist']['framework']['name'] = 'ESX'`.
  2. Heist normal starten.
  3. Police/Item/Reward prüfen.
- Erwartetes Ergebnis:
  - Heist startbar.
  - Police-Check, Item-Check und Reward funktionieren.

### T03 - QB Kompatibilität (Startpfad)
- Ziel: QB-Framework-Pfad funktioniert.
- Schritte:
  1. `Config['OilRigHeist']['framework']['name'] = 'QB'`.
  2. Heist normal starten.
  3. Police/Item/Reward prüfen.
- Erwartetes Ergebnis:
  - Heist startbar.
  - Police-Check, Item-Check und Reward funktionieren.

### T04 - Normaler Heist-Flow
- Ziel: Standardablauf bleibt intakt.
- Schritte:
  1. Crew am Start-NPC sammeln.
  2. Heist starten.
  3. Zur Oil Rig fahren.
  4. Laptop hacken.
  5. Crates looten.
- Erwartetes Ergebnis:
  - Blip, Guards, Crate-Sync und Laptop-Sync korrekt.
  - Keine unerwarteten Blockierungen.

### T05 - Hack Erfolg
- Ziel: Erfolgreicher Hack schaltet Looting frei.
- Schritte:
  1. Laptop-Interaktion starten.
  2. Minigame erfolgreich abschließen.
- Erwartetes Ergebnis:
  - State wechselt auf `LOOTING`.
  - `hack_success`/`state_change` Log sichtbar.
  - Crates sind lootbar.

### T06 - Hack Fehler
- Ziel: Fehlgeschlagener Hack setzt Ablauf robust zurück.
- Schritte:
  1. Laptop-Interaktion starten.
  2. Minigame absichtlich scheitern.
- Erwartetes Ergebnis:
  - State zurück auf `STARTING`.
  - `hack_failed`/`state_change` Log sichtbar.
  - Laptop wieder verfügbar.

### T07 - Crate-Looting
- Ziel: Looting-Interaktion funktioniert in Nähe.
- Schritte:
  1. Nach erfolgreichem Hack an Crate stellen.
  2. E drücken, Looting abschließen.
- Erwartetes Ergebnis:
  - Animation + Timer laufen.
  - Crate wird entfernt/synchronisiert.
  - `crate_looted` Log erscheint.

### T08 - Reward-Idempotenz (gleiche Crate)
- Ziel: Pro Crate nur einmal Reward.
- Schritte:
  1. Eine Crate looten.
  2. Wiederholt versuchen, dieselbe Crate nochmal zu triggern.
- Erwartetes Ergebnis:
  - Zweiter Reward wird blockiert.
  - `reward_blocked` oder `blocked_action` Log sichtbar.

### T09 - Sync-Event-Blockierung (invalid type)
- Ziel: Ungültige Sync-Typen werden geblockt.
- Schritte:
  1. Testclient triggert `oilrig:server:sync` mit ungültigem Typ.
- Erwartetes Ergebnis:
  - Keine Client-Sync-Auswirkung.
  - `sync_blocked` Log mit `invalid_sync_type`.

### T10 - Rate-Limit sync
- Ziel: Sync-Spam wird begrenzt.
- Schritte:
  1. `oilrig:server:sync` mehrfach schnell hintereinander triggern.
- Erwartetes Ergebnis:
  - Überschüssige Calls werden geblockt.
  - `sync_blocked` mit `rate_limited`.

### T11 - Rate-Limit rewardItem
- Ziel: Reward-Spam wird begrenzt.
- Schritte:
  1. `oilrig:server:rewardItem` schnell mehrfach triggern.
- Erwartetes Ergebnis:
  - Nur legitime Requests zählen.
  - Weitere Requests werden geblockt (`reward_blocked`).

### T12 - Rate-Limit hackResult
- Ziel: HackResult-Spam wird begrenzt.
- Schritte:
  1. `oilrig:server:hackResult` schnell mehrfach triggern.
- Erwartetes Ergebnis:
  - Überzählige Calls werden geblockt (`blocked_action` rate_limited).

### T13 - Rate-Limit policeAlert
- Ziel: Police-Alert-Spam wird begrenzt.
- Schritte:
  1. `oilrig:server:policeAlert` mehrfach in kurzer Zeit triggern.
- Erwartetes Ergebnis:
  - Nur initialer Alert läuft durch.
  - Weitere werden rate-limited geblockt.

### T14 - Police-Dispatch normal
- Ziel: Normale Dispatch-Auslösung funktioniert weiterhin.
- Schritte:
  1. Heist normal starten, Trigger `policeAlert` im Flow abwarten.
  2. Als Cop online sein.
- Erwartetes Ergebnis:
  - Cop erhält Alert + Blip.
  - `police_alert` Log sichtbar.

### T15 - Admin Command /nimaoilrig_status
- Ziel: Status-Transparenz für Admin.
- Schritte:
  1. Als ACE-berechtigter User Command ausführen.
  2. Als unberechtigter User erneut testen.
- Erwartetes Ergebnis:
  - Berechtigt: Statusmeldung mit Config/State/Session/Crew/Hack/Looted.
  - Unberechtigt: Blockierung (`blocked_action`, forbidden).

### T16 - Admin Command /nimaoilrig_reset
- Ziel: Sauberer Reset ohne Script-Neustart.
- Schritte:
  1. Aktiven Heist starten.
  2. `/nimaoilrig_reset` ausführen.
- Erwartetes Ergebnis:
  - Clients erhalten `resetCrates`.
  - Session wird gelöscht.
  - `reset` Log erscheint.

### T17 - Config-Validator (kritischer Fehler)
- Ziel: Invalid Config blockiert Heist-Start, ohne Resource-Crash.
- Schritte:
  1. Kritischen Wert ungültig machen (z. B. `middleArea` entfernen).
  2. Resource neu starten.
  3. Heist starten versuchen.
- Erwartetes Ergebnis:
  - `config_error` Logs sichtbar.
  - Heist-Start blockiert.
  - Resource bleibt geladen.

### T18 - Config-Validator (Warnungen)
- Ziel: Warnungen korrekt ausgeben, aber Heist nicht blockieren.
- Schritte:
  1. Webhook nicht setzen.
  2. Ungewöhnliche Werte (z. B. sehr hoher Cooldown) konfigurieren.
  3. Resource neu starten.
- Erwartetes Ergebnis:
  - `config_warn` Logs sichtbar.
  - Heist weiterhin startbar, falls keine Errors.

### T19 - Resource-Restart während Session
- Ziel: Stabilität bei Restart.
- Schritte:
  1. Heist aktiv laufen lassen.
  2. Resource neu starten.
  3. Heist erneut starten.
- Erwartetes Ergebnis:
  - Keine hängenden alten Sessions.
  - Neuer Heist normal möglich.

---

## Exploit-/Abuse-Tests

### E01 - rewardItem ohne Session
- Ziel: Event ohne aktive Session blocken.
- Schritte:
  1. `oilrig:server:rewardItem` triggern, ohne Heist zu starten.
- Erwartetes Ergebnis:
  - Blockierung + Log (`reward_blocked`/`blocked_action`).

### E02 - rewardItem mit falscher crateId
- Ziel: Ungültige crateId blocken.
- Schritte:
  1. Reward mit nicht existierender `crateId` senden.
- Erwartetes Ergebnis:
  - Blockierung (`invalid_crate_id`), kein Item.

### E03 - rewardItem mehrfach gleiche Crate
- Ziel: Doppel-Reward verhindern.
- Schritte:
  1. Gleiche Crate mehrfach looten/reward triggern.
- Erwartetes Ergebnis:
  - Maximal ein Reward pro Crate.
  - Folgende Versuche geblockt.

### E04 - sync mit ungültigem Typ
- Ziel: Unzulässige Sync-Aktionen verhindern.
- Schritte:
  1. `oilrig:server:sync` mit fremdem Typ triggern.
- Erwartetes Ergebnis:
  - Blockierung, kein Broadcast.

### E05 - policeAlert Spam
- Ziel: Dispatch-Spam verhindern.
- Schritte:
  1. `oilrig:server:policeAlert` schnell mehrfach triggern.
- Erwartetes Ergebnis:
  - Rate-Limit greift, nur legitime Auslösung.

### E06 - hackResult von Nicht-Owner
- Ziel: Session-Fremdzugriffe verhindern.
- Schritte:
  1. Zweiter Spieler triggert `hackResult` für fremde Session.
- Erwartetes Ergebnis:
  - Blockierung (`forbidden`), kein State-Wechsel.

---

## Live Runtime-Checklist (Betrieb)

1. `config_validation result` nach jedem Deploy prüfen.
2. `config_error` sofort als Blocker behandeln.
3. `config_warn` regelmäßig reviewen (Webhook/Cooldown/Police-Werte).
4. `sync_blocked` / `reward_blocked` Raten beobachten (Exploit-Indikator).
5. `session_start -> hack_success/hack_failed -> crate_looted -> finish/reset` Sequenzen stichprobenartig prüfen.
6. Admin-ACE `command.nimaoilrig` auf korrekte Gruppen begrenzen.
7. Nach Server-Restarts ersten Heist manuell smoke-testen.

---

## Testprotokoll (Template)

Für jeden Testlauf dokumentieren:
- Datum/Uhrzeit:
- Framework (ESX/QB):
- Build/Commit:
- Testfall-ID:
- Ergebnis (PASS/FAIL):
- Beobachtete Logs:
- Abweichungen:
