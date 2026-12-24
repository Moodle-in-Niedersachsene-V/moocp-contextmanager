# Changelog

## 0.2.2

- Neu: Jedes Release bringt das Plugin als `.moocp`-Datei je System, für „Plugin aus Datei installieren“ und den Marketplace von moocp.
- Geändert: Eigene Installer (`.exe`, `.pkg`, `.tar.gz`) gibt es nicht mehr, weil moocp sie nicht mehr unterstützt. Einstellungen, Passwort und Kontextbereich bleiben erhalten.
- Behoben: Der Skill verlangt bei jedem Wegweiser-Aufruf einschließlich Wiederholungen den bekannten Projektordner als `ordner`, mit Argumentprüfung und vollständigem Beispiel. Der Ordnerdialog wird nur auf ausdrücklichen Wunsch verwendet.

## 0.2.1

- Geändert: Das Plugin nutzt moocps Plugin-Schnittstelle 3 (englische Feldnamen in `plugin.json`) und braucht moocp ab 0.16.0. Mit moocp 0.15 bleibt es bei 0.2.0. Die neue Version muss einmal von Hand über ZIP oder Installer installiert werden.

## 0.2.0

- Behoben: Die Zustandswarnung in moocp verschwindet nach Wiederherstellung des Kontextbereichs und Erledigung aller offenen Schreibvorgänge.

- Behoben: Der Mac-Installer legt das Einstellungsfenster immer im Plugin-Ordner ab, auch wenn auf dem Rechner schon ein gleiches App-Bündel vorhanden ist.
- Behoben: Eine hängende Zustandsmeldung an moocp verzögert keine Werkzeugantworten oder Ausstandsentscheidungen mehr. Anhangbelege werden nach erfolgreichem Speichern entfernt und beim Verwerfen mit aufbewahrt.
- Dokumentation: Die README erklärt den Stand für 0.2.0 mit Installation, Beispielen, Ausstandsentscheidungen und Informationen für Administration und Datenschutz.
- Neu: Die Lehrkraft entscheidet in moocp über nicht gespeicherte Schreibvorgänge: an vorhandene Journale anhängen oder unter „verworfen“ aufbewahren. Die Plugin-Liste meldet einen nicht erreichbaren Kontextbereich und die Anzahl offener Schreibvorgänge.
- Neu: Auf dem Mac öffnet sich das Einstellungsfenster direkt aus dem installierten App-Bündel; Installer und Update-ZIP erhalten seine Verknüpfungen, das Auspacken vor jedem Öffnen entfällt.
- Behoben: Bereits gespeicherte Anhänge werden auch ohne abschließenden Zeilenumbruch im Auftrag aus dem Ausstand entfernt, ohne sie doppelt anzuhängen.
- Behoben: Bereits bytegleich gespeicherte Schreibvorgänge verschwinden bei der Wiederholung aus dem Ausstand, ohne erneut zu schreiben. Abweichende Dateien bleiben unverändert; für Journale wird kein Ersetzen mehr empfohlen.
- Neu: Releases liefern zusätzlich ein ZIP mit Prüfsumme je System für Installation und Updates über moocp; alle zwölf Dateien werden gemeinsam veröffentlicht. Unter Windows beschreibt die Installationsanleitung den verbleibenden Deinstallationseintrag nach einem ZIP-Update.
- Neu: Das Plugin nutzt moocps Plugin-Schnittstelle 2; „Einstellungen öffnen“ in moocp und die KI-Aktion `context_fenster` öffnen das Fenster ohne Einstellungswerte in der Antwort. Beim Beenden von moocp schließt auch ein nicht reagierendes Fenster innerhalb der Frist.

## 0.1.1

