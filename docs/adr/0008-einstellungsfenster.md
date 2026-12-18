# E8 Einstellungsfenster

Status: gilt. Die Regeln dazu stehen im Index der [CLAUDE.md](../../CLAUDE.md). Ergänzt E4 (Schlüsselbund) und E5 (Ordnerwahl); die Schnittstelle der App steht in E42 von moocp.

## Entscheidung

**Eigenes Fenster.** Die Einrichtung läuft in einem eigenen Flutter-Programm (`fenster/`), das `bauen.sh` bzw. `bauen.ps1` in den Plugin-Ordner unter `einstellungsfenster/` legt. Die Dialoge der App reichen dafür nicht: Sie kennen kein verdecktes Feld, keine Gruppe aus Art, Adresse, Benutzer und Passwort und kein Ergebnis einer Prüfung, das neben den Feldern stehen bleibt (A1, „ein eigenes Fenster nur, wo ein Dialog der App nicht reicht“).

**Wann es sich öffnet.** Das Plugin öffnet das Fenster
- beim Start, wenn keine Einstellungsdatei da ist;
- bei einem Ausfall des Kontextbereichs (jede Ursache beim Öffnen des Ortes: fehlender Ordner, Anmeldung, Adresse, Zeitablauf), und zwar einmal je Ausfall. Erst wenn der Ort wieder antwortet, gilt der nächste Ausfall als neuer;
- über „Einstellungen öffnen“ in moocp oder auf Wunsch der KI mit der Aktion `context_fenster`, und nie zwei Fenster gleichzeitig.

**Das Fenster endet mit dem Plugin.** Das Plugin beendet ein offenes Fenster auf jedem geordneten Weg des Endes: Benachrichtigung `notifications/moocp/ende`, Standardeingabe geschlossen (moocp beendet oder startet das Plugin neu), SIGTERM, SIGINT. Nach SIGTERM wartet es höchstens eine Sekunde vor SIGKILL. Die Pid des Fensters steht in `fenster.pid` im Datenordner. Endet das Plugin ohne Aufräumen (Absturz, SIGKILL), beendet der nächste Start den Rest vor dem Öffnen, aber nur, wenn die Kommandozeile unter dieser Pid das Programm des Fensters nennt; eine wiederverwendete Pid eines fremden Prozesses bleibt unberührt. So ist nie ein zweites Fenster neben einem alten offen. Unter Windows prüft das Plugin die Kommandozeile über PowerShell; bei geordnetem Ende räumt es selbst auf.

**Was die KI sieht.** Die Aktion `fenster` öffnet nur das Fenster; moocp bietet sie der KI als `context_fenster` an. Die Antwort nennt keinen Wert der Einstellungen, auch nicht den Pfad der Datei oder des Ordners. Das Fenster bekommt den Pfad der Einstellungsdatei als Argument und sonst nichts (A6).

**Speichern.** Zuerst wird die Eingabe geprüft, dann das Passwort in den Schlüsselbund geschrieben, erst danach die Einstellungsdatei, und die Datei wird über eine Datei daneben umbenannt. Scheitert der Schlüsselbund, bleibt die Datei unberührt, und die Datei zeigt nie auf ein Passwort, das fehlt. Ein leeres Passwort im Fenster lässt den bisherigen Eintrag im Schlüsselbund stehen; das Fenster zeigt das Passwort nie an.

**Verbindungsprüfung.** Sie öffnet den Ort aus der Eingabe und listet den Wurzelordner, ohne etwas zu schreiben. Ein eingetragenes Passwort gilt nur für diese Prüfung; sonst liest sie den Schlüsselbund.

**Meldungen.** Das Fenster zeigt deutsche Meldungen. Die Übersetzung hängt an den englischen Meldungen des Plugins, und ein Test prüft jede Zuordnung gegen den echten Fehler, damit eine geänderte Meldung nicht still auf Englisch fällt. Eine unbekannte Meldung bekommt einen allgemeinen deutschen Satz ohne Rohtext.

**Schlüsselbund schreiben.** Linux über `secret-tool store` mit dem Passwort auf der Standardeingabe; macOS über `security -i`, damit das Passwort nie in einer Kommandozeile steht; Windows über die Anmeldeinformationsverwaltung ([E12](0012-installer-und-release-bau.md)).

**Plattformen.** Das Fenster gibt es für Linux, Windows und macOS. Es liegt unter `einstellungsfenster/` im Plugin-Ordner: unter Linux als Flutter-Bau, unter Windows als `kontext_einstellungen.exe` mit seinen Bibliotheken ([E12](0012-installer-und-release-bau.md)), auf dem Mac als unverändertes App-Bündel mit relativen Framework-Verknüpfungen ([E11](0011-einstellungsfenster-auf-dem-mac.md)).

## Verworfen

Die Dialoge der App für das Fenster: Sie können ein Feld nicht verdecken, und das Ergebnis einer Prüfung stünde nicht neben den Feldern. Ein Eintrag „Plugins“ in den Einstellungen von moocp als einziger Weg: Die App kennt ihn nicht, und das Fenster soll auch dann öffnen, wenn moocp nicht läuft. Das Passwort in der Einstellungsdatei oder über ein KI-Werkzeug (A6). `flutter_secure_storage` im Plugin: Das Plugin ist reines Dart (E4). Ein Fenster im Plugin selbst, das es ohne Flutter baut: Die Oberfläche braucht Flutter, das Plugin nicht.
