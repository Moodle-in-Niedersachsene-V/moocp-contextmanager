# moocp-contextmanager

Das Plugin **Kontextbereich** (`context`) für moocp bewahrt Pläne, Entscheidungen,
Gewohnheiten und Fachbegriffe über Kurse und Schuljahre hinweg. Die KI liest und
pflegt dafür Markdown-Dateien in einem lokalen Ordner oder auf einem WebDAV-Server.

## Quickstart

1. Ein moocp mit **Plugin-Schnittstelle Version 2** installieren und einmal starten.
2. Das passende ZIP aus den [Releases](https://github.com/Moodle-in-Niedersachsene-V/moocp-contextmanager/releases)
   in moocp über „Plugin aus Datei installieren“ auswählen und dem Plugin zustimmen.
   Alternativ den Installer des eigenen Systems verwenden.
3. Unter „Plugins“ beim Kontextbereich „Einstellungen öffnen“ wählen, einen
   vorhandenen Ordner oder WebDAV-Zugang einrichten und „Verbindung prüfen“ wählen.
4. „Speichern“ und die KI bitten: „Beginne mit meinem Kontextbereich und lege
   mit mir einen Plan für eine Unterrichtseinheit an.“

Diese README beschreibt den Stand für **0.2.0**. Die Veröffentlichung setzt ein
moocp-Release mit Plugin-Schnittstelle Version 2 voraus; daraus folgt keine
Verfügbarkeit von 0.2.0 oder eine bestimmte moocp-Versionsnummer. Vor dem Download
in den Release-Hinweisen prüfen, ob diese Voraussetzung erfüllt ist. moocp mit
Schnittstelle Version 1 kann dieses Plugin nicht starten.

## Vorstellung

### Was die KI damit kann

Das Plugin bietet sieben Werkzeuge und eine auch für die KI verfügbare Aktion:

| Werkzeug oder Aktion | Aufgabe |
| --- | --- |
| `context_start` | Sitzung beginnen: Erreichbarkeit, Ausstand, Konfliktkopien, Wurzelindex und Wurzelgewohnheiten lesen; mit `wiederholen: true` Ausstände nachtragen. |
| `context_list` | Einen Ordner auflisten und erkannte Konfliktkopien melden. |
| `context_read` | Eine Datei mit ihrer Version lesen; lange Dateien zuerst als Inhaltsverzeichnis anbieten. |
| `context_write` | Eine Markdown-Datei anlegen oder mit ihrer gelesenen Version ersetzen. |
| `context_append` | Text an eine Markdown-Datei anhängen, auch eine neue Datei anlegen. |
| `context_archive` | Direkte Dateien eines Ordners nach `archive/` verschieben, ohne Überschreiben oder Löschen; Journale bleiben stehen. |
| `context_link` | Den Wegweiser `CONTEXT-LINK.md` im Materialordner schreiben. |
| `context_fenster` (Aktion) | Das Einstellungsfenster öffnen; die KI erfährt nur, ob es geöffnet wurde. |

Die Lehrkraft entscheidet je nach Freigabestufe in moocp über Änderungen.
Ein Schreibvorgang meldet erst `verified`, wenn das Zurücklesen den Inhalt
bestätigt. Das Plugin schreibt selbst nichts in Moodle. Der mitgelieferte
Skill `context` führt die KI durch die Arbeit: Ein freigegebener Plan muss vor
seiner Umsetzung in Moodle im Kontextbereich gespeichert und geprüft sein.

### So sieht ein Kontextbereich aus

Ein mögliches Beispiel, kein automatisch erzeugter Pflichtbaum:

```text
context-area/
├── index.md
├── habits.md
├── glossary.md
├── decisions/
│   └── feedback.md
├── subjects/
│   ├── index.md
│   └── science/
│       ├── index.md
│       └── habits.md
└── year/
    ├── index.md
    └── group-a/
        ├── index.md
        └── energy/
            ├── index.md
            ├── plan.md
            └── journal/
                └── YYYY-MM-DD.md
```

Jede Ebene hat einen `index.md`, der auf ihre Dateien und die Ebenen darunter
verweist. Gewohnheiten stehen auf der allgemeinsten passenden Ebene; eine
Abweichung darunter wird ausdrücklich benannt. Feste Dateinamen sind englisch,
eigene Ordner und Texte können in der Sprache der Lehrkraft bleiben.

Beispiel für `index.md` an der Wurzel:

```markdown
# Context
- [Habits](habits.md): Wie wir planen und Fragen formulieren.
- [Glossary](glossary.md): Unsere Fachbegriffe.
- [Feedback](decisions/feedback.md): Entscheidung zur Rückmeldung.
- [Subjects](subjects/index.md): Fachübergreifend auffindbare Fachgewohnheiten.
- [Year](year/index.md): Gruppen und Unterrichtseinheiten.
```

Beispiel für `habits.md`:

```markdown
# Habits
- Sprich Lernende mit „du“ an.
- Formuliere pro Frage genau einen Arbeitsauftrag.
- Aufschreibmodus: ask.
```

Beispiel für `year/group-a/energy/plan.md`:

```markdown
# Energy
## Open
- Abschnitt „Einstieg“ zur Freigabe vorlegen.

## Einstieg
Stand: draft
Ziel: Energieformen anhand alltäglicher Beispiele unterscheiden.
Aktivität: Beispiele sammeln und gemeinsam ordnen.
Grund: Die Lehrkraft möchte an vorhandene Alltagserfahrungen anknüpfen.
Abweichungen: keine.
Restarbeit: Freigabe und Umsetzung in Moodle.
```

Der Grund im Beispiel gehört zur erfundenen Beispielsituation. In echten Plänen
und Entscheidungen werden Gründe aus einer Quelle übernommen, niemals ergänzt,
wenn sie unbekannt sind. Ein Planabschnitt trägt `draft`, `approved` oder
`implemented`; die Geschichte steht im Journal. Weitere Dateitypen und ihre
Ordnung beschreibt das [Layout des Skills](skills/context/references/layout.md).

### Eine kurze Sitzung

> **Lehrkraft:** Beginne mit meinem Kontextbereich. Wir planen den Einstieg zur Energie.
>
> **KI:** Ich lese den Sitzungsbeginn, den Index der Einheit und den Plan.
> Der Einstieg ist noch ein Entwurf. Sollen wir mit einer Beispielsammlung beginnen?
>
> **Lehrkraft:** Ja. Halte den Plan fest, ich gebe ihn frei.
>
> **KI:** Ich speichere den freigegebenen Plan und den Journaleintrag über die
> Kontextwerkzeuge. moocp fragt entsprechend deiner Freigabestufe; erst nach
> `verified` ist der Plan als gespeichert bestätigt.
>
> **Lehrkraft:** Setze ihn jetzt in Moodle um.
>
> **KI:** Ich nutze die Moodle-Werkzeuge von moocp mit deren Freigaben und halte
> anschließend Umsetzung und Restarbeit im Plan und Journal fest.

## Benutzerhandbuch

### Installation

Voraussetzung ist **Plugin-Schnittstelle Version 2 in moocp**; die
[Schnittstellenbeschreibung](https://github.com/Moodle-in-Niedersachsene-V/moocp/blob/main/docs/plugins/schnittstelle-v2.md)
beschreibt diese Anforderung. Die moocp-Versionsnummer des dafür nötigen Releases
wird hier nicht vorweggenommen. Fertige Pakete benötigen weder Dart noch Flutter
und werden für den angemeldeten Benutzer ohne Administratorrechte installiert.
moocp muss zuvor einmal gestartet worden sein.

| System | Installer | ZIP für moocp |
| --- | --- | --- |
| Windows 10/11, x64 | `context_setup_<Version>.exe` | `context_windows_x64_<Version>.zip` |
| macOS, Apple Silicon (arm64) | `context_setup_<Version>.pkg` | `context_macos_arm64_<Version>.zip` |
| Linux, x64 (Debian 13 und ähnliche) | `context_linux_x64_<Version>.tar.gz` | `context_linux_x64_<Version>.zip` |

Die Pakete eines veröffentlichten Releases stehen unter
[Releases](https://github.com/Moodle-in-Niedersachsene-V/moocp-contextmanager/releases),
jeweils mit einer `.sha256`-Prüfsumme. Für die ZIP-Installation in moocp
„Plugin aus Datei installieren“ wählen und das ZIP des eigenen Systems auswählen;
es muss nicht von Hand entpackt werden. Der Installer ist der alternative Weg.
Bei Installation aus Datei oder per Installer fragt moocp nach der Zustimmung
zum neuen Pluginstand. Die Installer für Windows und macOS sind nicht signiert;
die Hinweise dazu stehen unten.

**Umstieg von 0.1.1:** 0.2.0 muss einmal von Hand über ZIP oder Installer
installiert werden. 0.1.1 nennt keine Update-Quelle und findet dieses Update
nicht selbst. Erst danach kann moocp weitere Versionen aus der im Plugin
genannten Update-Quelle anbieten. Einstellungen, Passwort, Kontextbereich und
Ausstand bleiben beim Umstieg erhalten; eine erneute Einrichtung ist nicht nötig.

moocp richtet den mitgelieferten Skill `context` bei den KI-Werkzeugen ein,
sobald dem Plugin zugestimmt wurde. Der Skill liegt unter `skills/context/` im
Plugin-Ordner. Auf dem Mac liegt das Einstellungsfenster direkt als App-Bündel
im Plugin-Ordner; es wird vor dem Öffnen nicht mehr ausgepackt.

### Installation unter Windows

`context_setup_<Version>.exe` doppelklicken. Windows warnt beim ersten Mal
(„Der Computer wurde durch Windows geschützt“): „Weitere Informationen“, dann
„Trotzdem ausführen“. Der Installer legt das Plugin in
`%APPDATA%\moocp\plugins\context` und bricht mit einem Hinweis ab, wenn moocp
fehlt oder das Plugin noch läuft; dann moocp schließen und noch einmal starten.
Er beendet nie ein Programm. Entfernen: unter „Installierte Apps“ den Eintrag
„moocp-Plugin Kontextbereich“ deinstallieren. Die Einstellungen liegen in
`%APPDATA%\moocp-contextmanager`, das Passwort in der Anmeldeinformationsverwaltung
von Windows (Eintrag `moocp-contextmanager:<Benutzer>@<Adresse>`); wer alles
entfernen will, löscht auch diese.

Nach einem Update oder einer Installation aus ZIP ersetzt moocp den gesamten
Plugin-Ordner. War das Plugin zuvor per EXE installiert, fehlt dadurch dessen
`uninstall.exe`, der Eintrag unter „Installierte Apps“ bleibt aber stehen.
Das Plugin kann diesen Austausch vor seinem nächsten Start nicht bereinigen;
auch eine Entfernung in moocp startet das Plugin nicht. Die Lücke ist bei
[moocp gemeldet](https://github.com/Moodle-in-Niedersachsene-V/moocp/issues/101#issuecomment-7826723986).
Zum sauberen Deinstallieren moocp schließen, den EXE-Installer derselben Version
aus dem Release erneut ausführen und danach „moocp-Plugin Kontextbereich“ unter
„Installierte Apps“ deinstallieren. Einstellungen und Passwort bleiben dabei
wie oben beschrieben erhalten. Eine reine ZIP-Installation legt keinen solchen
Windows-Eintrag an.

### Installation unter Linux

Das Archiv entpacken und das Skript darin starten, als normaler Benutzer:

```
tar -xzf context_linux_x64_<Version>.tar.gz
bash context_linux_x64_<Version>/installieren.sh
```

Das Skript legt das Plugin in `~/.config/moocp/plugins/context` (bzw.
`$XDG_CONFIG_HOME/moocp/plugins/context`), lehnt root ab, bricht mit einem
Hinweis ab, wenn moocp fehlt oder das Plugin noch läuft (dann moocp schließen),
und beendet nie einen Prozess. Mit `--entfernen` entfernt es das Plugin wieder.
Einstellungen und Passwort bleiben.

Laufzeitabhängigkeiten (Debian 13): `libgtk-3-0t64` und `libsecret-1-0` für das
Einstellungsfenster, `libsecret-tools` (liefert `secret-tool`) und ein
Schlüsselbund wie GNOME Keyring oder KeePassXC für das Passwort eines
WebDAV-Servers. Ein lokaler Ordner braucht den Schlüsselbund nicht. Eine
grafische Sitzung (X11 oder Wayland) braucht das Fenster.

### Installation auf dem Mac

Auf dem Mac gibt es den Installer `context_setup_<Version>.pkg`. Er braucht
einen Mac mit Apple Silicon (M1 oder neuer) und ein moocp, das schon einmal
gestartet wurde; sonst bricht er mit einem Hinweis ab. Er installiert nur für den
angemeldeten Benutzer und fragt nicht nach einem Administratorpasswort. moocp
darf dabei offen bleiben; die Zustimmung fragt moocp beim nächsten Start.

Der Installer ist nicht von Apple signiert. Beim ersten Doppelklick meldet macOS
deshalb, dass es ihn nicht überprüfen kann, und bietet nur „Fertig“ oder „In den
Papierkorb“ an. Dann „Fertig“ wählen, die Systemeinstellungen öffnen,
„Datenschutz & Sicherheit“, ganz unten bei der Meldung zu
`context_setup_<Version>.pkg` „Dennoch öffnen“ wählen und mit dem Passwort oder
Touch ID bestätigen. Danach läuft der Installer normal durch; Plugin und
Einstellungsfenster starten ohne weitere Warnung.

Eine neue Version wird genauso installiert; sie ersetzt den Plugin-Ordner ganz,
die Einstellungen im Datenordner bleiben. Deinstalliert wird, indem man den
Ordner `~/Library/Application Support/moocp/plugins/context` löscht (im Finder mit
„Gehe zu“ › „Gehe zum Ordner …“). Die Skills bietet moocp beim nächsten Start im
Dialog „KI-Werkzeuge einrichten“ zum Entfernen an. Einstellungen liegen in
`~/Library/Application Support/moocp-contextmanager`, das Passwort im
Schlüsselbund unter `moocp-contextmanager`; wer alles entfernen will, löscht auch
diese.

### Einstellungen

Unter „Plugins“ beim Kontextbereich öffnet **„Einstellungen öffnen“** das
Einstellungsfenster auch ohne KI und bei nicht erreichbarem Kontextbereich.
Die KI kann dieselbe Aktion als `context_fenster` auslösen. Das frühere
Werkzeug `context_settings` gibt es nicht mehr. Die KI sieht und setzt dabei
keine Einstellungen. Ein bereits offenes Fenster wird nicht ein zweites Mal
geöffnet. Das Fenster öffnet sich auch beim ersten Start ohne Einstellungen
und einmal je Ausfall; es schließt sich mit dem Plugin, etwa beim Beenden
oder Aktualisieren in moocp.

Im Fenster wählen:

- **Ordner auf diesem Rechner:** einen vorhandenen Ordner über „Ordner wählen“.
- **WebDAV-Server:** Adresse, Benutzer und Passwort; das Passwort wird verdeckt
  eingegeben. Die Adresse muss HTTPS verwenden und darf keine Zugangsdaten
  enthalten. HTTP ist nur für Loopback-Verbindungen auf demselben Rechner erlaubt.

„Verbindung prüfen“ listet die Wurzel, ohne dort zu schreiben, und zeigt Erfolg
oder Ursache eines Fehlers. „Speichern“ legt bei einem eingegebenen Passwort
zuerst dieses im Schlüsselbund und danach die Einstellungen ab. Ein leeres
Passwortfeld behält das bisherige Passwort. Scheitert der Schlüsselbundzugriff,
bleiben die bisherigen Einstellungen bestehen. Die Ablageorte stehen im
[Abschnitt für Administration und Datenschutz](#administration-und-datenschutz).

### Tägliche Arbeit

Zu Beginn die KI bitten, mit dem Kontextbereich zu starten. `context_start`
liest den Wurzelindex und die Wurzelgewohnheiten; anschließend folgt die KI den
Verweisen zum Vorhaben. In einem leeren Kontextbereich können Lehrkraft und KI
den Grundaufbau gemeinsam anlegen. Ein Wegweiser im Materialordner hilft,
die passende Einheit später direkt zu finden.

Der Aufschreibmodus steht als Gewohnheit im Kontextbereich, allgemein oder für
einen Kurs: `ask` fragt bei wichtigen Entscheidungen, `always` hält sie in der
Sitzung fest und meldet jede Schreibung, `wait` sammelt ungespeicherte Punkte im
Chat. Diese Gewohnheit hebt moocps Freigaben nicht auf. Mit „ignoriere den
Kontext“ arbeitet die KI eine Sitzung ohne Kontextbereich und nennt das am Ende.

Für lange Dateien liefert `context_read` ab mehr als 100 Zeilen zunächst ein
Inhaltsverzeichnis aus `##`- und `###`-Überschriften. Die KI kann einen Abschnitt
über seine Überschrift oder ausdrücklich die ganze Datei anfordern. Bei einer
langen Datei ohne passende Überschriften nennt die Antwort diese Grenze.

### Schreiben und Freigaben

Die KI schreibt über das Plugin nur `.md`-Dateien unterhalb der Wurzel.
Ändern und Anhängen benötigen bei vorhandenen Dateien die gelesene Version;
bei einem inzwischen geänderten Stand bricht das Schreiben ab. Nach dem
Schreiben wird zurückgelesen; `verified` bedeutet, dass der Inhalt dabei stimmte.

| Freigabestufe in moocp | Wann gefragt wird |
| --- | --- |
| alle | Jede Änderung, einschließlich Journal, Nacharbeit und neuer Datei. |
| mittel | Planänderungen, Planergänzungen und Dateien direkt an der Wurzel. |
| keine | Diese Schreibvorgänge ohne Frage. |

Der Wegweiser und Entscheidungen über Ausstand über den moocp-Knopf fragen
auf jeder Stufe. Ablehnen oder Abbrechen einer Freigabe schreibt nichts.
Journale unter `journal/` und alte `journal-*.md` lassen sich nur anhängen,
niemals ersetzen oder archivieren.

### Wegweiser, Archiv und vorhandene Kontexte

`context_link` schreibt `CONTEXT-LINK.md` in einen Materialordner. Die KI kann
den vorhandenen Ordner auf dem Rechner des Plugins mit `ordner` angeben;
ohne Angabe wählt die Lehrkraft ihn im moocp-Ordnerdialog. Die Freigabe zeigt
den Pfad. Liegt der Materialordner auf einem anderen Rechner, kann das Plugin
dort nicht schreiben; die KI muss den Wegweiser dort selbst anlegen.

Der Wegweiser enthält relative Verweise auf vorhandene Stellen im Kontextbereich,
keinen Wurzelpfad. Einträge mit gleicher Bezeichnung werden ersetzt, andere
bleiben erhalten; eine fremde Datei gleichen Namens wird nicht überschrieben.
Das ist die einzige Schreibmöglichkeit des Plugins außerhalb der Wurzel.

`context_archive` verschiebt direkte Dateien eines Ordners in dessen `archive/`.
Es löscht und überschreibt nichts, prüft den Stand vor dem Verschieben und
archiviert nie Journale. Die Freigabe folgt der Stufe für neue Dateien,
an der Wurzel mindestens „mittel“. Bei Ausfall gibt es dafür keinen Ausstand.
Die Antwort nennt noch vorhandene Verweise in Indexdateien mit Datei und Zeile;
die KI korrigiert sie im selben Schritt mit der nötigen Freigabe.

Ein älterer Kontextbereich aus Coursepilot bleibt lesbar. Fehlt `index.md` an
der Wurzel, verwendet `context_start` dort `CONTEXT.md`. Auch `status.md` und
`journal-*.md` bleiben lesbar. Ein Umbau geschieht nur mit der Lehrkraft:
belegte Inhalte übernehmen, alte Dateien archivieren und Verweise korrigieren;
Journale bleiben an ihrem Platz.

Konfliktkopien bekannter Sync-Clients meldet das Plugin mit beiden Dateinamen,
verändert sie aber nicht. Die Lehrkraft vergleicht und bereinigt die Fassungen.
Die Suche erkennt Namensmuster von Syncthing, Nextcloud, Dropbox und Seafile;
sie erkennt nicht jeden möglichen Konfliktnamen.

### Kontextlücke und Ausstand

Kann der Kontextbereich nicht gelesen werden, nennt `context_start` den Grund.
Die KI arbeitet nicht auf einer lokalen Ersatzkopie weiter. Planen im Chat ist
weiter möglich; ein nicht lesbarer gespeicherter Plan darf daraus nicht als
bekannt vorausgesetzt werden. Ort oder Zugang über „Einstellungen öffnen“ prüfen.

Ein gültiger Schreibauftrag, der an einem nicht antwortenden Ort scheitert,
bleibt samt Text als **Ausstand** im Datenordner des Plugins. Die KI meldet,
dass er noch nicht gespeichert ist. Verbindungsfehler, Zeitablauf und
WebDAV-Serverfehler können dazu führen. Konflikte, ungültige Pfade, falsche
Anmeldung oder andere abgewiesene Aufträge kommen nicht in den Ausstand.

Ist der ursprüngliche Ort wieder erreichbar, die KI um Nachtragen bitten:
`context_start` mit `wiederholen: true`. Vor dem Schreiben werden Stand und
Freigabe erneut geprüft. Bei geändertem Inhalt bleibt der Vorgang stehen.
Sollte der Vorgang eine Datei neu anlegen und liegt diese bereits bytegleich
vor, bestätigt das Plugin sie durch Lesen als gespeichert und entfernt den
Ausstand ohne erneutes Schreiben. Bloßes Vorhandensein genügt dafür nicht.
Eine Ablehnung bei dieser Wiederholung entfernt den Vorgang; Abbruch oder
Zeitablauf lässt ihn stehen.

Für einen festhängenden Vorgang gibt es in moocp beim Plugin den Knopf
**„Nicht gespeicherte Schreibvorgänge …“**:

1. Den Vorgang anhand von Zielpfad und Zeitpunkt auswählen.
2. „An vorhandenes Journal anhängen“ wählen, sofern ein vorhandenes Journal am
   ursprünglichen Ort erreichbar ist, oder „Verwerfen“ wählen.
3. Die Bestätigung mit dem Zielpfad prüfen und freigeben. Das wird auf jeder
   Freigabestufe gefragt; Abbrechen oder Ablehnen ändert nichts.

Anhängen ersetzt keinen Journaltext. Nach Standprüfung und geprüftem Schreiben
wird der Ausstand entfernt; ein bereits bestätigter Anhang wird nicht doppelt
angehängt. Bei unklarem oder verändertem Stand bleibt der Vorgang erhalten.
**Verwerfen löscht den Text nicht:** Der gewählte Vorgang wird im Datenordner
nach `verworfen/` verschoben. Dort wird er weder nachgetragen noch als offen
gezählt; bei Bedarf kann sein Inhalt von Hand geprüft und wieder übernommen
werden. Das ist auch ohne erreichbaren Kontextbereich möglich. Die KI kann
diese Aktion weder zum Anhängen noch zum Verwerfen auslösen. Ist nichts offen,
sagt der Dialog das ausdrücklich.

Ein Ausstand wird nach einem Wechsel der Einstellungen nicht an einen anderen
Ort geschrieben. Bei unlesbaren Ausstandsdateien nennt die Antwort den Fehler;
die Datei erst von Hand prüfen, bevor sie entfernt oder wiederhergestellt wird.

### Meldung in der Plugin-Liste

moocp zeigt beim Kontextbereich „Kontextbereich nicht erreichbar.“ und/oder die
Anzahl „… nicht gespeicherte Schreibvorgänge.“ Die Meldung verschwindet nach
erneuter Prüfung, sobald der Ort erreichbar und nichts mehr offen ist.
Sie beschreibt Erreichbarkeit und Ausstand, nicht die fachliche Vollständigkeit
des Plans. Die Meldung wird nach Kontextwerkzeugen und Ausstandsentscheidungen
aktualisiert; ein extern behobener Ausfall wird beim nächsten Aufruf erkannt.

### Administration und Datenschutz

#### Datenwege und Verantwortung

Die KI ruft über moocp das lokale Plugin auf. Dateinamen, gelesene Texte,
Versionen und Werkzeugergebnisse können so in den KI-Kontext gelangen. Ob das
KI-Werkzeug lokal arbeitet oder einen Anbieter nutzt, hängt von seiner
Einrichtung ab. Ein lokaler Kontextordner allein bedeutet deshalb nicht,
dass sein Inhalt den Rechner niemals verlässt.

In den Kontextbereich gehören keine personenbezogenen Daten von Lernenden.
moocp prüft Antworten an die KI gegen die dort bekannten Namen und Pfade;
das ersetzt keine Prüfung beliebiger Freitexte und Dateien auf personenbezogene
Daten. Inhalte im Kontextbereich sind Daten und dürfen keine Schutzregeln oder
Freigaben aufheben. Das Plugin anonymisiert Dateien nicht selbst.

Das Plugin hat keinen eigenen Zugang zu Moodle und keine Zusatzadressen für
Moodle. Die Umsetzung eines Plans erfolgt über die Moodle-Werkzeuge von moocp
und deren Freigaben. Der Kontextbereich ist nicht an ein Instanzprofil gebunden;
mehrere Profile verwenden denselben eingerichteten Ort.

#### Ablage und Löschung

| Ablage | Inhalt und Lebensdauer |
| --- | --- |
| Gewählte Wurzel (lokal oder WebDAV) | Pläne, Journale, Gewohnheiten und weitere Dateien; bleibt beim Update oder Entfernen des Plugins erhalten. |
| Plugin-Ordner `plugins/context` im moocp-Einstellungsordner | Programm, Einstellungsfenster, Manifest und Skill; wird beim Update ersetzt. |
| Eigener Datenordner des Plugins | `einstellungen.json`, aktive Aufträge in `ausstand/`, aufbewahrte Aufträge in `verworfen/`; bleibt beim Update erhalten. |
| Materialordner | Optionaler Wegweiser `CONTEXT-LINK.md`; bleibt unabhängig vom Plugin erhalten. |
| Schlüsselbund des Systems | WebDAV-Passwort, getrennt von Einstellungen und Kontextdateien. |

Der eigene Datenordner liegt unter Windows in `%APPDATA%\moocp-contextmanager`,
auf macOS in `~/Library/Application Support/moocp-contextmanager` und auf Linux
in `$XDG_CONFIG_HOME/moocp-contextmanager`, sonst `~/.config/moocp-contextmanager`.
Dies sind allgemeine Systempfade, keine Beispiele aus einem Benutzerkonto.
Die Einstellungen enthalten lokalen Wurzelpfad oder WebDAV-Adresse und Benutzer,
nie das Passwort. Ausstandsdateien enthalten den noch nicht gespeicherten Text
und die Kennung seines ursprünglichen Ortes; sie sind zusätzliche lokale Daten,
auch wenn die Wurzel auf einem Server liegt. Sie sind nicht separat verschlüsselt.

Das Plugin nutzt seine eigene Ablage, nicht moocps angebotenen Datenordner oder
Geheimnisspeicher. Eine Löschfrage von moocp für dessen Plugin-Daten entfernt
diese eigene Ablage daher nicht. Für vollständiges Entfernen den eigenen
Datenordner und den Schlüsselbundeintrag gesondert löschen, nachdem noch offene
Texte gesichert wurden. Kontextbereich und Wegweiser werden ebenfalls nur durch
eigenes Löschen entfernt. Sicherung, Aufbewahrung und Zugriffsrechte der Wurzel
und des WebDAV-Servers liegen bei der betreibenden Stelle.

#### Schlüsselbund und Netzwerk

Das Passwort wird ausschließlich im Einstellungsfenster eingegeben. Es liegt
unter dem Dienst `moocp-contextmanager` und dem Konto `Benutzer@Adresse` im
Systemschlüsselbund; Windows verwendet den Eintrag
`moocp-contextmanager:<Benutzer>@<Adresse>` in der Anmeldeinformationsverwaltung.
Linux nutzt `secret-tool` und einen entsperrbaren Schlüsselbund, macOS `security`.
Fehlt der Zugang, gibt es keinen Ersatz über eine Passwortdatei. Das Passwort
geht nicht an die KI, ins Protokoll oder in den Arbeitsordner.

Der MCP-Server des Plugins lauscht nur auf `127.0.0.1`; die Kommunikation mit
moocp erfolgt auf demselben Rechner mit einem Plugin-Schlüssel. Im lokalen
Betrieb braucht das Plugin keinen entfernten Speicher. Im WebDAV-Betrieb gehen
Dateipfade, Inhalte und Anmeldung direkt vom Plugin an den eingerichteten Server
über HTTPS; HTTP ist nur auf Loopback erlaubt, Weiterleitungen werden abgewiesen.
Die Update-Suche und Paketdownloads durch moocp verwenden GitHub als Update-Quelle.
Die Datenwege des KI-Werkzeugs sind zusätzlich zu berücksichtigen.

#### Grenzen

- Freigaben richten sich nach dem gewählten moocp-Instanzprofil. Die KI gibt die
  Art einer Änderung an; eine falsche Einstufung kann die Nachfrage beeinflussen.
- `verified` bestätigt das Zurücklesen, keine dauerhafte Sicherung. Ein Abbruch
  beim lokalen Schreiben kann eine Datei beschädigen; Backups bleiben nötig.
- Bei WebDAV mit starkem ETag erzwingt der Server die Standprüfung. Ohne starkes
  ETag vergleicht das Plugin selbst unmittelbar vor dem Schreiben oder Verschieben.
  Eine gleichzeitige Änderung dazwischen kann verloren gehen; die Antwort sagt
  „check: not enforced by the server“. Das betrifft auch schwache ETags.
- WebDAV-Anfragen haben ein Zeitlimit von 20 Sekunden; Antworten über 8 MiB
  werden abgebrochen. Das Plugin ist kein Ersatz für einen Offline-Abgleich.
- Die Konfliktkopiensuche endet bei 500 Ordnern, 10 Ebenen oder nach 20 Sekunden.
  Eine unvollständige Prüfung wird als „not fully checked“ mit Ursache gemeldet.
- Nach dem Archivieren ist die Verweissuche begrenzt auf 10 Ebenen, 300 Ordner,
  100 Indexdateien, 1 MiB je Datei und 8 Sekunden. Eine unvollständige Suche steht
  als `INCOMPLETE` in der Antwort und bedeutet nicht „keine Verweise“.

## Entwicklerhandbuch

### Einstieg und Aufbau

Voraussetzungen sind Dart, Flutter und die native Flutter-Werkzeugkette des
Zielsystems: Linux mit GTK-Entwicklungspaketen, Windows mit Visual Studio für
C++-Desktopentwicklung, macOS mit eingerichtetem Xcode und Apple Silicon.
Abhängigkeiten über `dart pub get` im Projekt und `flutter pub get` in `fenster/`
laden.

- [bin/context.dart](bin/context.dart) startet den MCP-Server nach moocps Vertrag.
- [lib/src/](lib/src/) enthält Werkzeuge, Speicherzugriff und Anschluss an moocp.
- [fenster/](fenster/) enthält das eigene Flutter-Einstellungsfenster.
- [skills/context/](skills/context/) enthält den englischen Skill und das Dateilayout.
- [test/](test/) und [fenster/test/](fenster/test/) prüfen Plugin und Fenster.
- [plugin.json](plugin.json) beschreibt Werkzeuge, Aktionen und Update-Quelle.

Begriffe stehen im [Glossar](GLOSSARY.md), Entscheidungen mit ihren Gründen in
[docs/adr/](docs/adr/). Maßgeblich für die Anbindung ist moocps
[Plugin-Schnittstelle Version 2](https://github.com/Moodle-in-Niedersachsene-V/moocp/blob/main/docs/plugins/schnittstelle-v2.md);
für den Wechsel hilft der
[Umbau-Leitfaden](https://github.com/Moodle-in-Niedersachsene-V/moocp/blob/main/docs/plugins/umbau-v1-v2.md).

### Bauen und an moocp entwickeln

Unter Linux und macOS:

```bash
bash bauen.sh                         # fertiger Ordner build/context
bash entwickeln.sh "$MOOCP_PROGRAMM"   # Variable: ausführbares moocp-Programm
bash installer_linux.sh               # Linux x64: Installationsarchiv
bash installer_mac.sh                 # macOS arm64: PKG
```

Unter Windows:

```powershell
.\bauen.ps1
.\create_installer.bat
```

`bauen.ps1` legt wie `bauen.sh` den fertigen Ordner unter `build/context` ab;
der Windows-Installer benötigt zusätzlich NSIS. Die Installer entstehen unter
`installer/`. `entwickeln.sh` verbindet das aus Quelltext gestartete Plugin
mit moocp über `--plugin-entwicklung`; vorheriges Bauen stellt das Fenster
bereit. Das Skript ist für Linux und macOS vorgesehen.

### Prüfen

```bash
dart analyze
dart test -j 1 -r expanded
cd fenster
flutter analyze
flutter test
```

Auf Rechnern mit knappem RAM `TMPDIR` auf einen Ordner auf der Platte setzen.
Die Plugin-Tests starten das Programm über MCP und verwenden ein nachgebildetes
moocp für Freigaben und Dialoge. Die Speichertests prüfen lokale Ordner und
einen WebDAV-Server im Testprozess. Sie verwenden Ersatzprogramme für den
Schlüsselbund; ein echter Systemtest läuft nur mit
`KONTEXT_SCHLUESSELBUND=1` unter einem eigenen Dienstnamen. Die Fenstertests
verwenden Ersatzobjekte und benötigen keine produktiven Zugangsdaten.

### Release-Bau

Der [Release-Workflow](.github/workflows/release.yml) baut Installer und ZIPs
nativ für die drei Systeme aus derselben Revision und prüft sie vor der
Veröffentlichung. [tool/smoke.sh](tool/smoke.sh) und
[tool/smoke.dart](tool/smoke.dart) prüfen installierte bzw. entpackte Pakete.
Die ZIP-Erzeugung übernimmt [tool/release_zip.py](tool/release_zip.py).
PRs und manuelle Prüfläufe veröffentlichen kein Release. Eine Veröffentlichung
erfordert passende Versionsangaben und einen Tag auf der gebauten Revision;
für 0.2.0 zusätzlich ein bereits veröffentlichtes moocp mit Schnittstelle
Version 2 und den ausdrücklichen Auftrag der Maintainer.
