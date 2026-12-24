# E13 Plugin-Schnittstelle Version 3

Status: gilt. Die Regeln dazu stehen im Index der [CLAUDE.md](../../CLAUDE.md). Ändert [E8](0008-einstellungsfenster.md), [E11](0011-einstellungsfenster-auf-dem-mac.md) und [E12](0012-release-bau.md) dort, wo diese ADR es sagt. Die Schnittstelle selbst beschreiben E42 und `docs/plugins/` von moocp.

## Entscheidung

**Nur Version 3.** `plugin.json` nennt `"apiVersion": 3` und `"tools": true`, alle Feldnamen englisch. Ein Bau für mehrere Versionen ist nicht möglich: moocp startet nur Plugins seiner eigenen Schnittstellenversion. Die Release-Hinweise nennen die nötige moocp-Version, denn unter einem älteren moocp startet das Plugin nicht.

**Das Einstellungsfenster ist die Aktion `fenster`** mit `forAi: true` und dem Text „Einstellungen öffnen“. Das Werkzeug `context_settings` entfällt; die KI öffnet das Fenster mit `context_fenster`, die Lehrkraft mit dem Hauptknopf in moocp. Der KI antwortet moocp mit einem festen Satz, das Plugin nur noch mit Erfolg oder `isError`; der Grund eines Fehlschlags geht in die Fehlerausgabe. Das Öffnen von selbst (keine Einstellungen, einmal je Ausfall, E8) bleibt.

**Ende innerhalb der Frist.** Das Plugin behandelt `notifications/moocp/ende` wie das Ende der Standardeingabe. moocp beendet es drei Sekunden danach hart; ein Fenster bekommt deshalb nach SIGTERM höchstens eine Sekunde bis SIGKILL, sonst stürbe das Plugin zuerst und das Fenster bliebe stehen. `notifications/moocp/profil` bleibt ohne Wirkung: Fenster und Kontextbereich hängen an keinem Instanzprofil.

**Freigaben unverändert.** `/v1/freigabe` mit `ab` bedeutet seit Version 2 dasselbe. Zusatzadressen hat das Plugin keine, die neue Freigabestufe beim Schreiben über sie betrifft es nicht. Eine vom Instanzprofil unabhängige Freigabe bleibt eigenes Vorhaben (#24).

**Keine Angabe `timeout`.** Kein Werkzeug arbeitet fünf Minuten; die Wartezeit auf eine Freigabe zählt nicht mit.

**Ablage, Einstellungen und Passwort bleiben, wo sie sind.** Datenordner, Einstellungen und Geheimnisspeicher von moocp sind ein Angebot. Das Einstellungsfenster läuft als eigener Prozess ohne den Schlüssel des Plugins und auch ohne moocp, und ein Umzug brächte der Lehrkraft nichts außer dem Risiko, Ausstand oder Passwort zu verlieren. E2 und E4 gelten unverändert.

**Hängender Ausstand.** Gibt es die Zieldatei eines Ausstands, der sie anlegen sollte, schon bytegleich, gilt er bei der Wiederholung als gespeichert und wird entfernt. Weicht sie ab, bleibt er stehen; die Lehrkraft entscheidet über eine Aktion ohne `forAi`: bei einer Journaldatei an das vorhandene Journal anhängen, sonst oder stattdessen verwerfen. Verwerfen löscht nicht, sondern verschiebt den Ausstand nach `verworfen/` im Datenordner des Plugins, denn sein Text steht womöglich nirgends sonst. Die KI kann keines von beidem auslösen. Ergänzt [E2](0002-ausstand-bei-nicht-antwortendem-ort.md).

**Zustand in moocp.** Über `/v1/zustand` meldet das Plugin zwei Dinge: dass der Kontextbereich nicht erreichbar ist und wie viele Schreibvorgänge nicht gespeichert sind. Ohne die Meldung wüsste die Lehrkraft nicht, wann sie über einen Ausstand entscheiden muss.

**Keine Plugin-Sitzung.** Das Plugin liest und schreibt nichts in Moodle.

**Ein Archiv je System.** Ein Release trägt `context_<system>_<arch>_<Version>.moocp` (innen ein Zip mit `plugin.json` an der Wurzel) samt `.sha256` und zusätzlich `plugin.json` einzeln (E12). `updateSources` nennt dieses Repository. Jedes Archiv wird im Workflow entpackt und mit `tool/smoke.dart` geprüft.

**Auf dem Mac liegt das Fenster als Bündel im Plugin-Ordner.** Die Schnittstelle erlaubt relative Verknüpfungen, die im Ordner bleiben; der in E11 genannte Grund für `einstellungsfenster.zip` entfällt. `kontext_einstellungen.app` liegt in `einstellungsfenster/`, das Auspacken vor jedem Start und `fensterarchiv.dart` entfallen. Ein früher ausgepackter Stand im Datenordner wird nicht mehr gestartet. Alles übrige aus E11 gilt.

## Verworfen

`context_settings` neben der Aktion behalten: zwei Werkzeuge für dasselbe. Ein Ausstand, den Verwerfen endgültig löscht: Ein Fehlklick kostete einen Journaleintrag.