- Neu: Das Plugin läuft unter Windows (x64), mit Einstellungsfenster. Ein Installer `context_setup_<Version>.exe` legt es ohne Administratorrechte in moocp ab; das Passwort eines WebDAV-Servers liegt in der Anmeldeinformationsverwaltung von Windows.
- Neu: Für Linux (x64) gibt es ein Installationsarchiv `context_linux_x64_<Version>.tar.gz` mit einem Skript, das das Plugin ohne Administratorrechte in moocp ablegt, ersetzt und wieder entfernt, ohne Einstellungen und Passwort anzufassen.
- Neu: Zu jedem Release gehören die Installer für Windows, macOS und Linux mit Prüfsummen, gebaut und geprüft auf dem jeweiligen System.
- Neu: Das Plugin läuft auf dem Mac (Apple Silicon), mit Einstellungsfenster. Ein Installer `context_setup_<Version>.pkg` legt es ohne Administratorrechte in moocp ab und ersetzt eine ältere Version ganz.
- Behoben: Auf dem Mac wurde ein Passwort mit Umlauten aus dem Schlüsselbund falsch gelesen, und die Anmeldung am WebDAV-Server scheiterte.
- Neu: Die KI listet den Kontextbereich und liest Textdateien mit ihrer Version. Pfade, die aus dem Ordner hinausführen, werden abgewiesen.
- Neu: Dateien über 100 Zeilen liest die KI zuerst über ihr Inhaltsverzeichnis aus den Überschriften; einen Abschnitt fordert sie über seine Überschrift an, auch mit der Markierung („## Woche 2“). Eine Überschrift in einem Codeblock zählt nicht; die ganze Datei liest sie nur auf ausdrückliche Bitte.
- Neu: `context_start` beginnt jede Sitzung: Lage des Kontextbereichs, noch nicht gespeicherte Schreibvorgänge, Konfliktkopien, Wurzelindex und Wurzelgewohnheiten. Mit `wiederholen` werden die offenen Vorgänge nachgetragen.
- Neu: Die KI legt Markdown-Dateien an, ersetzt sie (`context_write`) und hängt Text an (`context_append`), auch zum Anlegen einer neuen Datei. Jede Änderung fragt die Lehrkraft in moocp je nach Freigabestufe. Eine Datei, die sich seit dem Lesen geändert hat, wird nicht überschrieben. Ein Journal wird nur angehängt, auch bei anderer Groß- und Kleinschreibung.
- Neu: Der Skill „context“ kommt mit dem Plugin und wird von moocp bei den KI-Werkzeugen eingerichtet. Er führt die KI durch den Sitzungsbeginn, den Aufschreibmodus, die Freigaben und neue Dateien an der richtigen Stelle, und ein freigegebener Plan steht vor jedem Schreiben in Moodle im Kontextbereich. Pläne, die noch nicht in Moodle gebaut werden, speichert die KI als Entwurf.
- Neu: Mit „ignoriere den Kontext“ arbeitet die KI eine Sitzung lang ohne Kontextbereich, und sie nennt das am Ende.
- Neu: Der Aufschreibmodus („fragen“, „immer“, „warten“) steht als Gewohnheit im Kontextbereich, je Kurs oder für alles.
- Neu: Antwortet der Kontextbereich nicht (Ordner fehlt oder ist nicht lesbar, WebDAV-Server antwortet nicht), bleibt der Schreibvorgang mit seinem Inhalt erhalten, wird nicht geschrieben und nach einer neuen Freigabe nachgetragen. Die KI sagt, dass er noch nicht gespeichert ist. Ein Ausstand, dessen Ort sich nicht öffnen lässt, bleibt stehen und wird als Fehler genannt. Eine Wiederholung schreibt nur an den Ort, an dem der Vorgang entstand.
- Neu: Der Kontextbereich kann auf einem WebDAV-Server liegen. Adresse und Benutzer stehen in den Einstellungen, das Passwort im Schlüsselbund des Systems. Der Server kann Zugangsdaten oder die Berechtigung für eine Datei ablehnen; beides meldet das Plugin getrennt. Eine Antwort über 8 MiB wird abgebrochen.
- Neu: Ein Einstellungsfenster richtet den Kontextbereich ein: Ordner auf dem Rechner oder WebDAV-Server mit Adresse, Benutzer und verdecktem Passwort. „Verbindung prüfen“ zeigt, ob der Ort antwortet, oder nennt die Ursache; „Speichern“ trägt das Passwort in den Schlüsselbund des Systems ein. Eine Einstellungsdatei, die nicht gelesen werden kann, nennt das als eigenen Grund.
- Neu: Das Einstellungsfenster öffnet sich beim ersten Start ohne Einstellungen und, einmal je Ausfall, wenn der Kontextbereich nicht antwortet. Die KI kann es mit `context_settings` öffnen; sie sieht und setzt dabei keine Werte.
- Neu: Das Einstellungsfenster schließt sich mit dem Plugin, auch wenn moocp es beendet oder neu startet. Ein Fenster, das nach einem Absturz des Plugins stehen blieb, wird beim nächsten Start beendet; es öffnet sich nie ein zweites daneben.
- Neu: Hat die Wurzel eines Kontextbereichs keine `index.md`, aber eine `CONTEXT.md` aus Coursepilot, liest `context_start` diese als Index. Die alten Dateien (`CONTEXT.md`, `status.md`, `journal-*.md`) lassen sich wie neue auflisten, lesen und anhängen.
- Neu: Ein WebDAV-Server ohne ETag lässt sich lesen und beschreiben. Die Version ist dann eine Prüfsumme; die Antwort jedes Schreibvorgangs sagt, dass der Server die Prüfung nicht erzwungen hat und eine gleichzeitige Änderung unbemerkt überschrieben werden könnte. Server mit ETag bleiben wie bisher.
- Neu: Die Konfliktkopien-Suche in `context_start` fragt mehrere Ordner gleichzeitig ab und endet bei einem großen Kontextbereich seltener vorzeitig; endet sie doch, nennt die Antwort Ursache und Zahl der geprüften Ordner.
- Neu: Nach dem Archivieren nennt `context_archive` jede Stelle (Datei und Zeile) in den Indexdateien der Ebene, darüber und darunter, die noch auf eine verschobene Datei zeigt, und sagt ausdrücklich, wenn die Suche unvollständig war. Die KI korrigiert diese Verweise im selben Schritt mit Freigabe; das Plugin schreibt keinen Index selbst um.
- Neu: Konfliktkopien von Sync-Clients (Syncthing, Nextcloud, Dropbox, Seafile) werden mit beiden Dateinamen gemeldet, unter der Liste von `context_list` und in der Antwort von `context_start`. Das Plugin ändert oder löscht sie nicht. Eine Auflistung mit Namen, die einen Schrägstrich oder Steuerzeichen enthalten, wird abgewiesen.
- Neu: `context_archive` verschiebt Dateien eines Ordners nach `archive/` in diesem Ordner, etwa das alte Layout vor einem Umbau. Nichts wird gelöscht oder überschrieben; Journale wandern nie. Die Lehrkraft gibt die Verschiebung frei wie eine neue Datei, aus dem Wurzelordner schon auf Stufe „mittel“.
- Neu: Ein Wegweiser `CONTEXT-LINK.md` im Materialordner zeigt auf die passende Stelle im Kontextbereich. Den Ordner wählt die Lehrkraft im Ordnerdialog von moocp, und jede Änderung wird vorher freigegeben. Bei parallelen Klassen hat der Wegweiser je Klasse einen Eintrag mit eigener Bezeichnung; ein neuer Eintrag mit gleicher Bezeichnung ersetzt nur den alten.
- Neu: Die KI kann den Wegweiser `CONTEXT-LINK.md` in ihren Projektordner schreiben lassen, ohne dass die Lehrkraft einen Ordner wählen muss; die Freigabe zeigt den Pfad. Liegt der Projektordner auf einem anderen Rechner als das Plugin, sagt die Antwort das, und die KI legt die Datei selbst an.
- Neu: Gründe, Daten und Quellen in Entscheidungen, Plänen, Journal und Profilen stammen nur aus einer Quelle. Fehlt sie, steht „Grund: nicht festgehalten“, und die KI fragt die Lehrkraft; auch beim Umbau werden keine Gründe ergänzt.
