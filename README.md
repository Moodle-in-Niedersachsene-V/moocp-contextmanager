# moocp-contextmanager

Das Plugin `context` für moocp gibt der KI den Kontextbereich der Lehrkraft:
einen Ordner mit Konventionen, Stand und Fachsprache, der Kurse und Schuljahre
überdauert. Der Kontextbereich liegt in einem lokalen Ordner oder auf einem
WebDAV-Server.

## Quickstart

```
bash bauen.sh                       # baut das Plugin nach build/context (braucht dart und flutter)
bash entwickeln.sh /pfad/zu/moocp   # startet es zum Entwickeln an moocp
bash installer_mac.sh               # Mac: baut den Installer installer/context_setup_<Version>.pkg
bash installer_linux.sh             # Linux: baut installer/context_linux_x64_<Version>.tar.gz
create_installer.bat                # Windows: baut installer\context_setup_<Version>.exe
```

Fertige Installer stehen unter „Releases“ dieses Repositorys; sie brauchen weder
Dart noch Flutter (siehe „Installation“).

Beim ersten Start öffnet sich das Einstellungsfenster. Dort richtet die
Lehrkraft den Kontextbereich ein (siehe Benutzerhandbuch).

## Vorstellung

Eine Lehrkraft plant Kurse mit der KI und hält das Wissen dahinter (Pläne,
Entscheidungen, Gewohnheiten, Fachbegriffe) in einem Kontextbereich außerhalb
von Moodle. `context` stellt diesen Bereich der KI über sieben Werkzeuge und eine Aktion bereit:

- `context_list` listet einen Ordner, `context_read` liest eine Datei mit ihrer Version.
  Konfliktkopien von Sync-Clients meldet `context_list` unter der Liste, mit beiden Dateinamen.
  Dateien über 100 Zeilen kommen zuerst als Inhaltsverzeichnis; ein Abschnitt wird über seine Überschrift gelesen.
- `context_write` legt eine Markdown-Datei an oder ersetzt sie, `context_append` hängt Text an.
- `context_archive` verschiebt Dateien eines Ordners nach `archive/` in diesem Ordner. Es wird nichts gelöscht und nichts überschrieben.
- `context_link` schreibt den Wegweiser `CONTEXT-LINK.md` in den Projektordner der KI (Parameter `ordner`) oder, ohne Angabe, in einen Ordner, den die Lehrkraft in moocp wählt. Liegt der Projektordner auf einem anderen Rechner als das Plugin, schreibt die KI die Datei selbst.
- Die Aktion `context_fenster` öffnet das Einstellungsfenster, in dem die Lehrkraft Ort und Passwort einträgt. Die Antwort nennt keinen Wert.
- `context_start` beginnt die Sitzung: Lage des Kontextbereichs, offene Vorgänge, Konfliktkopien im ganzen Kontextbereich, `index.md` (bei altem Layout `CONTEXT.md`) und `habits.md` der Wurzel. Mit `wiederholen: true` werden die offenen Vorgänge nachgetragen.

Lesen und Schreiben bleiben im Kontextbereich. Jeder Schreibvorgang fragt die
Lehrkraft in moocp je nach Freigabestufe, bricht ab, wenn die Datei sich seit
dem Lesen geändert hat, und gilt erst als geprüft, wenn der Inhalt beim
Zurücklesen stimmt. Das Plugin läuft als eigenes Programm neben moocp; die KI
spricht es über den MCP-Server von moocp an. Der Skill `context` führt die KI
durch diese Werkzeuge: er verlangt, dass ein freigegebener Plan vor jedem
Schreiben in Moodle im Kontextbereich steht und geprüft ist.

## Benutzerhandbuch

### Installation

Zu jedem Release gehören drei fertige Installer, zu finden unter „Releases“
dieses Repositorys. Sie brauchen weder Dart noch Flutter und keine
Administratorrechte. Voraussetzung ist ein moocp, das schon einmal gestartet
wurde. Das Plugin gibt es für diese Systeme und Prozessoren:

