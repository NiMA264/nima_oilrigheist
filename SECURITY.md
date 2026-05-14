# SECURITY.md

## Security-Modell
NiMa OilRigheist folgt dem Grundsatz:
**Der Client ist nicht vertrauenswuerdig.**

Alle spielentscheidenden Entscheidungen (State, Rewards, Validierung) werden serverseitig getroffen.

## Trust Boundary
- Client darf nur Interaktionsabsicht senden.
- Server validiert Zustand, Distanz, Eingaben und Timing.
- Clientseitige Daten gelten nie als autoritativ.
- Resource-Start ist an den erwarteten Ordnernamen `nima_oilrigheist` gebunden.

## Abgesicherte Events
- Das Sync-Verhalten wird serverseitig geprueft.
- Ungueltige oder unpassende Sync-Aufrufe werden blockiert und geloggt.
- Heist-relevante Aktionen laufen nur in erlaubten Zustaenden.

Hinweis:
- Eventnamen nicht umbenennen, wenn ihr keine vollstaendige Code-Review mit Regression-Tests macht.

## Rate-Limits
- Kritische Eventpfade sind gegen Spam/Race-Conditions begrenzt.
- Wiederholte Schnellaufrufe werden verworfen und protokolliert.

## State-Machine
- Der Heist folgt einer serverseitigen State-Machine.
- Unerlaubte State-Uebergaenge werden verhindert.
- Admin-Reset setzt in einen definierten sicheren Ausgangszustand.

## Reward-Idempotenz
- Rewards sind serverautoritativ.
- Pro erlaubter Loot-Aktion wird nur einmal ausgezahlt.
- Doppelclaim/Replay-Versuche werden blockiert.

## Webhook / Secret Handling
- Webhook wird ausschliesslich ueber Convar gesetzt:
  - `nima_oilrig_webhook`
- Beispiel:
  - `set nima_oilrig_webhook \"https://discord.com/api/webhooks/...\"`
- Keine Secrets in Git committen.
- Empfohlen: Webhook mit minimalen Kanalrechten betreiben.
- Bei Leak sofort rotieren (neue URL erzeugen).
- Es gibt kein Discord-Gating, keinen Auth-Service und keine Lizenzpruefung.

## Release Control
- Optionaler GitHub-Update-Check ueber `Config['UpdateCheck']`.
- Warnungen bei neuer Version oder nicht erreichbarer Update-URL.
- Keine blockierende Abhaengigkeit und kein Auto-Update.

## Logging und Datenschutz
- Strukturierte Logs fuer Security/Audit und Betriebstransparenz.
- Logs koennen Spielerkennungen enthalten (betriebsnotwendig fuer Abuse-Analyse).
- Betreiberverantwortung:
  - Zugriff auf Logs beschraenken.
  - Aufbewahrungsdauer begrenzen.
  - Nur notwendige Moderations-/Security-Daten speichern.

## Bekannte Limits
- Absolute Sicherheit gegen alle Mod-Menues ist nicht realistisch.
- Security senkt Risiko stark, ersetzt aber kein Server-Monitoring.
- Falsch konfigurierte Items/Framework-Adapter koennen Fehlverhalten erzeugen.
- Externe Dispatch/Inventory-Resourcen bleiben eigene Angriffsoberflaechen.

## Responsible Disclosure
Sicherheitsmeldungen bitte verantwortungsvoll ueber Discord:
- Kontakt: `nima_61161`
- Invite: [https://discord.gg/aevtyT7h2N](https://discord.gg/aevtyT7h2N)