| System | Datei | Prozessor |
| --- | --- | --- |
| Windows 10/11 | `context_setup_<Version>.exe` | x64 |
| macOS | `context_setup_<Version>.pkg` | Apple Silicon (arm64) |
| Linux (Debian 13 und ähnliche) | `context_linux_x64_<Version>.tar.gz` | x64 |

Für „Plugin aus Datei installieren“ und moocps Update-Suche gibt es außerdem
`context_linux_x64_<Version>.zip`, `context_windows_x64_<Version>.zip` und
`context_macos_arm64_<Version>.zip`, jeweils mit `.zip.sha256`. Das ZIP wird in
moocp ausgewählt; es enthält den fertigen Plugin-Ordner ohne zusätzlichen
übergeordneten Ordner. Auf dem Mac bleibt das Einstellungsfenster darin vorerst
als verschachteltes Archiv.

Zu jeder Datei gibt es eine `.sha256` mit ihrer Prüfsumme. Ein Installer ersetzt
eine ältere Version ganz; Einstellungen und das Passwort im Schlüsselbund bleiben.
moocp fragt beim nächsten Start nach der Zustimmung zur neuen Version. Skills
richtet moocp selbst bei den KI-Werkzeugen ein (Claude Code, Codex CLI, LM
Studio), sobald die Lehrkraft dem Plugin zugestimmt hat; der Skill `context`
liegt im Ordner `skills/` des Plugins. Er sagt der KI, wann sie den
Kontextbereich liest und schreibt: zu Sitzungsbeginn, vor jedem Schreiben in
Moodle, bei Freigaben und beim Wegweiser. Die Lehrkraft muss nichts davon
einstellen; der Aufschreibmodus („fragen“, „immer“, „warten“) steht als
Gewohnheit im Kontextbereich.

Selbst gebaut ist das fertige Plugin der Ordner aus `bauen.sh`; er gehört in den
Einstellungsordner von moocp unter `plugins/context` (moocp vorher beenden). Das
Einstellungsfenster liegt darin in `einstellungsfenster/`.

Die Installer sind nicht signiert, weil das Projekt kein Entwicklerzertifikat
von Microsoft oder Apple hat. Windows und macOS warnen deshalb beim ersten
Öffnen; die Schritte dafür stehen unter „Installation unter Windows“ und
„Installation auf dem Mac“.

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
[moocp gemeldet](https://github.com/Moodle-in-Niedersachsene-V/moocp/issues/101).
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
Dialog „KI-Werkzeuge einrichten“ zum Entfernen an. Einstellungen und das
ausgepackte Einstellungsfenster liegen in
`~/Library/Application Support/moocp-contextmanager`, das Passwort im
Schlüsselbund unter `moocp-contextmanager`; wer alles entfernen will, löscht auch
diese.

### Einstellungen

Die Einrichtung geschieht im Einstellungsfenster. Es öffnet sich von selbst beim
ersten Start ohne Einstellungen und, wenn der Kontextbereich nicht antwortet.
Die Lehrkraft öffnet es mit „Einstellungen öffnen“ in moocp, die KI mit der Aktion `context_fenster`; sie sieht und setzt dabei keine
Werte. Das Fenster schließt sich, wenn das Plugin endet. Blieb nach einem
Absturz ein altes Fenster stehen, beendet der nächste Start es, bevor er ein
neues öffnet.

Im Fenster wählt die Lehrkraft:

- **Ordner auf diesem Rechner**: den Ordner über den Dateidialog, „Ordner wählen“.
- **WebDAV-Server**: Adresse, Benutzer und Passwort. Das Passwort wird verdeckt
  eingetragen. Die Adresse beginnt mit `https://` (`http://` nur für 127.0.0.1 oder
  localhost) und enthält keine Zugangsdaten.

„Verbindung prüfen“ öffnet den Kontextbereich und listet seinen Ordner, ohne
etwas zu schreiben. Die Antwort sagt, ob es geklappt hat, oder nennt die Ursache.
„Speichern“ trägt das Passwort in den Schlüsselbund des Systems ein und schreibt
danach die Einstellungen. Ist der Schlüsselbund nicht erreichbar, bleibt die
bisherige Einstellung unverändert. Ein leeres Passwortfeld lässt das bisherige
Passwort stehen.

Die Einstellungen liegen im Datenordner des Plugins, in der Datei
`einstellungen.json`:

- Linux: `~/.config/moocp-contextmanager/einstellungen.json`
- Mac: `~/Library/Application Support/moocp-contextmanager/einstellungen.json`

Für einen lokalen Ordner steht darin der absolute Pfad:

```json
{ "art": "lokal", "pfad": "/home/name/Kontext" }
```

Für einen WebDAV-Server stehen Adresse und Benutzer darin, nie das Passwort:

```json
{ "art": "webdav", "adresse": "https://cloud.example.org/remote.php/dav/files/name/Kontext/", "benutzer": "name" }
```

Das Passwort liegt im Schlüsselbund des Systems unter dem Dienst
`moocp-contextmanager` und dem Konto `Benutzer@Adresse`. Unter Linux braucht das
Plugin dafür `secret-tool` (Paket `libsecret-tools`), auf dem Mac `security`.
Fehlt das Werkzeug oder der Eintrag, meldet das Plugin das; es sucht das Passwort
nie in einer Datei.

Fehlt die Datei, ist der Ordner nicht da oder kann er nicht gelesen werden,
meldet das Plugin den Grund; es arbeitet nie auf einer leeren Liste weiter.

### Lange Dateien

Eine Datei mit höchstens 100 Zeilen liest die KI ganz. Eine längere Datei liefert
`context_read` als Inhaltsverzeichnis aus ihren Überschriften `##` und `###` mit
Zeilenbereichen. Die KI fordert dann einen Abschnitt über seine Überschrift an oder
die ganze Datei, wenn sie sie ausdrücklich braucht. Eine lange Datei ohne
Überschriften liefert das Plugin nur mit einem Hinweis; die Datei bekommt dann
Überschriften oder wird ganz gelesen.

### Altes Layout (Coursepilot)

Ein Kontextbereich aus Coursepilot bleibt unverändert nutzbar. Die Dateien
`CONTEXT.md`, `status.md` und `journal-*.md` werden wie neue Dateien aufgelistet
und gelesen. Fehlt in der Wurzel `index.md`, liest `context_start` die
`CONTEXT.md` als Index und sagt das in der Überschrift. Ist `index.md` da, gilt
sie allein. Ein altes Journal `journal-*.md` wird nur angehängt, wie jedes Journal.

Einen Umbau in das neue Layout macht die KI nicht von allein. Die alten Dateien
eines Projekts legt sie mit `context_archive` in `archive/` ab, bevor sie die neue
Struktur schreibt. Journale bleiben beim Umbau an ihrem Platz, weil sie nie verschoben werden.

### Konfliktkopien

Ändert ein Sync-Client dieselbe Datei an zwei Geräten gleichzeitig, legt er eine
Konfliktkopie an. Das Plugin erkennt die Namen von Syncthing
(`name.sync-conflict-…`), Nextcloud (`name_conflict-…`), Dropbox und neuere
Nextcloud-Versionen (`name (conflicted copy …)`) und Seafile (`name (SFConflict …)`).
Jede Meldung nennt beide Dateinamen. Ob das Original fehlt, sagt die Meldung auch.

Das Plugin löscht und verändert nichts. Die Lehrkraft vergleicht die beiden
Fassungen und behält eine. `context_start` sucht im ganzen Kontextbereich, bis
500 Ordner und 10 Ebenen tief und bricht nach 20 Sekunden ab; was danach liegt,
wird nicht geprüft, und die Antwort sagt „not fully checked“ mit der Ursache und der Zahl der geprüften Ordner. Andere Namensmuster, etwa deutsche Dropbox-Bezeichnungen,
erkennt das Plugin nicht.

### Archivieren

`context_archive` verschiebt die genannten Dateien eines Ordners nach
`<Ordner>/archive/`. Die KI nennt den Ordner und die Dateinamen direkt darin; sie
kann nichts außerhalb des Ordners erreichen. Die Lehrkraft gibt die Verschiebung
frei, wie eine neue Datei: auf Stufe „alle“, für Dateien im Wurzelordner schon auf
Stufe „mittel“.

Existiert eine Datei schon im Zielordner, wird nichts verschoben und nicht
gefragt. Ändert sich eine Datei zwischen Frage und Verschieben, bricht die
Verschiebung ab. Journale verschiebt das Plugin nie. Antwortet der Kontextbereich
nicht, wird nichts verschoben, und es wird nichts zurückgestellt; der Aufruf
muss später wiederholt werden.

### Schreiben und Freigaben

Die KI schreibt nur `.md`-Dateien innerhalb des Kontextbereichs. Welche
Änderungen moocp der Lehrkraft zur Freigabe vorlegt, richtet sich nach der
Freigabestufe in moocp:

- Stufe „alle“: jede Änderung, auch Journaleinträge, Nacharbeiten und neue Dateien.
- Stufe „mittel“: zusätzlich Planänderungen, Planergänzungen und Dateien direkt im Wurzelordner des Kontextbereichs.
- Stufe „keine“: keine dieser Änderungen. Der Wegweiser wird auf jeder Stufe gefragt.

Eine abgelehnte oder abgebrochene Freigabe schreibt nichts, und die Antwort sagt
es. Die Datei wird nie überschrieben, wenn sie sich seit dem Lesen geändert hat.
Journaleinträge werden nur angehängt, auch in Journalordnern unterhalb der Wurzel.

### Wegweiser im Materialordner

Der Wegweiser `CONTEXT-LINK.md` sagt der KI, welche Stelle im Kontextbereich zu
einem Materialordner gehört, damit sie nicht suchen muss. Die KI legt ihn mit
`context_link` an. Den Ordner wählt die Lehrkraft im Ordnerdialog von moocp; die
KI nennt keinen Ordner. Die Lehrkraft gibt jede Änderung frei, auf jeder
Freigabestufe, auch auf „keine“.

Jeder Eintrag zeigt auf eine Datei oder einen Ordner im Kontextbereich, relativ
zu dessen Wurzel, und hat eine Zeile dazu. Parallele Klassen bekommen je eine
Bezeichnung (etwa „Gruppe A“); ein neuer Eintrag mit gleicher Bezeichnung ersetzt
nur den alten, die übrigen bleiben. Zeigt ein Eintrag auf eine Stelle, die es
nicht gibt, schreibt das Plugin nichts. Eine vorhandene Datei `CONTEXT-LINK.md`,
die nicht im Aufbau des Plugins ist, bleibt unverändert.

Der Wegweiser ist die einzige Datei, die das Plugin außerhalb des Kontextbereichs
schreibt. Die Wurzel steht nie darin.

### WebDAV-Server ohne ETag

Sendet ein WebDAV-Server keine ETags, liest und schreibt das Plugin trotzdem. Die
Version einer Datei ist dann eine Prüfsumme (`sha256:…`), und das Plugin vergleicht
den Stand selbst unmittelbar vor dem Schreiben. Der Server erzwingt diese Prüfung
nicht: Ändert jemand die Datei in den Sekundenbruchteilen dazwischen, geht die
Änderung unbemerkt verloren. Jede Antwort eines Schreibvorgangs auf einem solchen
Server enthält deshalb die Zeile „check: not enforced by the server“; mehr dazu in
[E9](docs/adr/0009-version-ohne-etag.md).

### Antwortet der Kontextbereich nicht

Fehlt der Ordner der Wurzel oder ist er nicht lesbar, ist das eine Kontextlücke.
Bei einem WebDAV-Server gilt dasselbe, wenn er nicht antwortet: Verbindungsfehler,
Zeitablauf nach 20 Sekunden oder ein Serverfehler. Ein falsches Passwort oder eine
falsche Adresse ist eine Ursache, die die Antwort nennt. Ein Schreibvorgang kommt
dafür nicht in den Ausstand; er wird erst nach der Korrektur der Einstellungen neu gestellt.
`context_start` nennt die Ursache, und die KI arbeitet nicht auf einer Kopie weiter.
Bei einem solchen Ausfall öffnet sich das Einstellungsfenster einmal, damit die
Lehrkraft die Einstellungen gleich korrigieren kann.

Ein Schreibvorgang, der an diesem Zustand scheitert, bleibt im Datenordner des
Plugins erhalten (Ordner `ausstand/` neben der Einstellungsdatei) und wird nicht
in den Kontextbereich geschrieben. Die KI sagt, dass er noch nicht gespeichert
ist. Sobald der Ordner wieder da ist, lässt die KI die offenen Vorgänge mit
`context_start` und `wiederholen: true` nachtragen. Jeder Vorgang wird dabei wie
ein neues Schreiben geprüft und erneut freigegeben:

- Hat sich die Datei geändert oder ist sie inzwischen da, wird nichts überschrieben;
  der Vorgang bleibt stehen und die Antwort nennt die Datei.
- Lehnt die Lehrkraft ab, wird der Vorgang aus dem Ausstand entfernt.
- Bricht die Freigabe ab oder läuft sie ab, bleibt der Vorgang stehen.

Konflikte und ungültige Aufträge (etwa ein Pfad außerhalb des Kontextbereichs)
kommen nie in den Ausstand; sie werden sofort abgewiesen. Jeder Vorgang merkt sich,
an welchem Ort er entstand. Wird der Ort gewechselt, schreibt die Wiederholung
den Vorgang nicht an den neuen Ort, sondern meldet ihn und lässt ihn stehen.

## Entwicklerhandbuch

### Aufbau

Die Zahlen E1 bis E12 verweisen auf die [Entscheidungen in `docs/adr/`](docs/adr/).
E20 und E35 sind Entscheidungen von moocp.

- `bin/context.dart`: Start nach den Regeln von moocp (Port auf der
  Kommandozeile, Schlüssel aus `MOOCP_PLUGIN_SCHLUESSEL`, Ende mit der
  Standardeingabe).
- `skills/context/`: der Skill für die KI (`SKILL.md`, Ablauf und Regeln, auf Englisch; `references/layout.md`: Dateilayout). Er nennt nur Werkzeuge und Arten, die das Plugin kennt; `test/skill_test.dart` prüft das und die Beschreibungsdatei (`skills`) und das Bauen.
- `lib/src/inhaltsverzeichnis.dart`: Lesen von Dateien über 100 Zeilen: Inhaltsverzeichnis, Abschnitt über die Überschrift, ganze Datei nur auf Bitte.
- `lib/src/start.dart`: `context_start`, die Startantwort mit Lage, Ausstand, Konfliktkopien und Wurzeldateien (altes Layout: `CONTEXT.md` als Index).
- `lib/src/konflikt.dart`: Namensmuster der Konfliktkopien von Sync-Clients und die Suche im Kontextbereich ([E7](docs/adr/0007-konfliktkopien-melden.md)).
- `lib/src/archiv.dart`: `context_archive`: Verschieben nach `archive/` mit Prüfung, Freigabe und Rücklesen ([E6](docs/adr/0006-altes-layout-und-archiv.md)).
- `lib/src/wegweiser.dart`: `context_link`: Format von `CONTEXT-LINK.md`, Prüfung der Einträge, Zusammenführen und Schreiben im gewählten Ordner ([E5](docs/adr/0005-wegweiser-im-materialordner.md)). Die einzige Schreibstelle außerhalb der Wurzel.
- `lib/src/ausstand.dart`: Ausstand im Datenordner (eine Datei je Vorgang) und die Wiederholung mit Stand-Prüfung und Freigabe ([E2](docs/adr/0002-ausstand-bei-nicht-antwortendem-ort.md)).
- `lib/src/schreibauftrag.dart`: ein Schreibauftrag, sein Schreiben und seine Freigabe; gemeinsam für neue Schreibvorgänge und die Wiederholung.
- `lib/src/speicher.dart`: der Kontextbereich als Schnittstelle (`Kontextspeicher`) mit
  Lesen, Schreiben, Anhängen, Verschieben und Stand-Prüfung. Der lokale Ordner
  (`LokalerSpeicher`) löst Verknüpfungen auf und prüft jeden Pfad gegen die Wurzel.
- `lib/src/webdav.dart`: der WebDAV-Server als zweiter Ort (`WebDavSpeicher`): ETag
  als Version, bedingtes Schreiben ([E3](docs/adr/0003-webdav-version-und-bedingtes-schreiben.md)),
  ohne starkes ETag die Prüfsumme als Version ([E9](docs/adr/0009-version-ohne-etag.md)), Zeitlimit und Ausfall.
- `lib/src/pfad.dart`: die Pfadregeln für beide Orte.
- `lib/src/ort.dart`: der Zugang zum Ort aus den Einstellungen (jedes Mal neu gelesen).
- `lib/src/schluesselbund.dart`: das Passwort aus dem Schlüsselbund über die Werkzeuge des Systems ([E4](docs/adr/0004-schluesselbund-und-verbindung.md)); unter Windows `lib/src/windows_anmeldeinfo.dart` über die Anmeldeinformationsverwaltung ([E12](docs/adr/0012-installer-und-release-bau.md)).
- `lib/src/art.dart`: Arten der Änderung und ihre Freigabestufe (E20 von moocp).
- `lib/src/app.dart`: Freigaben über die Adresse der App für Plugins (E35 von moocp).
- `lib/src/einstellungen.dart`: Einstellungsdatei für beide Orte und Prüfung der Adresse.
- `lib/src/werkzeuge.dart`: die MCP-Werkzeuge.
- `lib/src/server.dart`: MCP-Server auf `127.0.0.1` mit Schlüsselprüfung.
- `lib/src/einrichtung.dart`: die Einrichtung aus dem Fenster: Eingabe prüfen, Verbindung prüfen, speichern (Schlüsselbund vor Datei) und die deutschen Meldungen ([E8](docs/adr/0008-einstellungsfenster.md)).
- `lib/src/fensterarchiv.dart`: das Fenster auf dem Mac: Auspacken von `einstellungsfenster.zip` aus dem Plugin-Ordner in den Datenordner vor jedem Start ([E11](docs/adr/0011-einstellungsfenster-auf-dem-mac.md)).
- `lib/src/einstellungsfenster.dart`: Start des Fensters: beim ersten Start ohne Einstellungen, einmal je Ausfall, auf Wunsch der KI (`context_fenster`); Ende des Fensters mit dem Plugin und Aufräumen eines Rests über `fenster.pid` ([E8](docs/adr/0008-einstellungsfenster.md)).
- `fenster/`: das Einstellungsfenster als eigenes Flutter-Programm (Material 3, moocps Grundfarbe, `window_manager`) für Linux, macOS (ohne Sandbox) und Windows. Es benutzt das Plugin über den Pfad `..`; `bauen.sh` legt es unter Linux als `einstellungsfenster/`, auf dem Mac als `einstellungsfenster.zip` in den Plugin-Ordner, `bauen.ps1` unter Windows als `einstellungsfenster\`.
- `installer_mac.sh` und `installer/macos/`: der Installer für den Mac (siehe „Installer für den Mac“). `installer_linux.sh` und `installer/linux/installieren.sh`: das Installationsarchiv für Linux. `create_installer.bat`, `bauen.ps1` und `installer/windows/plugin.nsi`: der Installer für Windows ([E12](docs/adr/0012-installer-und-release-bau.md)).
- `tool/smoke.sh` und `tool/smoke.dart`: installieren wie die Lehrkraft und den installierten Ordner prüfen (Inhalt, Skill, Start, Lesen, Fenster); der Workflow ruft sie auf jedem System.
- `.github/workflows/release.yml`: Bau, Prüfung und Veröffentlichung (siehe „Release und Workflow“).
- `plugin.json`: Beschreibungsdatei für moocp.

### Tests

```
TMPDIR=<Ordner auf der Platte> dart test -j 1 -r expanded
```

Jede Test-Datei läuft zweimal, einmal am lokalen Ordner und einmal am WebDAV-Server
im Testprozess (`fuerJedenOrt` in `test/harness.dart`). Der Server bedient den Ordner
des Tests; das Passwort kommt von einem Ersatz für `secret-tool` (Linux) bzw.
`security` (Mac) im Ordner des Tests, der nur das Konto der Testanlage kennt. Der
echte Schlüsselbund wird nie benutzt, außer mit `KONTEXT_SCHLUESSELBUND_ECHT=1` auf
dem Mac: Dann speichert und liest `test/schluesselbund_test.dart` ein Passwort mit
Umlauten unter einem eigenen Dienstnamen und löscht es wieder. Das Auspacken des
Fensters prüft `test/fensterarchiv_test.dart` nur auf dem Mac. Mit
`KONTEXT_SCHLUESSELBUND=1` prüft `test/schluesselbund_system_test.dart` den
echten Schlüsselbund des Systems (macOS, Windows, Linux mit Sitzung) mit einem
eigenen Dienstnamen und räumt auf; das Testgerüst selbst benutzt sh-Skripte und
läuft nicht unter Windows (dort laufen `test/einstellungen_pfad_test.dart`, der
Schlüsselbund-Test und die Tests des Fensters).
Der Skill und seine Ablage prüft `test/skill_test.dart`: jeder Werkzeugname und jede Art im Skill muss zum Plugin passen, und `bauen.sh` muss den Skill in den Zielordner kopieren (mit einem Ersatz für `dart`, der nur die Ausgabedatei anlegt).
Die Vertragstests der Speicherschicht (gleiche Fälle für beide Orte) stehen in
`test/speicher_vertrag_test.dart`, die WebDAV-Fälle (Ausfall, Zeitlimit, Anmeldung,
Adressen) in `test/webdav_test.dart`, der Schlüsselbund in `test/schluesselbund_test.dart`.

Die Tests rufen `bin/context.dart` wie moocp es startet über Streamable HTTP
auf und arbeiten in einem temporären Ordner. `test/harness.dart` stellt
`PluginProzess` bereit: Start mit Port und Schlüssel, `werkzeug` für den
Aufruf eines Werkzeugs mit Token, und `app` (`FakeApp`): eine falsche Adresse
der App, die Freigaben nach der Stufe der Lehrkraft beantwortet und jede
Anfrage zählt. Die Tests liegen je Werkzeug oder Thema in `test/`. Das
Einstellungsfenster prüft `fenster/test/` mit `flutter test` im Ordner `fenster/`;
dort ersetzen Fakes die Logik des Plugins. Ein Ausfall des Ortes simulieren die
Tests, indem sie den Wurzelordner entfernen, am WebDAV-Ort stoppen sie den Server
(`ausfallen`). Tests, die nur am lokalen Ordner Sinn haben (Verknüpfungen), sind
dort übersprungen.

### Entwickeln

`entwickeln.sh <moocp>` erzeugt einen Schlüssel, startet das Plugin auf dem
Port `entwicklungsPort` aus `plugin.json` mit `--entwicklung` und startet moocp
mit `--plugin-entwicklung`. Das Plugin läuft dann, bis der Entwickler es beendet.
Das Einstellungsfenster öffnet es aus `build/context/einstellungsfenster`, auf dem
Mac aus dem Bau von flutter in `fenster/build/macos`, wenn `bauen.sh` es schon
gebaut hat. Auf anderen Systemen baut `bauen.sh` das Plugin ohne Fenster und warnt
dabei.

### Auf dem Mac bauen

Voraussetzung sind Flutter und Xcode (aus dem App Store, einmal gestartet).
`bauen.sh` baut dann das Fenster mit `flutter build macos` und legt es als
`einstellungsfenster.zip` in den Plugin-Ordner: Das Bündel `.app` enthält
Verknüpfungen, und moocp lehnt einen Plugin-Ordner mit Verknüpfungen ab. Das
Plugin packt das Archiv vor jedem Öffnen des Fensters in seinen Datenordner aus
([E11](docs/adr/0011-einstellungsfenster-auf-dem-mac.md)). Programm und Fenster
sind nur ad hoc signiert.

### Installer für den Mac

`bash installer_mac.sh` baut den Plugin-Ordner mit `bauen.sh` neu nach
`build/context`, prüft, dass darin keine Verknüpfung liegt, und legt
`installer/context_setup_<Version>.pkg` an; Kurzname, Version und Name kommen aus
`plugin.json`. Unter genau diesem Namen gehört der Installer in ein Release, wie
der Installer eines Plugins für Windows (`<kurzname>_setup_<Version>.exe`); auf
dem Mac sucht moocp allerdings nicht nach Updates von Plugins. Das Paket
installiert nur in den Benutzerordner, prüft mit `installer/macos/distribution.xml`,
ob moocp eingerichtet ist, und leert in `installer/macos/scripts/preinstall` den
alten Plugin-Ordner. Es braucht einen Mac mit Apple Silicon, denn `dart compile exe`
übersetzt nur für den eigenen Prozessor. Ausprobieren ohne Doppelklick:
`installer -pkg installer/context_setup_<Version>.pkg -target CurrentUserHomeDirectory`.

### Windows und Linux bauen

Windows: Flutter und Visual Studio mit „Desktopentwicklung mit C++“.
`powershell -ExecutionPolicy Bypass -File bauen.ps1` baut den Plugin-Ordner nach
`build\context`; `create_installer.bat` baut daraus mit NSIS 3 (`makensis`)
`installer\context_setup_<Version>.exe`. Linux: Flutter und die Pakete für den
Flutter-Bau (`clang cmake ninja-build pkg-config libgtk-3-dev libsecret-1-dev
libjsoncpp-dev`); `bash installer_linux.sh` baut
`installer/context_linux_x64_<Version>.tar.gz` (nur auf x86_64).

### Release und Workflow

`.github/workflows/release.yml` baut auf den Runnern der Systeme selbst (Linux
x64, Windows x64, macOS arm64), mit Flutter 3.50.0 und den Sperrdateien
(`--enforce-lockfile`). Jeder Lauf prüft Analyse und Tests, baut Installer und ZIP,
installiert ihn wie die Lehrkraft (`tool/smoke.sh`) und prüft den installierten
Ordner (`tool/smoke.dart`); unter Linux läuft das Archiv zusätzlich auf einem
sauberen Debian 13. Zusätzlich entpackt jeder Runner sein ZIP und prüft diesen
Ordner mit demselben Smoke-Test; auf Unix werden die Ausführungsrechte geprüft.
`python3 -m unittest tool/release_zip_test.py` prüft den ZIP-Vertrag ohne SDK-Bau.
`python3 tool/release_zip.py build/context <System> dist` packt einen bereits
gebauten Ordner (`linux_x64`, `windows_x64` oder `macos_arm64`) samt Prüfsumme.

- **Release:** Das Pushen eines Versionstags startet den Bau für den getaggten
  Commit. Der Tag muss `v<Version>` heißen und zu `version` in `plugin.json` und in
  beiden `pubspec.yaml` passen, sonst bricht der Lauf ab. Haben alle drei Systeme
  bestanden, lädt der Lauf die drei Installer, drei ZIPs und sechs `.sha256` in
  einen unveröffentlichten Release-Entwurf. Erst wenn dort genau diese zwölf
  Dateien mit den gebauten Prüfsummen liegen, veröffentlicht er den Entwurf.
  Fehlt ein System, wird kein Entwurf angelegt; ein abgebrochener Upload bleibt
  unveröffentlicht. Neue Version: `version` in `plugin.json`,
  `pubspec.yaml` und `fenster/pubspec.yaml` zugleich erhöhen, mergen und Tag
  `v<Version>` pushen. Kein leeres Release vorab veröffentlichen.
  Schlägt ein Lauf fehl, lassen sich einzelne
  Jobs erneut starten; sie bauen dieselbe Revision. Zeigt der Tag inzwischen
  woandershin, bricht die Veröffentlichung ab. Ein vorhandener Entwurf kann
  vervollständigt werden; ein veröffentlichtes Release wird nicht verändert.
- **Manuell:** Unter „Actions“ den Workflow „Installer bauen und
  veröffentlichen“ mit einer Revision starten; Installer und ZIPs liegen als Artefakte
  im Lauf, 14 Tage lang, und nichts wird veröffentlicht.
- **Pull Request:** Er baut und prüft, ohne etwas zu veröffentlichen. Nur der Job
  „publish“ hat Schreibrechte, und er läuft nur bei einem Versionstag in diesem
  Repository.
